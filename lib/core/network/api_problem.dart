import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

/// Parses positive retry wait seconds from problem `meta` or HTTP `Retry-After`.
int? parseRetryAfterSeconds({Object? metaValue, String? headerValue}) {
  if (metaValue is num && metaValue.toInt() > 0) {
    return metaValue.toInt();
  }
  if (metaValue is String) {
    final parsed = int.tryParse(metaValue.trim());
    if (parsed != null && parsed > 0) return parsed;
  }
  if (headerValue != null) {
    final parsed = int.tryParse(headerValue.trim());
    if (parsed != null && parsed > 0) return parsed;
  }
  return null;
}

/// Structured RFC 7807 `application/problem+json` error from `oncue-core`,
/// or a classified local network/transport failure.
///
/// Kept pure and language-neutral; map to localized UI strings via
/// `localizeApiProblem()` in `lib/core/l10n/api_problem_localizer.dart`.
class ApiProblemException implements Exception {
  const ApiProblemException({
    required this.status,
    required this.code,
    required this.title,
    required this.detail,
    this.instance = '',
    this.requestId = '',
    this.meta = const <String, dynamic>{},
    this.isNetworkError = false,
    this.retryAfterSeconds,
  });

  final int status;
  final String code;
  final String title;
  final String detail;
  final String instance;
  final String requestId;
  final Map<String, dynamic> meta;
  final bool isNetworkError;
  final int? retryAfterSeconds;

  bool get isVersionConflict => status == 409 && code == 'VERSION_CONFLICT';
  bool get isHardLockConflict => status == 409 && code == 'HARD_LOCK_CONFLICT';
  bool get isUnauthorized => status == 401;
  bool get isLlmNotConfigured => status == 503 && code == 'LLM_NOT_CONFIGURED';
  bool get isPlanLimitExceeded =>
      code == 'PLAN_LIMIT_EXCEEDED' && (status == 403 || status == 413);
  bool get isAiQuotaExceeded => status == 429 && code == 'AI_QUOTA_EXCEEDED';
  bool get isQuotaOrPlanError => isPlanLimitExceeded || isAiQuotaExceeded;
  bool get isRateLimited => status == 429 && code == 'RATE_LIMITED';
  bool get isPendingOrderLimit =>
      isRateLimited && meta.containsKey('max_pending_orders');
  bool get isAttachmentTooLarge =>
      status == 413 && code == 'ATTACHMENT_TOO_LARGE';
  bool get isPayloadTooLarge =>
      status == 413 &&
      (code == 'INPUT_TOO_LARGE' ||
          code == 'REQUEST_TOO_LARGE' ||
          code == 'PARSER_FILE_TOO_LARGE' ||
          code == 'ATTACHMENT_TOO_LARGE');
  bool get isStructuredLimitError =>
      isQuotaOrPlanError || isRateLimited || isPayloadTooLarge;
  String? get limitKind => meta['limit_kind']?.toString();

  int? get effectiveRetryAfterSeconds =>
      retryAfterSeconds ??
      parseRetryAfterSeconds(metaValue: meta['retry_after_seconds']);

  factory ApiProblemException.fromResponseData({
    required int status,
    required Object? data,
    String fallbackMessage = '',
    int? retryAfterSeconds,
  }) {
    Map<String, dynamic>? map;
    if (data is Map<String, dynamic>) {
      map = data;
    } else if (data is Map) {
      map = data.map((k, v) => MapEntry(k.toString(), v));
    } else if (data is String && data.trim().startsWith('{')) {
      try {
        final parsed = jsonDecode(data);
        if (parsed is Map) {
          map = parsed.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {
        map = null;
      }
    }

    if (map != null) {
      final rawMeta = map['meta'];
      final metaMap = rawMeta is Map
          ? rawMeta.map((k, v) => MapEntry(k.toString(), v))
          : const <String, dynamic>{};
      final resolvedRetryAfter = parseRetryAfterSeconds(
        metaValue: metaMap['retry_after_seconds'],
        headerValue: retryAfterSeconds?.toString(),
      );
      return ApiProblemException(
        status: (map['status'] as num?)?.toInt() ?? status,
        code: (map['code']?.toString() ?? '').isNotEmpty
            ? map['code'].toString()
            : 'HTTP_$status',
        title: map['title']?.toString() ?? '',
        detail: map['detail']?.toString() ?? '',
        instance: map['instance']?.toString() ?? '',
        requestId: map['request_id']?.toString() ?? '',
        meta: metaMap,
        retryAfterSeconds: resolvedRetryAfter,
      );
    }

    final resolvedRetry = parseRetryAfterSeconds(
      headerValue: retryAfterSeconds?.toString(),
    );
    final normalizedCode = switch (status) {
      413 => 'REQUEST_TOO_LARGE',
      429 => 'RATE_LIMITED',
      _ => 'HTTP_$status',
    };
    final normalizedDetail = switch (status) {
      401 || 403 || 413 || 429 || 502 || 503 || 504 => '',
      _ => fallbackMessage,
    };
    return ApiProblemException(
      status: status,
      code: normalizedCode,
      title: '',
      detail: normalizedDetail,
      retryAfterSeconds: resolvedRetry,
    );
  }

  factory ApiProblemException.fromDioException(DioException e) {
    final inner = e.error;
    if (inner is ApiProblemException) return inner;

    final resp = e.response;
    if (resp != null) {
      final retryHeader = resp.headers.value('retry-after');
      final headerSeconds = parseRetryAfterSeconds(headerValue: retryHeader);
      return ApiProblemException.fromResponseData(
        status: resp.statusCode ?? 500,
        data: resp.data,
        fallbackMessage: e.message ?? '',
        retryAfterSeconds: headerSeconds,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiProblemException(
          status: 0,
          code: 'NETWORK_TIMEOUT',
          title: 'Request timeout',
          detail: '',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiProblemException(
          status: 0,
          code: 'NETWORK_UNREACHABLE',
          title: 'Connection error',
          detail: '',
          isNetworkError: true,
        );
      case DioExceptionType.badCertificate:
        return const ApiProblemException(
          status: 0,
          code: 'TLS_CERTIFICATE_ERROR',
          title: 'TLS certificate error',
          detail: '',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiProblemException(
          status: 0,
          code: 'REQUEST_CANCELLED',
          title: 'Cancelled',
          detail: '',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        final isSocket =
            inner is SocketException || inner is HandshakeException;
        return ApiProblemException(
          status: 0,
          code: isSocket ? 'NETWORK_UNREACHABLE' : 'NETWORK_ERROR',
          title: 'Network error',
          detail: isSocket ? '' : (e.message ?? ''),
          isNetworkError: true,
        );
    }
  }

  @override
  String toString() => 'ApiProblemException($status, $code): $detail';
}

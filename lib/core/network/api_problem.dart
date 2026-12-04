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

/// Formats wait seconds into a user-friendly Chinese hint.
String formatRetryAfterHint(int seconds) {
  if (seconds < 60) return '请约 $seconds 秒后再试';
  final mins = seconds ~/ 60;
  final rem = seconds % 60;
  if (rem == 0) return '请约 $mins 分钟后再试';
  return '请约 $mins 分 $rem 秒后再试';
}

/// Formats byte sizes concisely for limit dialogs and error messages.
String formatLimitBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(bytes % (1024 * 1024) == 0 ? 0 : 1)} MB';
}

/// Structured RFC 7807 `application/problem+json` error from `oncue-core`,
/// or a classified local network/transport failure.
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

  String get userMessage {
    switch (code) {
      case 'VERSION_CONFLICT':
        return detail.isNotEmpty ? detail : '数据已被他人更新，请刷新后重试';
      case 'HARD_LOCK_CONFLICT':
        return detail.isNotEmpty ? detail : '目标时段与已锁定日程冲突，请选择其他时间';
      case 'IDEMPOTENCY_CONFLICT':
        if (detail.isNotEmpty) {
          if (detail.contains('Idempotency-Key')) {
            return '防重复提交参数与此前不一致，请刷新后重试';
          }
          return detail;
        }
        return '防重复提交参数与此前不一致，请刷新后重试';
      case 'RATE_LIMITED':
        final sec = effectiveRetryAfterSeconds;
        final cleanDetail = detail.trim();
        if (cleanDetail.isNotEmpty) {
          if (sec != null &&
              sec > 0 &&
              !RegExp(r'\d+\s*(秒|分钟)').hasMatch(cleanDetail)) {
            final trimmedEnd = cleanDetail.replaceFirst(RegExp(r'[。．.]+$'), '');
            return '$trimmedEnd（${formatRetryAfterHint(sec)}）';
          }
          return cleanDetail;
        }
        if (sec != null && sec > 0) {
          return '操作过于频繁，${formatRetryAfterHint(sec)}';
        }
        return '请求过于频繁，请稍后再试';
      case 'INPUT_TOO_LARGE':
        if (detail.trim().isNotEmpty) return detail.trim();
        final maxChunks = meta['max_chunks'];
        if (maxChunks is num && maxChunks.toInt() > 0) {
          return '输入文本分段数超出单次上限（最多 ${maxChunks.toInt()} 段），请拆分后再试';
        }
        final maxChars = meta['max_chars'];
        if (maxChars is num && maxChars.toInt() > 0) {
          return '输入内容超出单次上限（最多 ${maxChars.toInt()} 字），请精简或拆分后再试';
        }
        return '输入内容超出单次上限，请精简或拆分后再试';
      case 'REQUEST_TOO_LARGE':
        final maxBytes = meta['max_bytes'];
        if (maxBytes is num && maxBytes.toInt() > 0) {
          return '提交内容超出单次请求大小上限（最大 ${formatLimitBytes(maxBytes.toInt())}），请精简后重试';
        }
        return detail.isNotEmpty ? detail : '提交内容超出单次请求大小上限，请精简后重试';
      case 'PARSER_FILE_TOO_LARGE':
        return detail.isNotEmpty ? detail : '上传解析的文件超出大小上限，请精简或拆分后再试';
      case 'ATTACHMENT_TOO_LARGE':
        if (detail.isNotEmpty) return detail;
        final maxFileBytes = meta['max_file_bytes'];
        if (maxFileBytes is num && maxFileBytes.toInt() > 0) {
          return '单个附件超出服务器上限（最大 ${formatLimitBytes(maxFileBytes.toInt())}），请压缩后重试';
        }
        return '附件体积超出服务器允许上限';
      case 'LLM_NOT_CONFIGURED':
        return detail.isNotEmpty ? detail : '服务器尚未配置 AI 服务，请使用手动创建或联系管理员';
      case 'EMAIL_NOT_VERIFIED':
        return detail.isNotEmpty ? detail : '账号尚未完成邮箱验证，请查收验证邮件后再登录';
      case 'PLAN_LIMIT_EXCEEDED':
        return detail.isNotEmpty ? detail : '已达到当前套餐额度上限';
      case 'AI_QUOTA_EXCEEDED':
        return detail.isNotEmpty ? detail : '今日 AI 额度已用完，请明日再试或升级套餐';
      case 'BILLING_CONFIG_ERROR':
        return detail.isNotEmpty ? detail : '支付渠道或计费配置异常，请联系管理员';
      case 'PAYMENT_CHANNEL_DISABLED':
        return detail.isNotEmpty ? detail : '当前支付渠道暂未启用，请选择其他支付方式';
      case 'PAYMENT_GATEWAY_ERROR':
        return detail.isNotEmpty ? detail : '支付服务请求失败，请稍后重试';
      case 'CURRENCY_MISMATCH':
        return detail.isNotEmpty ? detail : '当前套餐或支付渠道不支持所选结算币种';
      case 'BILLING_NOT_FOUND':
        return detail.isNotEmpty ? detail : '未找到对应的套餐或支付订单';
      default:
        return detail.isNotEmpty
            ? detail
            : (title.isNotEmpty ? title : '请求失败（$status）');
    }
  }

  factory ApiProblemException.fromResponseData({
    required int status,
    required Object? data,
    String fallbackMessage = '请求失败',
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
      401 => '登录状态已失效，请重新登录',
      403 => '无权执行此操作',
      413 => '提交内容超出服务器大小上限，请精简或拆分后重试',
      429 => '',
      502 || 503 || 504 => '服务暂时不可用，请稍后重试',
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
        fallbackMessage: e.message ?? '服务器返回错误 (${resp.statusCode})',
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
          detail: '连接服务器超时，请检查网络或服务器地址是否正确',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiProblemException(
          status: 0,
          code: 'NETWORK_UNREACHABLE',
          title: 'Connection error',
          detail: '无法连接到 OnCue 服务器，请确认服务是否启动以及地址可访问',
          isNetworkError: true,
        );
      case DioExceptionType.badCertificate:
        return const ApiProblemException(
          status: 0,
          code: 'TLS_CERTIFICATE_ERROR',
          title: 'TLS certificate error',
          detail: '服务器 HTTPS 证书校验失败',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiProblemException(
          status: 0,
          code: 'REQUEST_CANCELLED',
          title: 'Cancelled',
          detail: '请求已取消',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        final isSocket = inner is SocketException || inner is HandshakeException;
        return ApiProblemException(
          status: 0,
          code: isSocket ? 'NETWORK_UNREACHABLE' : 'NETWORK_ERROR',
          title: 'Network error',
          detail: isSocket
              ? '无法连接到 OnCue 服务器，当前可浏览离线缓存数据'
              : (e.message ?? '网络通信异常'),
          isNetworkError: true,
        );
    }
  }

  @override
  String toString() => 'ApiProblemException($status, $code): $detail';
}

/// Converts any thrown error into a user-safe Chinese message without leaking
/// raw Dart `Exception` / `DioException` internals into the UI.
String formatFriendlyError(
  Object error, {
  String fallback = '操作失败，请稍后重试',
}) {
  if (error is ApiProblemException) {
    return error.userMessage;
  }
  return fallback;
}

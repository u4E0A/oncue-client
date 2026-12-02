import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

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
  });

  final int status;
  final String code;
  final String title;
  final String detail;
  final String instance;
  final String requestId;
  final Map<String, dynamic> meta;
  final bool isNetworkError;

  bool get isVersionConflict => status == 409 && code == 'VERSION_CONFLICT';
  bool get isHardLockConflict => status == 409 && code == 'HARD_LOCK_CONFLICT';
  bool get isUnauthorized => status == 401;
  bool get isLlmNotConfigured => status == 503 && code == 'LLM_NOT_CONFIGURED';
  bool get isPlanLimitExceeded =>
      status == 403 && code == 'PLAN_LIMIT_EXCEEDED';
  bool get isAiQuotaExceeded => status == 429 && code == 'AI_QUOTA_EXCEEDED';
  bool get isQuotaOrPlanError => isPlanLimitExceeded || isAiQuotaExceeded;

  String get userMessage {
    switch (code) {
      case 'VERSION_CONFLICT':
        return detail.isNotEmpty ? detail : '数据已被他人更新，请刷新后重试';
      case 'HARD_LOCK_CONFLICT':
        return detail.isNotEmpty ? detail : '目标时段与已锁定日程冲突，请选择其他时间';
      case 'IDEMPOTENCY_CONFLICT':
        return detail.isNotEmpty ? detail : '重复提交的参数与之前不一致，请刷新后重试';
      case 'ATTACHMENT_TOO_LARGE':
        return detail.isNotEmpty ? detail : '附件体积超出服务器允许上限';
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
        return detail.isNotEmpty ? detail : (title.isNotEmpty ? title : '请求失败（$status）');
    }
  }

  factory ApiProblemException.fromResponseData({
    required int status,
    required Object? data,
    String fallbackMessage = '请求失败',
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
      );
    }

    return ApiProblemException(
      status: status,
      code: 'HTTP_$status',
      title: '',
      detail: fallbackMessage,
    );
  }

  factory ApiProblemException.fromDioException(DioException e) {
    final inner = e.error;
    if (inner is ApiProblemException) return inner;

    final resp = e.response;
    if (resp != null) {
      return ApiProblemException.fromResponseData(
        status: resp.statusCode ?? 500,
        data: resp.data,
        fallbackMessage: e.message ?? '服务器返回错误 (${resp.statusCode})',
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

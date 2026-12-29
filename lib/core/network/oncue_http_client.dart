import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import 'api_problem.dart';

typedef TokenProvider = Future<String?> Function();
typedef LocaleTagProvider = String Function();
typedef UnauthorizedCallback = void Function();

const Set<String> _authExempt401Paths = <String>{
  '/api/v1/auth/login',
  '/api/v1/auth/register',
  '/api/v1/auth/reset-password',
  '/api/v1/auth/forgot-password',
  '/api/v1/auth/verify-email',
  '/api/v1/auth/change-password',
};

const Set<String> _nonSession401Codes = <String>{
  'INVALID_PASSWORD',
  'PASSWORD_CONFIRM_REQUIRED',
  'PASSWORD_CONFIRMATION_REQUIRED',
  'ADMIN_STEP_UP_REQUIRED',
};

class DownloadedAttachment {
  const DownloadedAttachment({
    required this.bytes,
    required this.contentType,
    this.contentDisposition,
  });

  final Uint8List bytes;
  final String contentType;
  final String? contentDisposition;
}

/// Low-level HTTP transport wrapping Dio with Bearer token injection,
/// RFC 7807 Problem Details parsing, `If-Match` concurrency, `Idempotency-Key`,
/// and S3-redirect-safe binary downloads.
class OnCueHttpClient {
  OnCueHttpClient({
    required this.baseUrl,
    required this._tokenProvider,
    this._localeTagProvider,
    this._onUnauthorized,
    Dio? dioOverride,
    Dio? bareDioOverride,
  }) : _ownsDio = dioOverride == null,
       _ownsBareDio = bareDioOverride == null,
       _dio =
           dioOverride ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 30),
               sendTimeout: const Duration(seconds: 30),
               headers: const <String, Object>{'Accept': 'application/json'},
             ),
           ),
       _bareDio =
           bareDioOverride ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 60),
             ),
           ) {
    if (dioOverride != null) {
      _dio.options.baseUrl = baseUrl;
    }
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final hasAuth = options.headers.containsKey('Authorization');
          if (!hasAuth) {
            final tok = await _tokenProvider();
            if (tok != null && tok.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $tok';
              options.extra['_sentBearer'] = true;
            }
          }
          if (!options.headers.containsKey('Accept-Language')) {
            final localeTag = _localeTagProvider?.call();
            if (localeTag != null && localeTag.isNotEmpty) {
              options.headers['Accept-Language'] = localeTag;
            }
          }
          handler.next(options);
        },
        onError: (err, handler) {
          final problem = ApiProblemException.fromDioException(err);
          final sentBearer = err.requestOptions.extra['_sentBearer'] == true;
          final pathOnly = err.requestOptions.path.split('?').first;
          if (problem.status == 401 &&
              sentBearer &&
              !pathOnly.startsWith('/api/v1/admin/') &&
              !_authExempt401Paths.contains(pathOnly) &&
              !_nonSession401Codes.contains(problem.code)) {
            _onUnauthorized?.call();
          }
          handler.next(
            DioException(
              requestOptions: err.requestOptions,
              response: err.response,
              type: err.type,
              error: problem,
              message: problem.detail,
            ),
          );
        },
      ),
    );
  }

  final String baseUrl;
  final TokenProvider _tokenProvider;
  final LocaleTagProvider? _localeTagProvider;
  final UnauthorizedCallback? _onUnauthorized;
  final bool _ownsDio;
  final bool _ownsBareDio;
  final Dio _dio;
  final Dio _bareDio;
  final Uuid _uuid = const Uuid();

  Dio get rawDio => _dio;

  void close({bool force = false}) {
    if (_ownsDio) _dio.close(force: force);
    if (_ownsBareDio) _bareDio.close(force: force);
  }

  Map<String, dynamic> _buildMutationHeaders({
    int? expectedVersion,
    bool useIdempotency = false,
    String? idempotencyKey,
    Map<String, dynamic>? extraHeaders,
  }) {
    final headers = <String, dynamic>{...?extraHeaders};
    if (expectedVersion != null) {
      headers['If-Match'] = '"v$expectedVersion"';
    }
    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      headers['Idempotency-Key'] = idempotencyKey;
    } else if (useIdempotency) {
      headers['Idempotency-Key'] = _uuid.v4();
    }
    return headers;
  }

  Future<Map<String, dynamic>> _requestJson(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    int? expectedVersion,
    bool useIdempotency = false,
    String? idempotencyKey,
    String? contentType,
    bool allowEmpty204 = false,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
  }) async {
    try {
      final headers = method == 'GET'
          ? const <String, dynamic>{}
          : _buildMutationHeaders(
              expectedVersion: expectedVersion,
              useIdempotency: useIdempotency,
              idempotencyKey: idempotencyKey,
            );
      final resp = await _dio.request<dynamic>(
        path,
        cancelToken: cancelToken,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          headers: headers.isEmpty ? null : headers,
          contentType: contentType,
          receiveTimeout: receiveTimeout,
        ),
      );
      if (allowEmpty204 && (resp.statusCode == 204 || resp.data == null)) {
        return const <String, dynamic>{};
      }
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _requestJson('GET', path, queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    int? expectedVersion,
    bool useIdempotency = false,
    String? idempotencyKey,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
  }) {
    return _requestJson(
      'POST',
      path,
      receiveTimeout: receiveTimeout,
      cancelToken: cancelToken,
      data: data,
      queryParameters: queryParameters,
      expectedVersion: expectedVersion,
      useIdempotency: useIdempotency,
      idempotencyKey: idempotencyKey,
      contentType: Headers.jsonContentType,
    );
  }

  Future<Map<String, dynamic>> putJson(String path, {required Object data}) =>
      _requestJson(
        'PUT',
        path,
        data: data,
        contentType: Headers.jsonContentType,
      );

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? data,
    int? expectedVersion,
    bool useIdempotency = false,
    String? idempotencyKey,
  }) {
    return _requestJson(
      'PATCH',
      path,
      data: data,
      expectedVersion: expectedVersion,
      useIdempotency: useIdempotency,
      idempotencyKey: idempotencyKey,
      contentType: Headers.jsonContentType,
    );
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    bool useIdempotency = false,
    String? idempotencyKey,
  }) {
    return _requestJson(
      'DELETE',
      path,
      useIdempotency: useIdempotency,
      idempotencyKey: idempotencyKey,
      allowEmpty204: true,
    );
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required FormData formData,
    bool useIdempotency = false,
    String? idempotencyKey,
  }) {
    return _requestJson(
      'POST',
      path,
      data: formData,
      useIdempotency: useIdempotency,
      idempotencyKey: idempotencyKey,
    );
  }

  /// Downloads attachment bytes while ensuring any 3xx redirect (e.g. S3/MinIO
  /// presigned URL) is followed WITHOUT forwarding the OnCue `Authorization` header.
  Future<DownloadedAttachment> downloadAttachmentBytes(
    String relativeOrAbsoluteUrl, {
    bool inline = false,
  }) async {
    try {
      final base = Uri.parse(baseUrl);
      var target = base.resolve(relativeOrAbsoluteUrl);
      if (inline) {
        final nextParams = Map<String, String>.from(target.queryParameters)
          ..['inline'] = 'true';
        target = target.replace(queryParameters: nextParams);
      }

      final resp = await _dio.getUri<List<int>>(
        target,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: false,
          validateStatus: (status) => status != null && status < 400,
        ),
      );

      final status = resp.statusCode ?? 200;
      if (status >= 300 && status < 400) {
        final location = resp.headers.value('location');
        if (location == null || location.isEmpty) {
          throw const ApiProblemException(
            status: 502,
            code: 'INVALID_REDIRECT',
            title: 'Invalid redirect',
            detail: '',
            meta: <String, dynamic>{'reason': 'location'},
          );
        }
        final redirectUri = target.resolve(location);
        if (redirectUri.scheme != 'http' && redirectUri.scheme != 'https') {
          throw const ApiProblemException(
            status: 502,
            code: 'INVALID_REDIRECT',
            title: 'Invalid redirect',
            detail: '',
            meta: <String, dynamic>{'reason': 'scheme'},
          );
        }
        final redirected = await _bareDio.getUri<List<int>>(
          redirectUri,
          options: Options(responseType: ResponseType.bytes),
        );
        return DownloadedAttachment(
          bytes: Uint8List.fromList(redirected.data ?? const <int>[]),
          contentType:
              redirected.headers.value('content-type') ??
              'application/octet-stream',
          contentDisposition: redirected.headers.value('content-disposition'),
        );
      }

      return DownloadedAttachment(
        bytes: Uint8List.fromList(resp.data ?? const <int>[]),
        contentType:
            resp.headers.value('content-type') ?? 'application/octet-stream',
        contentDisposition: resp.headers.value('content-disposition'),
      );
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Map<String, dynamic> _asJsonMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return const <String, dynamic>{};
  }
}

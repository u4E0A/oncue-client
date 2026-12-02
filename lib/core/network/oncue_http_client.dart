import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import 'api_problem.dart';

typedef TokenProvider = Future<String?> Function();
typedef UnauthorizedCallback = void Function();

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
    this._onUnauthorized,
    Dio? dioOverride,
    Dio? bareDioOverride,
  }) : _dio =
            dioOverride ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 30),
                headers: const <String, Object>{
                  'Accept': 'application/json',
                },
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
          handler.next(options);
        },
        onError: (err, handler) {
          final problem = ApiProblemException.fromDioException(err);
          final sentBearer = err.requestOptions.extra['_sentBearer'] == true;
          if (problem.status == 401 && sentBearer) {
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
  final UnauthorizedCallback? _onUnauthorized;
  final Dio _dio;
  final Dio _bareDio;
  final Uuid _uuid = const Uuid();

  Dio get rawDio => _dio;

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

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final resp = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    int? expectedVersion,
    bool useIdempotency = false,
    String? idempotencyKey,
  }) async {
    try {
      final headers = _buildMutationHeaders(
        expectedVersion: expectedVersion,
        useIdempotency: useIdempotency,
        idempotencyKey: idempotencyKey,
      );
      final resp = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: headers.isEmpty ? null : headers,
          contentType: Headers.jsonContentType,
        ),
      );
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? data,
    int? expectedVersion,
    bool useIdempotency = false,
    String? idempotencyKey,
  }) async {
    try {
      final headers = _buildMutationHeaders(
        expectedVersion: expectedVersion,
        useIdempotency: useIdempotency,
        idempotencyKey: idempotencyKey,
      );
      final resp = await _dio.patch<dynamic>(
        path,
        data: data,
        options: Options(
          headers: headers.isEmpty ? null : headers,
          contentType: Headers.jsonContentType,
        ),
      );
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? data,
    bool useIdempotency = false,
    String? idempotencyKey,
  }) async {
    try {
      final headers = _buildMutationHeaders(
        useIdempotency: useIdempotency,
        idempotencyKey: idempotencyKey,
      );
      final resp = await _dio.put<dynamic>(
        path,
        data: data,
        options: Options(
          headers: headers.isEmpty ? null : headers,
          contentType: Headers.jsonContentType,
        ),
      );
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    bool useIdempotency = false,
    String? idempotencyKey,
  }) async {
    try {
      final headers = _buildMutationHeaders(
        useIdempotency: useIdempotency,
        idempotencyKey: idempotencyKey,
      );
      final resp = await _dio.delete<dynamic>(
        path,
        options: Options(headers: headers.isEmpty ? null : headers),
      );
      if (resp.statusCode == 204 || resp.data == null) {
        return const <String, dynamic>{};
      }
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required FormData formData,
    bool useIdempotency = false,
    String? idempotencyKey,
  }) async {
    try {
      final headers = _buildMutationHeaders(
        useIdempotency: useIdempotency,
        idempotencyKey: idempotencyKey,
      );
      final resp = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(
          headers: headers.isEmpty ? null : headers,
        ),
      );
      return _asJsonMap(resp.data);
    } on DioException catch (e) {
      throw ApiProblemException.fromDioException(e);
    }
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
            detail: '附件下载地址重定向缺少 Location 头',
          );
        }
        final redirectUri = target.resolve(location);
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

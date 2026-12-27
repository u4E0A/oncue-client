import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/l10n/api_problem_localizer.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/core/models/capabilities_models.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';

typedef AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final AdapterHandler handler;
  final List<RequestOptions> captured = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    captured.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final zh = lookupAppL10n(const Locale('zh', 'CN'));
  final en = lookupAppL10n(const Locale('en'));

  group('ApiProblemException', () {
    test('parses RFC 7807 problem+json codes cleanly', () {
      final err = ApiProblemException.fromResponseData(
        status: 409,
        data: {
          'type': 'https://oncue.dev/errors/HARD_LOCK_CONFLICT',
          'title':
              'Target time slot conflicts with a hard-locked schedule block',
          'status': 409,
          'code': 'HARD_LOCK_CONFLICT',
          'detail': '目标时段已有刚性锁定安排，无法直接排入。',
          'instance': '/api/v1/tasks/t_1',
          'request_id': 'req_42',
          'meta': {'conflict': true},
        },
      );
      expect(err.status, 409);
      expect(err.code, 'HARD_LOCK_CONFLICT');
      expect(err.isHardLockConflict, isTrue);
      expect(err.requestId, 'req_42');
      expect(localizeApiProblem(err, zh), '目标时段与已锁定日程冲突，请选择其他时间');
      expect(
        localizeApiProblem(err, en),
        'Conflicts with a locked schedule item. Choose another time.',
      );
    });

    test('parses 413 PLAN_LIMIT_EXCEEDED, 429 RATE_LIMITED Retry-After, 413 REQUEST_TOO_LARGE, and sanitized IDEMPOTENCY_CONFLICT', () {
      final plan413 = ApiProblemException.fromResponseData(
        status: 413,
        data: {
          'status': 413,
          'code': 'PLAN_LIMIT_EXCEEDED',
          'detail': '单个附件大小超出当前套餐上限（最大 5 MB）。',
          'meta': {'limit_kind': 'max_attachment_bytes', 'limit': 5242880},
        },
      );
      expect(plan413.isPlanLimitExceeded, isTrue);
      expect(plan413.isQuotaOrPlanError, isTrue);
      expect(plan413.isStructuredLimitError, isTrue);
      expect(plan413.limitKind, 'max_attachment_bytes');

      final rateHeader = ApiProblemException.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/auth/login'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/api/v1/auth/login'),
            statusCode: 429,
            headers: Headers.fromMap({
              'retry-after': ['45'],
            }),
            data: {
              'status': 429,
              'code': 'RATE_LIMITED',
              'detail': '登录尝试过于频繁。',
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(rateHeader.isRateLimited, isTrue);
      expect(rateHeader.isStructuredLimitError, isTrue);
      expect(rateHeader.retryAfterSeconds, 45);
      expect(localizeApiProblem(rateHeader, zh), '操作过于频繁，请约 45 秒后再试');
      expect(
        localizeApiProblem(rateHeader, en),
        'Too many requests. Try again in 45s',
      );

      final rateExistingWait = ApiProblemException.fromResponseData(
        status: 429,
        retryAfterSeconds: 60,
        data: {
          'status': 429,
          'code': 'RATE_LIMITED',
          'detail': '请求过于频繁，请 60 秒后再试。',
          'meta': {'retry_after_seconds': 60},
        },
      );
      expect(localizeApiProblem(rateExistingWait, zh), '操作过于频繁，请约 1 分钟后再试');

      final tooLarge = ApiProblemException.fromResponseData(
        status: 413,
        data: {
          'status': 413,
          'code': 'REQUEST_TOO_LARGE',
          'detail': '请求体大小超出上限（最大 1048576 字节）。',
          'meta': {'max_bytes': 1048576},
        },
      );
      expect(tooLarge.isPayloadTooLarge, isTrue);
      expect(localizeApiProblem(tooLarge, zh), contains('最大 1 MB'));
      expect(localizeApiProblem(tooLarge, zh), isNot(contains('1048576 字节')));

      final parserTooLarge = ApiProblemException.fromResponseData(
        status: 413,
        data: {
          'status': 413,
          'code': 'PARSER_FILE_TOO_LARGE',
          'detail': '上传解析文件超出大小上限（最大 2 MB）。',
        },
      );
      expect(parserTooLarge.isPayloadTooLarge, isTrue);

      final idem = ApiProblemException.fromResponseData(
        status: 409,
        data: {
          'status': 409,
          'code': 'IDEMPOTENCY_CONFLICT',
          'detail': 'Idempotency-Key 与已有订单参数不一致，请刷新后重试。',
        },
      );
      expect(localizeApiProblem(idem, zh), isNot(contains('Idempotency-Key')));
      expect(localizeApiProblem(idem, zh), contains('防重复提交参数'));

      final inputTooLargeChars = ApiProblemException.fromResponseData(
        status: 413,
        data: {
          'status': 413,
          'code': 'INPUT_TOO_LARGE',
          'detail': '',
          'meta': {'max_chars': 30000, 'actual_chars': 42000},
        },
      );
      expect(inputTooLargeChars.isPayloadTooLarge, isTrue);
      expect(inputTooLargeChars.isStructuredLimitError, isTrue);
      expect(
        localizeApiProblem(inputTooLargeChars, zh),
        contains('最多 30000 字'),
      );

      final inputTooLargeChunks = ApiProblemException.fromResponseData(
        status: 413,
        data: {
          'status': 413,
          'code': 'INPUT_TOO_LARGE',
          'detail': '',
          'meta': {'max_chunks': 10, 'actual_chunks': 14},
        },
      );
      expect(inputTooLargeChunks.isPayloadTooLarge, isTrue);
      expect(localizeApiProblem(inputTooLargeChunks, zh), contains('最多 10 段'));

      final proxy413 = ApiProblemException.fromResponseData(
        status: 413,
        data: '<html>413 Request Entity Too Large</html>',
        fallbackMessage: 'Request failed [413]',
      );
      expect(proxy413.code, 'REQUEST_TOO_LARGE');
      expect(proxy413.isPayloadTooLarge, isTrue);
      expect(localizeApiProblem(proxy413, zh), contains('超出单次请求大小上限'));

      final proxy429 = ApiProblemException.fromResponseData(
        status: 429,
        data: 'Too Many Requests',
        retryAfterSeconds: 25,
      );
      expect(proxy429.code, 'RATE_LIMITED');
      expect(proxy429.isRateLimited, isTrue);
      expect(localizeApiProblem(proxy429, zh), '操作过于频繁，请约 25 秒后再试');

      final raw500 = ApiProblemException.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/billing/me'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/api/v1/billing/me'),
            statusCode: 500,
            data: 'Internal Server Error',
          ),
          type: DioExceptionType.badResponse,
          message:
              'This exception was thrown because the response has a status code of 500 and RequestOptions.validateStatus was configured to throw for this status code.',
        ),
      );
      expect(raw500.status, 500);
      expect(raw500.code, 'HTTP_500');
      expect(raw500.detail, isEmpty);
      expect(localizeApiProblem(raw500, zh), '请求失败（500）');
      expect(localizeApiProblem(raw500, en), 'Request failed (500)');
      expect(
        localizeApiProblem(raw500, zh),
        isNot(contains('RequestOptions.validateStatus')),
      );
    });

    test('Capabilities and InstanceLimits decode new backend limits fields and defaults', () {
      const defaults = Capabilities();
      expect(defaults.maxAttachmentBytes, 20971520);
      expect(defaults.maxAttachmentsPerTask, 20);

      final parsed = Capabilities.fromJson(<String, dynamic>{
        'limits': <String, dynamic>{
          'max_ingest_chars': 30000,
          'max_plan_chars': 4000,
          'max_ingest_chunks': 10,
          'max_parser_upload_bytes': 2097152,
          'max_json_body_bytes': 1048576,
          'batch_threshold_chars': 2000,
        },
      });
      expect(parsed.limits?.maxIngestChars, 30000);
      expect(parsed.limits?.maxPlanChars, 4000);
      expect(parsed.limits?.maxIngestChunks, 10);
      expect(parsed.limits?.maxParserUploadBytes, 2097152);
      expect(parsed.limits?.maxJsonBodyBytes, 1048576);
    });
  });

  group('OnCueHttpClient', () {
    test('injects Bearer token, If-Match, and Idempotency-Key', () async {
      final mainDio = Dio();
      final adapter = _FakeHttpClientAdapter((opts) async {
        return ResponseBody.fromString(
          jsonEncode({'ok': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });
      mainDio.httpClientAdapter = adapter;

      final client = OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_secret_123',
        dioOverride: mainDio,
      );

      final res = await client.patchJson(
        '/api/v1/tasks/t_99',
        data: {'title': 'Updated'},
        expectedVersion: 7,
        useIdempotency: true,
      );

      expect(res['ok'], isTrue);
      final req = adapter.captured.single;
      expect(req.headers['Authorization'], 'Bearer tok_secret_123');
      expect(req.headers['If-Match'], '"v7"');
      expect(req.headers['Idempotency-Key'], isA<String>());
      expect((req.headers['Idempotency-Key'] as String).isNotEmpty, isTrue);
    });

    test('triggers onUnauthorized when authenticated call gets 401', () async {
      var unauthorizedCalled = false;
      final mainDio = Dio();
      mainDio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 401,
            'code': 'UNAUTHORIZED',
            'detail': 'Token expired',
          }),
          401,
          headers: {
            Headers.contentTypeHeader: ['application/problem+json'],
          },
        );
      });

      final client = OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'expired_tok',
        onUnauthorized: () => unauthorizedCalled = true,
        dioOverride: mainDio,
      );

      await expectLater(
        () => client.getJson('/api/v1/auth/me'),
        throwsA(
          isA<ApiProblemException>().having((e) => e.status, 'status', 401),
        ),
      );
      expect(unauthorizedCalled, isTrue);
    });

    test(
      'strips Authorization header on 302 S3 presigned attachment redirect',
      () async {
        final mainDio = Dio();
        final bareDio = Dio();

        final mainAdapter = _FakeHttpClientAdapter((opts) async {
          return ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': [
                'https://minio.example.net/bucket/obj?X-Amz-Sig=abc',
              ],
            },
          );
        });
        final bareAdapter = _FakeHttpClientAdapter((opts) async {
          return ResponseBody.fromBytes(
            Uint8List.fromList([1, 2, 3, 4]),
            200,
            headers: {
              Headers.contentTypeHeader: ['image/png'],
            },
          );
        });
        mainDio.httpClientAdapter = mainAdapter;
        bareDio.httpClientAdapter = bareAdapter;

        final client = OnCueHttpClient(
          baseUrl: 'https://oncue.example.com',
          tokenProvider: () async => 'tok_secret_123',
          dioOverride: mainDio,
          bareDioOverride: bareDio,
        );

        final downloaded = await client.downloadAttachmentBytes(
          '/api/v1/attachments/att_1/download',
          inline: true,
        );

        expect(downloaded.bytes, [1, 2, 3, 4]);
        expect(downloaded.contentType, 'image/png');
        expect(
          mainAdapter.captured.single.uri.toString(),
          'https://oncue.example.com/api/v1/attachments/att_1/download?inline=true',
        );
        expect(
          mainAdapter.captured.single.headers['Authorization'],
          'Bearer tok_secret_123',
        );
        expect(
          bareAdapter.captured.single.uri.toString(),
          'https://minio.example.net/bucket/obj?X-Amz-Sig=abc',
        );
        expect(
          bareAdapter.captured.single.headers.containsKey('Authorization'),
          isFalse,
        );
      },
    );

    test('rejects non-http(s) attachment redirect schemes with INVALID_REDIRECT and closes safely', () async {
      final mainDio = Dio();
      mainDio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        return ResponseBody.fromString(
          '',
          302,
          headers: {
            'location': ['file:///etc/passwd'],
          },
        );
      });

      final client = OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_secret_123',
        dioOverride: mainDio,
      );

      await expectLater(
        () => client.downloadAttachmentBytes(
          '/api/v1/attachments/att_1/download',
        ),
        throwsA(
          isA<ApiProblemException>()
              .having((e) => e.status, 'status', 502)
              .having((e) => e.code, 'code', 'INVALID_REDIRECT'),
        ),
      );
      client.close();
    });
  });
}

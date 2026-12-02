import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';

typedef AdapterHandler =
    Future<ResponseBody> Function(RequestOptions options);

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
  group('ApiProblemException', () {
    test('parses RFC 7807 problem+json codes cleanly', () {
      final err = ApiProblemException.fromResponseData(
        status: 409,
        data: {
          'type': 'https://oncue.dev/errors/HARD_LOCK_CONFLICT',
          'title': 'Target time slot conflicts with a hard-locked schedule block',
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
      expect(err.userMessage, '目标时段已有刚性锁定安排，无法直接排入。');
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
              'location': ['https://minio.example.net/bucket/obj?X-Amz-Sig=abc'],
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
  });
}

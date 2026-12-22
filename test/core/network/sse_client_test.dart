import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/providers/core_providers.dart';

class _StreamAdapter implements HttpClientAdapter {
  _StreamAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('SseFrameParser', () {
    test(
      'discards frames that lose the final blank line on disconnect',
      () async {
        final frames = await Stream.value('id: 7\ndata: {}\n')
            .transform(const SseFrameParser())
            .toList();
        expect(frames, isEmpty);
      },
    );

    test(
      'ignores : ping keepalive comments and reassembles split chunks',
      () async {
        final raw = [
          ': ping\n\n',
          'id: 101\nevent: task.',
          'created\ndata: {"hello":\n',
          'data: "world"}\n\n',
          'event: custom.unlisted_event\ndata: {"x":1}\r\n\r\n',
        ];

        final frames = await Stream<String>.fromIterable(raw)
            .transform(const SseFrameParser())
            .toList();

        expect(frames.length, 2);
        expect(frames[0].id, '101');
        expect(frames[0].event, 'task.created');
        expect(frames[0].data, '{"hello":\n"world"}');
        expect(frames[1].event, 'custom.unlisted_event');
        expect(frames[1].data, '{"x":1}');
      },
    );
  });

  group('OnCueSseClient', () {
    test('resumes from the last decoded event after a broken frame', () async {
      final dio = Dio();
      final saved = <String>[];
      final retry = Completer<RequestOptions>();
      var attempt = 0;
      dio.httpClientAdapter = _StreamAdapter((options) async {
        if (++attempt == 1) {
          return ResponseBody.fromString(
            'id: 41\ndata: {"event_id":41,"event_uid":"ev_41",'
            '"event_type":"task.created","occurred_at":"2026-12-02T10:00:00Z"}\n\n'
            'id: 42\ndata: {}\n\n'
            'id: 43\ndata: {"event_id":\n',
            200,
          );
        }
        retry.complete(options);
        return ResponseBody(const Stream.empty(), 200);
      });
      final client = OnCueSseClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'test',
        onLastEventIdChanged: saved.add,
        backoffOverride: (_) => Duration.zero,
        dioOverride: dio,
      );
      addTearDown(client.dispose);
      client.start();
      final request = await retry.future.timeout(const Duration(seconds: 3));
      client.stop();
      expect(saved, ['41']);
      expect(request.headers['Last-Event-ID'], '41');
      expect(request.queryParameters['after_event_id'], '41');
    });

    test(
      'streams events with Bearer auth and replays Last-Event-ID on reconnect',
      () async {
        var attempt = 0;
        final dio = Dio();
        late _StreamAdapter adapter;

        adapter = _StreamAdapter((opts) async {
          attempt += 1;
          final controller = StreamController<Uint8List>();
          if (attempt == 1) {
            controller.add(
              utf8.encode(
                ': ping\n\n'
                'id: 42\n'
                'event: task.updated\n'
                'data: {"event_id":42,"event_uid":"ev_42","event_type":"task.updated","schema_version":1,"occurred_at":"2026-12-02T10:00:00Z","scope_id":"default","actor_id":"u_1","payload":{"task_id":"t_1"}}\n\n',
              ),
            );
            // Close stream to trigger reconnect
            unawaited(controller.close());
          } else {
            controller.add(
              utf8.encode(
                'id: 43\n'
                'event: notification.created\n'
                'data: {"event_id":43,"event_uid":"ev_43","event_type":"notification.created","schema_version":1,"occurred_at":"2026-12-02T10:00:05Z","scope_id":null,"actor_id":null,"payload":{"title":"hi"}}\n\n',
              ),
            );
          }
          return ResponseBody(controller.stream, 200);
        });
        dio.httpClientAdapter = adapter;

        final client = OnCueSseClient(
          baseUrl: 'https://oncue.example.com',
          tokenProvider: () async => 'tok_live',
          dioOverride: dio,
        );

        final received = <String>[];
        final done = Completer<void>();
        final sub = client.events.listen((ev) {
          received.add('${ev.eventId}:${ev.eventType}');
          if (received.length >= 2 && !done.isCompleted) {
            done.complete();
          }
        });

        client.start();
        await done.future.timeout(const Duration(seconds: 5));
        await sub.cancel();
        client.dispose();

        expect(received, ['42:task.updated', '43:notification.created']);
        expect(
          adapter.requests.first.headers['Authorization'],
          'Bearer tok_live',
        );
        expect(adapter.requests[1].headers['Last-Event-ID'], '42');
        expect(adapter.requests[1].queryParameters['after_event_id'], '42');
      },
    );

    test('handles 429 connection cap with Retry-After notice and rateLimited state before recovering', () async {
      var attempt = 0;
      final dio = Dio();
      Duration? observedPlannedDelay;

      dio.httpClientAdapter = _StreamAdapter((opts) async {
        attempt += 1;
        if (attempt == 1) {
          final errBody = ResponseBody.fromString(
            jsonEncode({
              'status': 429,
              'code': 'RATE_LIMITED',
              'detail': '实时同步连接数已达上限，请关闭多余页面后重试。',
              'meta': {'limit': 10, 'retry_after_seconds': 5},
            }),
            429,
            headers: {
              Headers.contentTypeHeader: ['application/problem+json'],
              'retry-after': ['5'],
            },
          );
          return errBody;
        }
        final controller = StreamController<Uint8List>();
        addTearDown(controller.close);
        controller.add(
          utf8.encode(
            'id: 77\n'
            'event: task.updated\n'
            'data: {"event_id":77,"event_uid":"ev_77","event_type":"task.updated","schema_version":1,"occurred_at":"2026-12-04T00:00:00Z","scope_id":"default","actor_id":"u_1","payload":{"task_id":"t_9"}}\n\n',
          ),
        );
        return ResponseBody(controller.stream, 200);
      });

      final client = OnCueSseClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_live',
        backoffOverride: (planned) {
          observedPlannedDelay = planned;
          return const Duration(milliseconds: 20);
        },
        dioOverride: dio,
      );

      final states = <SseConnectionState>[];
      final notices = <String?>[];
      final connectedDone = Completer<void>();

      final stateSub = client.stateStream.listen((st) {
        states.add(st);
        if (st == SseConnectionState.connected && !connectedDone.isCompleted) {
          connectedDone.complete();
        }
      });
      final noticeSub = client.noticeStream.listen(notices.add);

      client.start();
      await connectedDone.future.timeout(const Duration(seconds: 5));
      await stateSub.cancel();
      await noticeSub.cancel();
      client.dispose();

      expect(attempt, 2);
      expect(observedPlannedDelay, const Duration(seconds: 5));
      expect(states, contains(SseConnectionState.rateLimited));
      expect(states.last, SseConnectionState.connected);
      expect(
        notices.any((n) => n != null && n.contains('实时同步连接数已达上限')),
        isTrue,
      );
      expect(notices.last, isNull);
    });

    test('OnCueSseClient emits reconnected event and Riverpod SSE providers replay current state on late subscription', () async {
      var attempt = 0;
      final controller = StreamController<Uint8List>();
      addTearDown(controller.close);
      final dio = Dio();
      dio.httpClientAdapter = _StreamAdapter((opts) async {
        attempt++;
        if (attempt == 1) {
          throw DioException.connectionError(
            requestOptions: opts,
            reason: 'offline',
          );
        }
        controller.add(Uint8List.fromList(utf8.encode(': ping\n\n')));
        return ResponseBody(controller.stream, 200);
      });

      final client = OnCueSseClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_live',
        backoffOverride: (_) => const Duration(milliseconds: 10),
        dioOverride: dio,
      );
      addTearDown(client.dispose);

      final reconnectedCompleter = Completer<void>();
      final reconnectSub = client.reconnected.listen((_) {
        if (!reconnectedCompleter.isCompleted) {
          reconnectedCompleter.complete();
        }
      });
      addTearDown(reconnectSub.cancel);

      client.start();
      await reconnectedCompleter.future.timeout(const Duration(seconds: 5));
      expect(client.state, SseConnectionState.connected);

      // Late-subscribing container immediately replays connected state.
      final container = ProviderContainer(
        overrides: [sseClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      final replayedState = await container.read(
        sseConnectionStateProvider.future,
      );
      final replayedNotice = await container.read(
        sseStatusNoticeProvider.future,
      );
      expect(replayedState, SseConnectionState.connected);
      expect(replayedNotice, isNull);
    });
  });
}

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';

import '../models/models.dart';
import 'oncue_http_client.dart';

class SseFrame {
  const SseFrame({
    this.id,
    this.event = 'message',
    required this.data,
  });

  final String? id;
  final String event;
  final String data;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SseFrame &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          event == other.event &&
          data == other.data;

  @override
  int get hashCode => Object.hash(id, event, data);
}

/// Parses raw SSE text chunks into structured [SseFrame] objects.
///
/// Handles `\r\n`/`\n` line endings, ignores comment/heartbeat lines (such as
/// `oncue-core`'s 15-second `: ping`), joins multi-line `data:` segments, and
/// accepts arbitrary event types without hardcoding an allowlist.
class SseFrameParser extends StreamTransformerBase<String, SseFrame> {
  const SseFrameParser();

  @override
  Stream<SseFrame> bind(Stream<String> stream) {
    return Stream<SseFrame>.multi((controller) {
      var lineBuf = '';
      String? currentId;
      var currentEvent = 'message';
      final dataLines = <String>[];

      void flushFrame() {
        if (dataLines.isEmpty && currentId == null && currentEvent == 'message') {
          return;
        }
        if (dataLines.isNotEmpty) {
          controller.add(
            SseFrame(
              id: currentId,
              event: currentEvent,
              data: dataLines.join('\n'),
            ),
          );
        }
        currentId = null;
        currentEvent = 'message';
        dataLines.clear();
      }

      void processLine(String rawLine) {
        final line = rawLine.endsWith('\r')
            ? rawLine.substring(0, rawLine.length - 1)
            : rawLine;
        if (line.isEmpty) {
          flushFrame();
          return;
        }
        if (line.startsWith(':')) {
          return;
        }
        final colonIdx = line.indexOf(':');
        final String field;
        var value = '';
        if (colonIdx == -1) {
          field = line;
        } else {
          field = line.substring(0, colonIdx);
          value = line.substring(colonIdx + 1);
          if (value.startsWith(' ')) {
            value = value.substring(1);
          }
        }
        switch (field) {
          case 'id':
            if (!value.contains('\u0000')) {
              currentId = value;
            }
          case 'event':
            currentEvent = value.isEmpty ? 'message' : value;
          case 'data':
            dataLines.add(value);
          default:
            break;
        }
      }

      late final StreamSubscription<String> sub;
      sub = stream.listen(
        (chunk) {
          lineBuf += chunk;
          var start = 0;
          while (true) {
            final nl = lineBuf.indexOf('\n', start);
            if (nl == -1) {
              lineBuf = lineBuf.substring(start);
              break;
            }
            processLine(lineBuf.substring(start, nl));
            start = nl + 1;
          }
        },
        onError: controller.addError,
        onDone: () {
          if (lineBuf.isNotEmpty) {
            processLine(lineBuf);
            lineBuf = '';
          }
          flushFrame();
          controller.close();
        },
        cancelOnError: false,
      );
      controller.onCancel = sub.cancel;
    });
  }
}

enum SseConnectionState { disconnected, connecting, connected, reconnecting }

/// Persistent SSE client subscribed to `/api/v1/me/events` with
/// `Authorization: Bearer`, `Last-Event-ID`, `?after_event_id=`, and
/// exponential backoff reconnect (`800ms` -> `12000ms`).
class OnCueSseClient {
  OnCueSseClient({
    required this.baseUrl,
    required this._tokenProvider,
    String? initialLastEventId,
    this._onLastEventIdChanged,
    Dio? dioOverride,
  }) : _lastEventId = initialLastEventId,
       _dio =
           dioOverride ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 15),
             ),
           ) {
    if (dioOverride != null) {
      _dio.options.baseUrl = baseUrl;
    }
  }

  final String baseUrl;
  final TokenProvider _tokenProvider;
  final void Function(String eventId)? _onLastEventIdChanged;
  final Dio _dio;

  final _eventsController = StreamController<OnCueDomainEvent>.broadcast();
  final _stateController = StreamController<SseConnectionState>.broadcast();

  Stream<OnCueDomainEvent> get events => _eventsController.stream;
  Stream<SseConnectionState> get stateStream => _stateController.stream;

  SseConnectionState _state = SseConnectionState.disconnected;
  SseConnectionState get state => _state;

  String? _lastEventId;
  String? get lastEventId => _lastEventId;

  bool _disposed = false;
  bool _running = false;
  int _connectEpoch = 0;
  CancelToken? _cancelToken;
  Timer? _reconnectTimer;
  int _backoffMs = 800;

  void _setState(SseConnectionState next) {
    if (_disposed || _state == next) return;
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  void start() {
    if (_disposed || _running) return;
    _running = true;
    _backoffMs = 800;
    _connectEpoch++;
    unawaited(_connect(_connectEpoch));
  }

  /// Forces an immediate reconnect (e.g. on `AppLifecycleState.resumed` or
  /// network recovery), cancelling any pending backoff timer and replaying
  /// from [lastEventId].
  void reconnectNow() {
    if (_disposed || !_running) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final oldToken = _cancelToken;
    _cancelToken = null;
    oldToken?.cancel('reconnectNow');
    _backoffMs = 800;
    _connectEpoch++;
    unawaited(_connect(_connectEpoch));
  }

  void stop() {
    _running = false;
    _connectEpoch++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final oldToken = _cancelToken;
    _cancelToken = null;
    oldToken?.cancel('stopped');
    _setState(SseConnectionState.disconnected);
  }

  Future<void> _connect(int epoch) async {
    if (_disposed || !_running || epoch != _connectEpoch) return;
    final token = await _tokenProvider();
    if (_disposed ||
        !_running ||
        epoch != _connectEpoch ||
        token == null ||
        token.isEmpty) {
      if (token == null || token.isEmpty) {
        _setState(SseConnectionState.disconnected);
      }
      return;
    }

    _setState(
      _lastEventId == null
          ? SseConnectionState.connecting
          : SseConnectionState.reconnecting,
    );

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    try {
      final response = await _dio.get<ResponseBody>(
        '/api/v1/me/events',
        queryParameters: <String, dynamic>{
          if (_lastEventId != null) 'after_event_id': _lastEventId,
        },
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: Duration.zero,
          headers: <String, dynamic>{
            'Authorization': 'Bearer $token',
            'Accept': 'text/event-stream',
            'Cache-Control': 'no-cache',
            if (_lastEventId != null) 'Last-Event-ID': _lastEventId,
          },
        ),
      );

      final body = response.data;
      if (body == null) {
        if (epoch == _connectEpoch) _scheduleReconnect();
        return;
      }

      if (epoch != _connectEpoch) return;
      _backoffMs = 800;
      _setState(SseConnectionState.connected);

      final frameStream = body.stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const SseFrameParser());

      await for (final frame in frameStream) {
        if (_disposed ||
            !_running ||
            epoch != _connectEpoch ||
            cancelToken.isCancelled) {
          break;
        }
        if (frame.id != null && frame.id!.isNotEmpty) {
          _lastEventId = frame.id;
          _onLastEventIdChanged?.call(frame.id!);
        }
        try {
          final parsed = jsonDecode(frame.data);
          if (parsed is Map<String, dynamic>) {
            _eventsController.add(OnCueDomainEvent.fromJson(parsed));
          } else if (parsed is Map) {
            _eventsController.add(
              OnCueDomainEvent.fromJson(
                parsed.map((k, v) => MapEntry(k.toString(), v)),
              ),
            );
          }
        } catch (_) {
          // Ignore malformed JSON frames without breaking the SSE stream.
        }
      }

      if (!_disposed &&
          _running &&
          epoch == _connectEpoch &&
          !cancelToken.isCancelled) {
        _scheduleReconnect();
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) || epoch != _connectEpoch) return;
      if (e.response?.statusCode == 401) {
        stop();
        return;
      }
      _scheduleReconnect();
    } catch (_) {
      if (epoch == _connectEpoch) {
        _scheduleReconnect();
      }
    }
  }

  void _scheduleReconnect() {
    if (_disposed || !_running) return;
    _setState(SseConnectionState.reconnecting);
    final delayMs = _backoffMs;
    _backoffMs = min(12000, (_backoffMs * 1.8).round());
    final scheduledEpoch = _connectEpoch;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!_disposed && _running && scheduledEpoch == _connectEpoch) {
        unawaited(_connect(scheduledEpoch));
      }
    });
  }

  void dispose() {
    _disposed = true;
    stop();
    unawaited(_eventsController.close());
    unawaited(_stateController.close());
  }
}

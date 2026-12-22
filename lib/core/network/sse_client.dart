import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';

import '../models/models.dart';
import 'api_problem.dart';
import 'oncue_http_client.dart';

class SseFrame {
  const SseFrame({this.id, this.event = 'message', required this.data});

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
        if (dataLines.isEmpty &&
            currentId == null &&
            currentEvent == 'message') {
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
        // Only a blank line ends an event. EOF may be a disconnect mid-frame.
        onDone: controller.close,
        cancelOnError: false,
      );
      controller.onCancel = sub.cancel;
    });
  }
}

enum SseConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  rateLimited,
}

/// Persistent SSE client subscribed to `/api/v1/me/events` with
/// `Authorization: Bearer`, `Last-Event-ID`, `?after_event_id=`,
/// exponential backoff reconnect (`800ms` -> `12000ms`), and `429 Retry-After` backoff.
class OnCueSseClient {
  OnCueSseClient({
    required this.baseUrl,
    required this._tokenProvider,
    this._localeTagProvider,
    String? initialLastEventId,
    this._onLastEventIdChanged,
    this._onNoticeChanged,
    this._onUnauthorized,
    this._onReconnected,
    this._backoffOverride,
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
  final LocaleTagProvider? _localeTagProvider;
  final void Function(String eventId)? _onLastEventIdChanged;
  final void Function(String? notice)? _onNoticeChanged;
  final void Function()? _onUnauthorized;
  final void Function()? _onReconnected;
  final Duration Function(Duration planned)? _backoffOverride;
  final Dio _dio;

  final _eventsController = StreamController<OnCueDomainEvent>.broadcast();
  final _stateController = StreamController<SseConnectionState>.broadcast();
  final _noticeController = StreamController<String?>.broadcast();
  final _reconnectedController = StreamController<void>.broadcast();

  Stream<OnCueDomainEvent> get events => _eventsController.stream;
  Stream<SseConnectionState> get stateStream => _stateController.stream;
  Stream<String?> get noticeStream => _noticeController.stream;
  Stream<void> get reconnected => _reconnectedController.stream;

  SseConnectionState _state = SseConnectionState.disconnected;
  SseConnectionState get state => _state;

  String? _lastEventId;
  String? get lastEventId => _lastEventId;

  String? _lastErrorMessage;
  String? get lastErrorMessage => _lastErrorMessage;

  int? _retryAfterSeconds;
  int? get retryAfterSeconds => _retryAfterSeconds;

  bool _disposed = false;
  bool _running = false;
  bool _hadDisconnect = false;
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

  void _setNotice(String? message, {int? retryAfter}) {
    if (_disposed) return;
    final changed =
        _lastErrorMessage != message || _retryAfterSeconds != retryAfter;
    _lastErrorMessage = message;
    _retryAfterSeconds = retryAfter;
    if (changed) {
      _onNoticeChanged?.call(message);
      if (!_noticeController.isClosed) {
        _noticeController.add(message);
      }
    }
  }

  void start() {
    if (_disposed || _running) return;
    _running = true;
    _hadDisconnect = false;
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
    _hadDisconnect = true;
    _backoffMs = 800;
    _setNotice(null);
    _connectEpoch++;
    unawaited(_connect(_connectEpoch));
  }

  void stop() {
    _running = false;
    _hadDisconnect = false;
    _connectEpoch++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final oldToken = _cancelToken;
    _cancelToken = null;
    oldToken?.cancel('stopped');
    _setNotice(null);
    _setState(SseConnectionState.disconnected);
  }

  Future<({String? detail, int? retryAfterSeconds})> _extractSseErrorBody(
    Response<dynamic>? response,
  ) async {
    if (response == null) {
      return (detail: null, retryAfterSeconds: null);
    }
    final headerSeconds = parseRetryAfterSeconds(
      headerValue: response.headers.value('retry-after'),
    );
    final data = response.data;
    if (data == null) {
      return (detail: null, retryAfterSeconds: headerSeconds);
    }

    Object? decoded = data;
    if (data is ResponseBody) {
      try {
        final bytes = <int>[];
        const maxBytes = 4096;
        await for (final chunk in data.stream.timeout(
          const Duration(seconds: 1),
        )) {
          final remaining = maxBytes - bytes.length;
          if (remaining <= 0) break;
          bytes.addAll(
            chunk.length <= remaining ? chunk : chunk.take(remaining),
          );
          if (bytes.length >= maxBytes) break;
        }
        if (bytes.isEmpty) {
          return (detail: null, retryAfterSeconds: headerSeconds);
        }
        decoded = utf8.decode(bytes, allowMalformed: true);
      } catch (_) {
        return (detail: null, retryAfterSeconds: headerSeconds);
      }
    }

    Map<String, dynamic>? map;
    if (decoded is Map<String, dynamic>) {
      map = decoded;
    } else if (decoded is Map) {
      map = decoded.map((k, v) => MapEntry(k.toString(), v));
    } else if (decoded is String && decoded.trim().startsWith('{')) {
      try {
        final parsed = jsonDecode(decoded);
        if (parsed is Map) {
          map = parsed.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {
        map = null;
      }
    }
    if (map != null) {
      final rawMeta = map['meta'];
      final metaRetry = rawMeta is Map ? rawMeta['retry_after_seconds'] : null;
      final rawDetail = map['detail']?.toString().trim();
      return (
        detail: (rawDetail != null && rawDetail.isNotEmpty) ? rawDetail : null,
        retryAfterSeconds: parseRetryAfterSeconds(
          metaValue: metaRetry,
          headerValue: headerSeconds?.toString(),
        ),
      );
    }
    return (detail: null, retryAfterSeconds: headerSeconds);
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
            if (_localeTagProvider != null)
              'Accept-Language': _localeTagProvider(),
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
      _setNotice(null);
      _setState(SseConnectionState.connected);
      if (_hadDisconnect) {
        _hadDisconnect = false;
        _onReconnected?.call();
        if (!_reconnectedController.isClosed) {
          _reconnectedController.add(null);
        }
      }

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
        final OnCueDomainEvent event;
        try {
          final parsed = jsonDecode(frame.data);
          if (parsed is! Map<String, dynamic>) continue;
          event = OnCueDomainEvent.fromJson(parsed);
        } catch (_) {
          // Keep the previous replay cursor when decoding fails.
          continue;
        }
        _eventsController.add(event);
        final id = frame.id;
        if (id != null && id.isNotEmpty) {
          _lastEventId = id;
          _onLastEventIdChanged?.call(id);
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
      final status = e.response?.statusCode;
      if (status == 401) {
        stop();
        _onUnauthorized?.call();
        return;
      }
      if (status == 429) {
        final info = await _extractSseErrorBody(e.response);
        if (_disposed || !_running || epoch != _connectEpoch) return;
        final headerRetry = parseRetryAfterSeconds(
          headerValue: e.response?.headers.value('retry-after'),
        );
        final waitSec = max(
          info.retryAfterSeconds ?? headerRetry ?? 5,
          (_backoffMs / 1000).ceil(),
        ).clamp(1, 60);
        _backoffMs = min(60000, max(_backoffMs * 2, waitSec * 1000));
        final msg = info.detail ?? '实时同步连接数已达上限，请关闭多余设备或页面后重试';
        _setNotice(msg, retryAfter: waitSec);
        _scheduleReconnect(
          targetState: SseConnectionState.rateLimited,
          plannedDelay: Duration(seconds: waitSec),
          advanceBackoff: false,
        );
        return;
      }
      _setNotice(null);
      _scheduleReconnect();
    } catch (_) {
      if (epoch == _connectEpoch) {
        _setNotice(null);
        _scheduleReconnect();
      }
    }
  }

  void _scheduleReconnect({
    SseConnectionState targetState = SseConnectionState.reconnecting,
    Duration? plannedDelay,
    bool advanceBackoff = true,
  }) {
    if (_disposed || !_running) return;
    _hadDisconnect = true;
    _setState(targetState);
    final planned = plannedDelay ?? Duration(milliseconds: _backoffMs);
    if (advanceBackoff) {
      _backoffMs = min(12000, (_backoffMs * 1.8).round());
    }
    final effectiveDelay = _backoffOverride?.call(planned) ?? planned;
    final scheduledEpoch = _connectEpoch;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(effectiveDelay, () {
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
    unawaited(_noticeController.close());
    unawaited(_reconnectedController.close());
  }
}

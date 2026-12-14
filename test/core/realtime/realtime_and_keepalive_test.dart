import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/push/push_transport.dart';
import 'package:oncue_client/core/realtime/realtime_coordinator.dart';
import 'package:oncue_client/core/routing/app_router.dart';
import 'package:oncue_client/core/routing/deep_link_handler.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingReminderService implements ReminderService {
  final List<String> cancelledTaskIds = <String>[];
  final List<({String dedupeKey, String title, String body, String routePayload})>
  instantNotifications =
      <({String dedupeKey, String title, String body, String routePayload})>[];
  final Set<String> _shownKeys = <String>{};
  bool cancelledAll = false;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> cancelAll() async {
    cancelledAll = true;
  }

  @override
  Future<void> cancelForTask(String taskId) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> initialize({
    void Function(String taskId)? onTapTask,
    void Function(String routePath)? onTapRoute,
  }) async {}

  @override
  Future<void> requestExactAlarmPermission() async {}

  @override
  Future<void> showInstantNotification({
    required String dedupeKey,
    required String title,
    required String body,
    required String routePayload,
  }) async {
    if (_shownKeys.contains(dedupeKey)) return;
    _shownKeys.add(dedupeKey);
    instantNotifications.add((
      dedupeKey: dedupeKey,
      title: title,
      body: body,
      routePayload: routePayload,
    ));
  }

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
  }) async {}
}

class _MemoryTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok_rt';

  @override
  Future<void> writeToken(String instanceId, String token) async {}
}

class _StaticAuthController extends AuthController {
  _StaticAuthController(this._state);

  final AuthState _state;

  @override
  AuthState build() => _state;
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

class _FakeDeepLinkSource implements DeepLinkSource {
  _FakeDeepLinkSource({this.initial});

  final Uri? initial;
  final StreamController<Uri> controller = StreamController<Uri>.broadcast();

  @override
  Future<Uri?> getInitialLink() async => initial;

  @override
  Stream<Uri> get uriLinkStream => controller.stream;
}

class _StubNotificationDriver implements NotificationDriver {
  final List<int> cancelled = <int>[];
  final List<({int id, String title, String body, String? payload})> instant =
      <({int id, String title, String body, String? payload})>[];

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> initialize({void Function(String? payload)? onSelect}) async {}

  @override
  Future<void> requestExactAlarmPermission() async {}

  @override
  Future<void> schedule(PlannedReminder item) async {}

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    instant.add((id: id, title: title, body: body, payload: payload));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('joining a workspace refreshes the roster and reclaimed tasks', () async {
    var scopeReads = 0;
    var rosterReads = 0;
    var scheduleReads = 0;
    final container = ProviderContainer(
      overrides: [
        scopesProvider.overrideWith((ref) async {
          scopeReads++;
          return const CachedData(data: <Scope>[], isFromOfflineCache: false);
        }),
        membersByScopeProvider.overrideWith((ref) async {
          rosterReads++;
          return const CachedData(
            data: <String, List<ScopeMember>>{},
            isFromOfflineCache: false,
          );
        }),
        myScheduleProvider.overrideWith((ref) async {
          scheduleReads++;
          return const CachedData(
            data: MyScheduleResponse(),
            isFromOfflineCache: false,
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    final coordinator = Provider((ref) => RealtimeCoordinator(ref));
    await container.read(scopesProvider.future);
    await container.read(membersByScopeProvider.future);
    await container.read(myScheduleProvider.future);
    for (final type in ['member.added', 'member.shadow_promoted']) {
      await container.read(coordinator).handleDomainEvent(
        OnCueDomainEvent(
          eventId: scopeReads,
          eventUid: 'evt_$scopeReads',
          eventType: type,
          occurredAt: DateTime.utc(2026, 12, 14),
        ),
      );
      await container.read(scopesProvider.future);
      await container.read(membersByScopeProvider.future);
      await container.read(myScheduleProvider.future);
    }
    expect(scopeReads, 3);
    expect(rosterReads, 3);
    expect(scheduleReads, 3);
  });

  test('OnCueSseClient reconnectNow sends Last-Event-ID immediately and triggers callback', () async {
    var connectCount = 0;
    final capturedHeaders = <Map<String, dynamic>>[];
    final capturedParams = <Map<String, dynamic>>[];

    final dio = Dio();
    dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
      connectCount++;
      capturedHeaders.add(Map<String, dynamic>.from(opts.headers));
      capturedParams.add(Map<String, dynamic>.from(opts.queryParameters));
      final frame =
          'id: evt_${connectCount * 10}\n'
          'event: notification.created\n'
          'data: {"event_id":${connectCount * 10},"event_uid":"u_$connectCount","event_type":"notification.created","occurred_at":"2026-12-03T10:00:00Z","payload":{"title":"Synced"}}\n\n';
      return ResponseBody.fromBytes(
        utf8.encode(frame),
        200,
        headers: const {
          Headers.contentTypeHeader: ['text/event-stream'],
        },
      );
    });

    final savedIds = <String>[];
    final sse = OnCueSseClient(
      baseUrl: 'https://oncue.example.com',
      tokenProvider: () async => 'tok_sse',
      initialLastEventId: 'evt_5',
      onLastEventIdChanged: savedIds.add,
      dioOverride: dio,
    );

    sse.start();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(capturedHeaders.first['Last-Event-ID'], 'evt_5');
    expect(capturedParams.first['after_event_id'], 'evt_5');
    expect(savedIds, contains('evt_10'));

    sse.reconnectNow();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(capturedHeaders.last['Last-Event-ID'], 'evt_10');
    expect(capturedParams.last['after_event_id'], 'evt_10');
    sse.dispose();
  });

  test('RealtimeCoordinator catches up unread notifications on lifecycle resume & connectivity restore with deduplication', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final reminders = _RecordingReminderService();
    var unreadCalls = 0;
    final nowUtc = DateTime.now().toUtc();

    final connectivityController =
        StreamController<List<ConnectivityResult>>.broadcast();
    addTearDown(connectivityController.close);

    final dio = Dio();
    dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
      if (opts.path == '/api/v1/me/notifications') {
        if (opts.queryParameters['unread_only'] == true) {
          unreadCalls++;
        }
        return ResponseBody.fromString(
          jsonEncode({
            'items': [
              {
                'notif_id': 'unot_missed_1',
                'category': 'schedule',
                'kind': 'TASK_ASSIGNED',
                'title': '新分配任务',
                'body': '请确认接口文档更新',
                'action_type': 'OPEN_TASK',
                'action_target_id': 'task_99',
                'read': false,
                'created_at': nowUtc.toIso8601String(),
              },
            ],
            'unread_count': 1,
            'total': 1,
          }),
          200,
          headers: const {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
      if (opts.path == '/api/v1/me/events') {
        return ResponseBody.fromBytes(
          utf8.encode(': ping\n\n'),
          200,
          headers: const {
            Headers.contentTypeHeader: ['text/event-stream'],
          },
        );
      }
      return ResponseBody.fromString(
        '{}',
        404,
        headers: const {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    final sse = OnCueSseClient(
      baseUrl: 'https://oncue.example.com',
      tokenProvider: () async => 'tok_rt',
      dioOverride: dio,
    );
    final api = OnCueApiClient(
      OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_rt',
        dioOverride: dio,
      ),
    );

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
        reminderServiceProvider.overrideWithValue(reminders),
        apiClientProvider.overrideWithValue(api),
        sseClientProvider.overrideWithValue(sse),
        connectivityStreamProvider.overrideWith(
          (ref) => connectivityController.stream,
        ),
        authControllerProvider.overrideWith(
          () => _StaticAuthController(
            const AuthState(
              status: AuthStatus.authenticated,
              user: User(
                userId: 'u_1',
                username: 'alice',
                displayName: 'Alice',
                personalScopeId: 'personal/u_1',
                preferences: UserPreferences(),
              ),
              capabilities: Capabilities(),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(instanceRegistryProvider.notifier)
        .upsertAndActivate(baseUrl: 'https://oncue.example.com', name: 'Local');

    sse.start();
    final coord = container.read(realtimeCoordinatorProvider);

    await coord.onAppLifecycleChanged(AppLifecycleState.resumed);
    expect(unreadCalls, 1);
    expect(reminders.instantNotifications.length, 1);
    expect(
      reminders.instantNotifications.single.routePayload,
      '/tasks/task_99',
    );

    // Offline -> online transition triggers catch-up again, but deduplication prevents duplicate alert.
    await coord.handleConnectivityChanged([ConnectivityResult.none]);
    await coord.handleConnectivityChanged([ConnectivityResult.wifi]);
    expect(unreadCalls, 2);
    expect(reminders.instantNotifications.length, 1);

    // Completing task over SSE cancels its scheduled reminder immediately (no ghost notification).
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 88,
        eventUid: 'evt_88',
        eventType: 'task.completed',
        occurredAt: nowUtc,
        payload: const <String, dynamic>{'task_id': 'task_99'},
      ),
    );
    expect(reminders.cancelledTaskIds, ['task_99']);

    // Recent notification.dispatched event pushes instant alert with route.
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 89,
        eventUid: 'evt_89',
        eventType: 'notification.dispatched',
        occurredAt: nowUtc,
        payload: const <String, dynamic>{
          'notif_id': 'unot_live_89',
          'kind': 'BILLING_SUBSCRIPTION_UPDATED',
          'title': '订阅已开通',
          'body': 'Pro 团队版生效中',
        },
      ),
    );
    expect(reminders.instantNotifications.length, 2);
    expect(reminders.instantNotifications.last.routePayload, '/billing');
  });

  test('LocalReminderService.cancelForTask cancels exact reminder ID immediately', () async {
    final driver = _StubNotificationDriver();
    final service = LocalReminderService(driver: driver);
    await service.initialize();

    await service.cancelForTask('task_ghost_1');
    expect(driver.cancelled, [stableReminderId('task_ghost_1')]);
  });

  test('resolveNotificationRoute and DeepLinkHandler route billing and tasks cleanly', () async {
    expect(
      resolveNotificationRoute(kind: 'BILLING_SUBSCRIPTION_UPDATED'),
      '/billing',
    );
    expect(
      resolveNotificationRoute(actionType: 'OPEN_TASK', actionTargetId: 't_5'),
      '/tasks/t_5',
    );
    expect(
      resolveNotificationRoute(kind: 'REBALANCE_PROPOSED'),
      '/inbox',
    );
    expect(
      resolveNotificationRoute(kind: 'FACT_SEMANTIC_CHANGED'),
      '/facts',
    );
    expect(resolveNotificationRoute(kind: 'OTHER'), '/notifications');

    final source = _FakeDeepLinkSource(
      initial: Uri.parse('oncue://billing/result?order_id=ord_77&result=success'),
    );
    final handler = DeepLinkHandler(source: source);
    final received = <ParsedDeepLink>[];
    await handler.start(received.add);

    expect(received.length, 1);
    final first = received.first as BillingResultDeepLink;
    expect(first.orderId, 'ord_77');
    expect(first.result, 'success');

    source.controller.add(Uri.parse('oncue://tasks/t_42'));
    await Future<void>.delayed(Duration.zero);
    expect(received.length, 2);
    expect((received[1] as RouteDeepLink).routePath, '/tasks/t_42');
    await handler.dispose();
  });

  test('LocalOnlyPushTransport respects server capability gate', () async {
    const transport = LocalOnlyPushTransport();
    expect(
      PushTransport.serverSupportsPushDevices(const Capabilities()),
      isFalse,
    );
    expect(
      PushTransport.serverSupportsPushDevices(
        const Capabilities(features: <String, bool>{'push_devices': true}),
      ),
      isTrue,
    );
    var called = false;
    final registered = await transport.registerWithServer(
      capabilities: const Capabilities(features: {'push_devices': true}),
      submitRegistration: (_) async => called = true,
      deviceId: 'dev_1',
      platform: 'android',
    );
    expect(registered, isFalse);
    expect(called, isFalse);
  });

  test('normalizeDeepLinkUriToRoute maps oncue:// URIs into GoRouter paths cleanly', () {
    expect(
      normalizeDeepLinkUriToRoute(
        Uri.parse('oncue://billing/result?order_id=ord_1&result=success'),
        billingEnabled: true,
      ),
      '/billing?order_id=ord_1',
    );
    expect(
      normalizeDeepLinkUriToRoute(
        Uri.parse('oncue://billing/result?order_id=ord_1&result=success'),
        billingEnabled: false,
      ),
      '/schedule',
    );
    expect(
      normalizeDeepLinkUriToRoute(
        Uri.parse('oncue://tasks/t_42'),
        billingEnabled: false,
      ),
      '/tasks/t_42',
    );
    expect(
      normalizeDeepLinkUriToRoute(
        Uri.parse('/schedule'),
        billingEnabled: true,
      ),
      isNull,
    );
  });

  test('buildMacOsLaunchAgentPlist XML-escapes executable paths safely', () {
    const rawPath =
        "/Applications/On&Cue <Dev>\"O'Reilly\".app/Contents/MacOS/OnCue";
    final plist = buildMacOsLaunchAgentPlist(rawPath);

    expect(
      plist,
      contains('<key>Label</key><string>io.github.u4e0a.oncue</string>'),
    );
    expect(
      plist,
      contains(
        '<key>ProgramArguments</key><array><string>'
        '/Applications/On&amp;Cue &lt;Dev&gt;&quot;O&apos;Reilly&quot;.app/Contents/MacOS/OnCue'
        '</string><string>--minimized</string></array>',
      ),
    );
    expect(plist, contains('<key>RunAtLoad</key><true/>'));
  });

  test('formatMacOsTrayTitle adapts to tray icon availability and unread count', () {
    expect(formatMacOsTrayTitle(unreadCount: 0, hasIconImage: true), '');
    expect(formatMacOsTrayTitle(unreadCount: 4, hasIconImage: true), ' 4');
    expect(
      formatMacOsTrayTitle(unreadCount: 0, hasIconImage: false),
      'OnCue',
    );
    expect(
      formatMacOsTrayTitle(unreadCount: 3, hasIconImage: false),
      'OnCue (3)',
    );
  });

  test('DesktopTrayService.quitApp invokes exit handler only on macOS', () async {
    final macExitCodes = <int>[];
    final macTray = DesktopTrayService(
      platformOverride: TargetPlatform.macOS,
      exitProcess: macExitCodes.add,
    );
    await macTray.quitApp();
    expect(macExitCodes, [0]);

    final winExitCodes = <int>[];
    final winTray = DesktopTrayService(
      platformOverride: TargetPlatform.windows,
      exitProcess: winExitCodes.add,
    );
    await winTray.quitApp();
    expect(winExitCodes, isEmpty);
  });
}

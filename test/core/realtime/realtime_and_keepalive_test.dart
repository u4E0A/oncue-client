import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/app/app_router.dart';
import 'package:oncue_client/app/realtime_coordinator.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/push/push_transport.dart';
import 'package:oncue_client/core/realtime/background_catchup.dart';
import 'package:oncue_client/core/routing/deep_link_handler.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/instance_registry_store.dart';
import 'package:oncue_client/core/storage/notification_sync_store.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingReminderService implements ReminderService {
  final List<String> cancelledTaskIds = <String>[];
  final List<
    ({String dedupeKey, String title, String body, String routePayload})
  >
  instantNotifications =
      <({String dedupeKey, String title, String body, String routePayload})>[];
  final Set<String> _shownKeys = <String>{};
  int _sessionEpoch = 0;
  bool cancelledAll = false;
  bool failNextInstant = false;
  final List<List<TaskCard>> syncedTaskBatches = <List<TaskCard>>[];

  @override
  int get sessionEpoch => _sessionEpoch;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> cancelAll() async {
    _sessionEpoch++;
    cancelledAll = true;
  }

  @override
  Future<void> cancelForTask(String taskId) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> cancelForTaskIfDueAt(
    String taskId, {
    DateTime? dueAt,
    String? instanceId,
  }) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  void updateLocale(Locale locale) {}

  @override
  Future<void> initialize({
    void Function(String taskId)? onTapTask,
    void Function(String routePath)? onTapRoute,
  }) async {}

  @override
  Future<void> requestExactAlarmPermission() async {}

  @override
  Future<bool> showInstantNotification({
    required String dedupeKey,
    Iterable<String> dedupeKeys = const <String>[],
    required String title,
    required String body,
    required String routePayload,
  }) async {
    if (failNextInstant) {
      failNextInstant = false;
      return false;
    }
    final keys = <String>{dedupeKey, ...dedupeKeys}..removeWhere((e) => e.isEmpty);
    if (keys.any(_shownKeys.contains)) return true;
    _shownKeys.addAll(keys);
    instantNotifications.add((
      dedupeKey: dedupeKey,
      title: title,
      body: body,
      routePayload: routePayload,
    ));
    return true;
  }

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
    int? quietStartMin,
    int? quietEndMin,
    int workStartMin = 540,
    String timezone = 'Asia/Shanghai',
    String workPreset = 'STANDARD_9_18',
    int workEndMin = 1080,
    String? instanceId,
  }) async {
    syncedTaskBatches.add(tasks);
  }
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
  int refreshes = 0;
  @override
  Future<void> refresh() async {
    refreshes++;
    state = state.copyWith(isOfflineSession: false);
  }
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

  Future<void> dispose() => controller.close();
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
  void updateLocale(Locale locale) {}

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

  test(
    'joining a workspace refreshes the roster and reclaimed tasks',
    () async {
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
      final coordinator = Provider(RealtimeCoordinator.new);
      await container.read(scopesProvider.future);
      await container.read(membersByScopeProvider.future);
      await container.read(myScheduleProvider.future);
      for (final type in ['member.added', 'member.shadow_promoted']) {
        await container
            .read(coordinator)
            .handleDomainEvent(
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
    },
  );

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
    final firstEventSaved = Completer<void>();
    final secondConnectStarted = Completer<void>();
    final sse = OnCueSseClient(
      baseUrl: 'https://oncue.example.com',
      tokenProvider: () async => 'tok_sse',
      initialLastEventId: 'evt_5',
      onLastEventIdChanged: (id) {
        savedIds.add(id);
        if (id == 'evt_10' && !firstEventSaved.isCompleted) {
          firstEventSaved.complete();
        }
        if (id == 'evt_20' && !secondConnectStarted.isCompleted) {
          secondConnectStarted.complete();
        }
      },
      dioOverride: dio,
    );

    sse.start();
    await firstEventSaved.future.timeout(const Duration(seconds: 5));
    expect(capturedHeaders.first['Last-Event-ID'], 'evt_5');
    expect(capturedParams.first['after_event_id'], 'evt_5');
    expect(savedIds, contains('evt_10'));

    sse.reconnectNow();
    await secondConnectStarted.future.timeout(const Duration(seconds: 5));
    expect(capturedHeaders.last['Last-Event-ID'], 'evt_10');
    expect(capturedParams.last['after_event_id'], 'evt_10');
    sse.dispose();
  });

  test('RealtimeCoordinator catches up unread notifications on lifecycle resume & connectivity restore with deduplication', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'oncue_suppress_fg_notif_v1': false,
    });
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
              isOfflineSession: true,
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

    final auth = container.read(
      authControllerProvider.notifier,
    ) as _StaticAuthController;
    expect(auth.refreshes, 1);
    expect(container.read(authControllerProvider).isOfflineSession, isFalse);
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

  test(
    'LocalReminderService.cancelForTask cancels exact reminder ID immediately',
    () async {
      final driver = _StubNotificationDriver();
      final service = LocalReminderService(driver: driver);
      await service.initialize();

      await service.cancelForTask('task_ghost_1');
      expect(driver.cancelled, [stableReminderId('task_ghost_1')]);
    },
  );

  test('resolveNotificationRoute and DeepLinkHandler route billing and tasks cleanly', () async {
    expect(
      resolveNotificationRoute(kind: 'BILLING_SUBSCRIPTION_UPDATED'),
      '/billing',
    );
    expect(
      resolveNotificationRoute(actionType: 'OPEN_TASK', actionTargetId: 't_5'),
      '/tasks/t_5',
    );
    expect(resolveNotificationRoute(kind: 'REBALANCE_PROPOSED'), '/inbox');
    expect(resolveNotificationRoute(kind: 'FACT_SEMANTIC_CHANGED'), '/facts');
    expect(resolveNotificationRoute(kind: 'OTHER'), '/notifications');

    final source = _FakeDeepLinkSource(
      initial: Uri.parse(
        'oncue://billing/result?order_id=ord_77&result=success',
      ),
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
    await source.dispose();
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
      normalizeDeepLinkUriToRoute(Uri.parse('/schedule'), billingEnabled: true),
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

  test(
    'formatMacOsTrayTitle adapts to tray icon availability and unread count',
    () {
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
    },
  );

  test('DesktopTrayService.quitApp handles macOS, Windows graceful/fallback exit, idempotency, and unsupported platforms', () async {
    // macOS: closes main window and exits immediately.
    var macCloseCalls = 0;
    final macExitCodes = <int>[];
    final macTray = DesktopTrayService(
      platformOverride: TargetPlatform.macOS,
      closeMainWindow: () {
        macCloseCalls++;
        return true;
      },
      exitProcess: macExitCodes.add,
    );
    await macTray.quitApp();
    expect(macCloseCalls, 1);
    expect(macExitCodes, [0]);

    // Windows when close request fails (or no main window): falls back immediately.
    var winFailCloseCalls = 0;
    final winFailExitCodes = <int>[];
    final winFailTray = DesktopTrayService(
      platformOverride: TargetPlatform.windows,
      closeMainWindow: () {
        winFailCloseCalls++;
        return false;
      },
      exitProcess: winFailExitCodes.add,
    );
    await winFailTray.quitApp();
    expect(winFailCloseCalls, 1);
    expect(winFailExitCodes, [0]);

    // Windows when close request succeeds: allows graceful close first, then falls back.
    var winGracefulCloseCalls = 0;
    final winGracefulExitCodes = <int>[];
    final winGracefulTray = DesktopTrayService(
      platformOverride: TargetPlatform.windows,
      quitFallbackDelay: const Duration(milliseconds: 20),
      closeMainWindow: () {
        winGracefulCloseCalls++;
        return true;
      },
      exitProcess: winGracefulExitCodes.add,
    );
    addTearDown(winGracefulTray.dispose);
    await winGracefulTray.quitApp();
    await winGracefulTray.quitApp();
    expect(winGracefulCloseCalls, 1);
    expect(winGracefulExitCodes, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(winGracefulExitCodes, [0]);

    // dispose() cancels a pending Windows fallback exit timer.
    final winCancelExitCodes = <int>[];
    final winCancelTray = DesktopTrayService(
      platformOverride: TargetPlatform.windows,
      quitFallbackDelay: const Duration(milliseconds: 40),
      closeMainWindow: () => true,
      exitProcess: winCancelExitCodes.add,
    );
    await winCancelTray.quitApp();
    await winCancelTray.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(winCancelExitCodes, isEmpty);

    // Unsupported platform (Android): does not invoke exitProcess.
    final androidExitCodes = <int>[];
    final androidTray = DesktopTrayService(
      platformOverride: TargetPlatform.android,
      exitProcess: androidExitCodes.add,
    );
    await androidTray.quitApp();
    expect(androidExitCodes, isEmpty);
  });

  test('DesktopTrayService.handleMenuItemAction dispatches navigation routes and defers quit', () async {
    final routes = <String>[];
    final routeTray = DesktopTrayService(
      platformOverride: TargetPlatform.android,
    );
    await routeTray.initialize(
      minimizeToTray: true,
      onNavigateRoute: routes.add,
    );
    routeTray.handleMenuItemAction(TrayMenuAction.unread);
    routeTray.handleMenuItemAction(TrayMenuAction.schedule);
    routeTray.handleMenuItemAction(TrayMenuAction.inbox);
    routeTray.handleMenuItemAction(TrayMenuAction.settings);
    expect(routes, ['/notifications', '/schedule', '/inbox', '/settings']);

    final exitCodes = <int>[];
    final quitTray = DesktopTrayService(
      platformOverride: TargetPlatform.windows,
      closeMainWindow: () => false,
      exitProcess: exitCodes.add,
    );
    quitTray.handleMenuItemAction(TrayMenuAction.quit);
    expect(exitCodes, isEmpty);
    await Future<void>.delayed(Duration.zero);
    expect(exitCodes, [0]);
  });

  test('RealtimeCoordinator suppresses foreground OS popups by default while saving seen IDs, and alerts when paused or tray-hidden', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final reminders = _RecordingReminderService();
    final dio = Dio();
    final unreadIds = <Map<String, dynamic>>[];
    dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
      if (opts.path == '/api/v1/me/notifications') {
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'items': unreadIds,
            'unread_count': unreadIds.length,
          }),
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{}',
        200,
        headers: const <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    });
    final api = OnCueApiClient(
      OnCueHttpClient(
        baseUrl: 'https://example.com',
        tokenProvider: () async => 'tok_fg',
        dioOverride: dio,
      ),
    );
    final tray = DesktopTrayService(platformOverride: TargetPlatform.windows);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
        reminderServiceProvider.overrideWithValue(reminders),
        apiClientProvider.overrideWithValue(api),
        desktopTrayServiceProvider.overrideWithValue(tray),
        authControllerProvider.overrideWith(
          () => _StaticAuthController(
            const AuthState(
              status: AuthStatus.authenticated,
              user: User(
                userId: 'u_1',
                username: 'alice',
                displayName: 'Alice',
                personalScopeId: 'personal_u1',
                preferences: UserPreferences(),
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(instanceRegistryProvider.notifier)
        .upsertAndActivate(baseUrl: 'https://example.com', name: 'Test');
    final coord = container.read(realtimeCoordinatorProvider);
    final nowUtc = DateTime.now().toUtc();

    // Default: resumed + visible window => suppresses instant popup, but marks seen.
    await coord.onAppLifecycleChanged(AppLifecycleState.resumed);
    tray.setWindowHiddenForTest(false);
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 101,
        eventUid: 'evt_fg_1',
        eventType: 'notification.created',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'n_fg_1',
          'title': '前台新通知',
          'body': '应仅静默更新角标',
        },
      ),
    );
    expect(reminders.instantNotifications, isEmpty);

    // Even if later caught up while server still lists unread, seen ID prevents delayed duplicate popup.
    unreadIds.add(<String, dynamic>{
      'notif_id': 'n_fg_1',
      'kind': 'task_assigned',
      'title': '前台新通知',
      'body': '应仅静默更新角标',
      'is_read': false,
      'created_at': nowUtc.toIso8601String(),
    });
    await coord.catchUpUnread();
    expect(reminders.instantNotifications, isEmpty);

    // Paused => fires instant OS notification.
    await coord.onAppLifecycleChanged(AppLifecycleState.paused);
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 102,
        eventUid: 'evt_bg_1',
        eventType: 'notification.dispatched',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'n_bg_1',
          'title': '后台新通知',
          'body': '应弹出系统提醒',
        },
      ),
    );
    expect(reminders.instantNotifications.length, 1);
    expect(reminders.instantNotifications.last.dedupeKey, 'n_bg_1');

    // Resumed but window hidden to desktop tray => still fires OS notification.
    await coord.onAppLifecycleChanged(AppLifecycleState.resumed);
    tray.setWindowHiddenForTest(true);
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 103,
        eventUid: 'evt_tray_1',
        eventType: 'notification.dispatched',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'n_tray_1',
          'title': '托盘隐藏期间通知',
          'body': '窗口在托盘时仍应弹窗',
        },
      ),
    );
    expect(reminders.instantNotifications.length, 2);
    expect(reminders.instantNotifications.last.dedupeKey, 'n_tray_1');
  });

  test('RealtimeCoordinator resets selectedScopeFilterProvider when current user is removed from active scope', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
        reminderServiceProvider.overrideWithValue(_RecordingReminderService()),
        authControllerProvider.overrideWith(
          () => _StaticAuthController(
            const AuthState(
              status: AuthStatus.authenticated,
              user: User(
                userId: 'u_self',
                username: 'self',
                displayName: 'Self',
                personalScopeId: 'personal_self',
                preferences: UserPreferences(),
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(selectedScopeFilterProvider.notifier).select('team_a');
    final coord = container.read(realtimeCoordinatorProvider);
    final nowUtc = DateTime.now().toUtc();

    // Another teammate removed => keep current user's workspace filter.
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 104,
        eventUid: 'evt_rm_other',
        eventType: 'scope.member_removed',
        occurredAt: nowUtc,
        payload: <String, dynamic>{'scope_id': 'team_a', 'user_id': 'u_other'},
      ),
    );
    expect(container.read(selectedScopeFilterProvider), 'team_a');

    // Current user removed => reset filter to ALL.
    await coord.handleDomainEvent(
      OnCueDomainEvent(
        eventId: 105,
        eventUid: 'evt_rm_self',
        eventType: 'scope.member_removed',
        occurredAt: nowUtc,
        payload: <String, dynamic>{'scope_id': 'team_a', 'user_id': 'u_self'},
      ),
    );
    expect(container.read(selectedScopeFilterProvider), 'ALL');
  });

  test('OnCueSseClient stops and calls onUnauthorized on 401, and calls onReconnected after transient disconnect', () async {
    var unauthorizedCalls = 0;
    var attempt = 0;
    final dio401 = Dio();
    dio401.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
      attempt++;
      return ResponseBody.fromString('{"code":"UNAUTHORIZED"}', 401);
    });
    final sse401 = OnCueSseClient(
      baseUrl: 'https://example.com',
      tokenProvider: () async => 'expired_tok',
      onUnauthorized: () => unauthorizedCalls++,
      backoffOverride: (_) => const Duration(milliseconds: 5),
      dioOverride: dio401,
    );
    sse401.start();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(unauthorizedCalls, 1);
    expect(attempt, 1);
    expect(sse401.state, SseConnectionState.disconnected);
    sse401.dispose();

    var reconnectedCalls = 0;
    var reqCount = 0;
    final dioReconnect = Dio();
    dioReconnect.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
      reqCount++;
      if (reqCount == 1) {
        throw DioException.connectionError(
          requestOptions: opts,
          reason: 'transient',
        );
      }
      final controller = StreamController<Uint8List>();
      addTearDown(controller.close);
      controller.add(Uint8List.fromList(utf8.encode(': ping\n\n')));
      return ResponseBody(controller.stream, 200);
    });
    final sseReconnect = OnCueSseClient(
      baseUrl: 'https://example.com',
      tokenProvider: () async => 'valid_tok',
      onReconnected: () => reconnectedCalls++,
      backoffOverride: (_) => const Duration(milliseconds: 10),
      dioOverride: dioReconnect,
    );
    sseReconnect.start();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    expect(reqCount, greaterThanOrEqualTo(2));
    expect(reconnectedCalls, 1);
    expect(sseReconnect.state, SseConnectionState.connected);
    sseReconnect.dispose();
  });

  test(
    'DesktopTrayService.formatTrayTooltip adapts to unread count and SSE state',
    () {
      final tray = DesktopTrayService(
        platformOverride: TargetPlatform.windows,
        locale: const Locale('zh', 'CN'),
      );
      expect(tray.formatTrayTooltip(), 'OnCue · 离线');
      tray.updateConnectionState(SseConnectionState.connected);
      expect(tray.formatTrayTooltip(), 'OnCue · 实时同步');
      tray.updateConnectionState(SseConnectionState.reconnecting);
      expect(tray.formatTrayTooltip(), 'OnCue · 重连中');
      tray.updateConnectionState(SseConnectionState.rateLimited);
      expect(tray.formatTrayTooltip(), 'OnCue · 连接达上限');
      tray.updateUnreadCount(5);
      expect(tray.formatTrayTooltip(), 'OnCue · 5 条未读通知');
    },
  );

  test('parseOnCueDeepLink and normalizeDeepLinkUriToRoute handle reset-password URIs', () {
    final parsed = parseOnCueDeepLink(
      Uri.parse('oncue://reset-password?token=tok_reset_123'),
    );
    expect(parsed, isA<ResetPasswordDeepLink>());
    expect((parsed! as ResetPasswordDeepLink).token, 'tok_reset_123');
    expect(
      normalizeDeepLinkUriToRoute(
        Uri.parse('oncue://reset-password?token=tok_reset_123'),
        billingEnabled: false,
      ),
      '/auth?reset_token=tok_reset_123',
    );
  });

  test(
    'upsertAndActivate clears old reminders, deduplicates unot/ntf/broadcast IDs, and retries failed OS sends',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final reminders = _RecordingReminderService();
      final nowUtc = DateTime.now().toUtc();
      final unreadItems = <Map<String, dynamic>>[];
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/me/notifications') {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'items': unreadItems,
              'unread_count': unreadItems.length,
            }),
            200,
            headers: const <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          '{}',
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://srv-b.example.com',
          tokenProvider: () async => 'tok_r9',
          dioOverride: dio,
        ),
      );
      final tray = DesktopTrayService(platformOverride: TargetPlatform.windows);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(reminders),
          apiClientProvider.overrideWithValue(api),
          desktopTrayServiceProvider.overrideWithValue(tray),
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
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      // #10: upsertAndActivate switching from A to B calls cancelAll().
      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-a.example.com', name: 'A');
      reminders.cancelledAll = false;
      final instB = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-b.example.com', name: 'B');
      expect(reminders.cancelledAll, isTrue);

      final coord = container.read(realtimeCoordinatorProvider);
      final store = container.read(instanceRegistryStoreProvider);
      await coord.onAppLifecycleChanged(AppLifecycleState.paused);

      // #12: failed OS notification send does NOT persist seen ID and retries successfully.
      reminders.failNextInstant = true;
      final sseEvent = OnCueDomainEvent(
        eventId: 700,
        eventUid: 'evt_700',
        eventType: 'notification.dispatched',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'unot_700',
          'pending_notif_id': 'ntf_700',
          'title': 'Reminder',
          'body': 'Body',
        },
      );
      await coord.handleDomainEvent(sseEvent);
      expect(reminders.instantNotifications, isEmpty);
      expect(store.loadSeenNotifIds(instB.id), isEmpty);

      // Retry succeeds and persists BOTH unot_700 and ntf_700.
      await coord.handleDomainEvent(sseEvent);
      expect(reminders.instantNotifications, hasLength(1));
      expect(
        store.loadSeenNotifIds(instB.id),
        containsAll(<String>['unot_700', 'ntf_700']),
      );

      // #11: catchUpUnread returning the same notification does NOT pop up again.
      unreadItems.add(<String, dynamic>{
        'notif_id': 'unot_700',
        'kind': 'DUE_SOON',
        'title': 'Reminder',
        'body': 'Body',
        'detail': <String, dynamic>{'pending_notif_id': 'ntf_700'},
        'read': false,
        'created_at': nowUtc.toIso8601String(),
      });
      await coord.catchUpUnread();
      expect(reminders.instantNotifications, hasLength(1));

      // Broadcast ID also deduplicates SSE notification.created against unread catch-up.
      await coord.handleDomainEvent(
        OnCueDomainEvent(
          eventId: 701,
          eventUid: 'evt_701',
          eventType: 'notification.created',
          occurredAt: nowUtc,
          payload: <String, dynamic>{
            'broadcast_id': 'bcast_701',
            'title': 'Notice',
            'body': 'Maintenance',
          },
        ),
      );
      expect(reminders.instantNotifications, hasLength(2));
      unreadItems.add(<String, dynamic>{
        'notif_id': 'unot_b_701',
        'kind': 'PLATFORM_NOTICE',
        'title': 'Notice',
        'body': 'Maintenance',
        'detail': <String, dynamic>{'broadcast_id': 'bcast_701'},
        'read': false,
        'created_at': nowUtc.toIso8601String(),
      });
      await coord.catchUpUnread();
      expect(reminders.instantNotifications, hasLength(2));
    },
  );

  test(
    'performUnreadCatchup drops delayed response after switching instance and cancelAll',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final reminders = _RecordingReminderService();
      final gateA = Completer<void>();
      final nowUtc = DateTime.now().toUtc();

      final dioA = Dio();
      dioA.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        await gateA.future;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'items': <Map<String, dynamic>>[
              <String, dynamic>{
                'notif_id': 'unot_stale_a',
                'category': 'schedule',
                'kind': 'DUE_SOON',
                'title': 'Stale A',
                'body': 'From A',
                'read': false,
                'created_at': nowUtc.toIso8601String(),
              },
            ],
            'unread_count': 1,
            'total': 1,
          }),
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });
      final apiA = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://srv-a.example.com',
          tokenProvider: () async => 'tok_a',
          dioOverride: dioA,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(reminders),
        ],
      );
      addTearDown(container.dispose);

      final instA = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-a.example.com', name: 'A');
      final store = container.read(instanceRegistryStoreProvider);

      final futureA = performUnreadCatchup(
        api: apiA,
        store: store,
        instanceId: instA.id,
        reminders: reminders,
      );
      await Future<void>.delayed(Duration.zero);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-b.example.com', name: 'B');
      gateA.complete();
      final alerted = await futureA;
      expect(alerted, 0);
      expect(reminders.instantNotifications, isEmpty);
      expect(store.loadSeenNotifIds(instA.id), isEmpty);
    },
  );

  test(
    'RealtimeCoordinator.catchUpUnread ignores stale responses across switch, remove, and logout',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final reminders = _RecordingReminderService();
      final nowUtc = DateTime.now().toUtc();
      final gateA = Completer<void>();

      OnCueApiClient buildApi(String baseUrl, Future<void>? gate, String id) {
        final dio = Dio();
        dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
          if (opts.path.endsWith('/api/v1/me/notifications')) {
            if (gate != null) await gate;
            return ResponseBody.fromString(
              jsonEncode(<String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'notif_id': id,
                    'category': 'schedule',
                    'kind': 'DUE_SOON',
                    'title': 'Title $id',
                    'body': 'Body $id',
                    'read': false,
                    'created_at': nowUtc.toIso8601String(),
                  },
                ],
                'unread_count': 1,
                'total': 1,
              }),
              200,
              headers: const <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            '{}',
            200,
            headers: const <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });
        return OnCueApiClient(
          OnCueHttpClient(
            baseUrl: baseUrl,
            tokenProvider: () async => 'tok_$id',
            dioOverride: dio,
          ),
        );
      }

      var curApi = buildApi(
        'https://srv-a.example.com',
        gateA.future,
        'unot_a_old',
      );
      final authState = _MutableAuthController(
        const AuthState(
          status: AuthStatus.authenticated,
          user: User(
            userId: 'u_1',
            username: 'alice',
            displayName: 'Alice',
            personalScopeId: 'personal/u_1',
            preferences: UserPreferences(),
          ),
        ),
      );
      final tray = DesktopTrayService(platformOverride: TargetPlatform.windows);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(reminders),
          apiClientProvider.overrideWith((ref) {
            ref.watch(
              instanceRegistryProvider.select((s) => s.activeInstanceId),
            );
            return curApi;
          }),
          desktopTrayServiceProvider.overrideWithValue(tray),
          authControllerProvider.overrideWith(() => authState),
        ],
      );
      addTearDown(container.dispose);

      final instA = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-a.example.com', name: 'A');
      final coord = container.read(realtimeCoordinatorProvider);
      final store = container.read(instanceRegistryStoreProvider);
      await coord.onAppLifecycleChanged(AppLifecycleState.paused);

      // Start catch-up on A, switch to B, run B's catch-up unblocked.
      final catchA = coord.catchUpUnread();
      await Future<void>.delayed(Duration.zero);
      curApi = buildApi('https://srv-b.example.com', null, 'unot_b_live');
      final instB = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-b.example.com', name: 'B');
      await coord.catchUpUnread();
      final bSyncAt = container.read(lastCatchupSyncAtProvider);
      expect(
        reminders.instantNotifications.map((e) => e.dedupeKey),
        <String>['unot_b_live'],
      );

      // Complete A's stale request: must NOT emit or touch B's sync timestamp.
      gateA.complete();
      await catchA;
      expect(
        reminders.instantNotifications.map((e) => e.dedupeKey),
        <String>['unot_b_live'],
      );
      expect(store.loadSeenNotifIds(instA.id), isEmpty);
      expect(container.read(lastCatchupSyncAtProvider), bSyncAt);

      // Remove instance A while a request is in-flight.
      final gateRemove = Completer<void>();
      curApi = buildApi(
        'https://srv-c.example.com',
        gateRemove.future,
        'unot_c_rem',
      );
      final instC = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-c.example.com', name: 'C');
      final catchC = coord.catchUpUnread();
      await Future<void>.delayed(Duration.zero);
      await container
          .read(instanceRegistryProvider.notifier)
          .removeInstance(instC.id);
      gateRemove.complete();
      await catchC;
      expect(
        reminders.instantNotifications.map((e) => e.dedupeKey),
        isNot(contains('unot_c_rem')),
      );
      expect(store.loadSeenNotifIds(instC.id), isEmpty);

      // Logout while catch-up is in-flight.
      final gateLogout = Completer<void>();
      curApi = buildApi(
        'https://srv-b.example.com',
        gateLogout.future,
        'unot_b_logout',
      );
      await container
          .read(instanceRegistryProvider.notifier)
          .selectInstance(instB.id);
      final catchLogout = coord.catchUpUnread();
      await Future<void>.delayed(Duration.zero);
      authState.setStateValue(const AuthState.unauthenticated());
      await reminders.cancelAll();
      gateLogout.complete();
      await catchLogout;
      expect(
        reminders.instantNotifications.map((e) => e.dedupeKey),
        isNot(contains('unot_b_logout')),
      );
    },
  );

  test(
    'concurrent SSE and unread catch-up coalesce duplicate sends, retain distinct IDs, and retry failures',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final driver = _GatedNotificationDriver();
      final reminders = LocalReminderService(driver: driver, prefs: prefs);
      await reminders.initialize();
      final nowUtc = DateTime.now().toUtc();
      var items = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_same',
          'category': 'schedule',
          'kind': 'DUE_SOON',
          'title': 'Same',
          'body': 'Body',
          'detail': <String, dynamic>{'pending_notif_id': 'ntf_same'},
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path.endsWith('/api/v1/me/notifications')) {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'items': items,
              'unread_count': items.length,
              'total': items.length,
            }),
            200,
            headers: const <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          '{}',
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://srv-d.example.com',
          tokenProvider: () async => 'tok_d',
          dioOverride: dio,
        ),
      );
      final tray = DesktopTrayService(platformOverride: TargetPlatform.windows);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(reminders),
          apiClientProvider.overrideWithValue(api),
          desktopTrayServiceProvider.overrideWithValue(tray),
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
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final inst = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://srv-d.example.com', name: 'D');
      final coord = container.read(realtimeCoordinatorProvider);
      final store = container.read(instanceRegistryStoreProvider);
      await coord.onAppLifecycleChanged(AppLifecycleState.paused);

      // 1) Initial concurrent failure leaves seenNotifIds empty so retry succeeds.
      driver.gate = Completer<void>();
      driver.failuresRemaining = 1;
      final sameSse = OnCueDomainEvent(
        eventId: 900,
        eventUid: 'evt_900',
        eventType: 'notification.dispatched',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'unot_same',
          'pending_notif_id': 'ntf_same',
          'title': 'Same',
          'body': 'Body',
        },
      );
      final failSse = coord.handleDomainEvent(sameSse);
      final failCatch = coord.catchUpUnread();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      driver.gate!.complete();
      await Future.wait(<Future<Object?>>[failSse, failCatch]);
      expect(driver.calls, 1);
      expect(driver.shown, isEmpty);
      expect(store.loadSeenNotifIds(inst.id), isEmpty);

      // 2) Concurrent SSE + catch-up retry invokes driver exactly ONCE.
      driver.gate = Completer<void>();
      final okSse = coord.handleDomainEvent(sameSse);
      final okCatch = coord.catchUpUnread();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      driver.gate!.complete();
      await Future.wait(<Future<Object?>>[okSse, okCatch]);
      expect(driver.calls, 2);
      expect(driver.shown, hasLength(1));
      expect(
        store.loadSeenNotifIds(inst.id),
        containsAll(<String>['unot_same', 'ntf_same']),
      );

      // 3) Distinct concurrent notifications preserve both IDs without overwrite.
      driver.gate = null;
      items = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_d1',
          'category': 'schedule',
          'kind': 'DUE_SOON',
          'title': 'D1',
          'body': 'Body D1',
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      final d2Sse = OnCueDomainEvent(
        eventId: 901,
        eventUid: 'evt_901',
        eventType: 'notification.created',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'unot_d2',
          'title': 'D2',
          'body': 'Body D2',
        },
      );
      await Future.wait(<Future<Object?>>[
        coord.catchUpUnread(),
        coord.handleDomainEvent(d2Sse),
      ]);
      expect(
        store.loadSeenNotifIds(inst.id),
        containsAll(<String>['unot_same', 'ntf_same', 'unot_d1', 'unot_d2']),
      );
    },
  );

  test(
    'cross-engine SQLite WAL blocks stale background catch-up across switch, remove, and logout even with stale SharedPreferences',
    () async {
      final tmpDir = Directory.systemTemp.createTempSync('oncue_xe_session_');
      final dbPath = p.join(tmpDir.path, 'oncue_notification_sync.sqlite');
      addTearDown(() {
        try {
          tmpDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefsFg = await SharedPreferences.getInstance();
      final prefsBg = await SharedPreferences.getInstance();
      final fgSync = SqliteNotificationSyncStore.openFile(dbPath);
      final bgSync = SqliteNotificationSyncStore.openFile(dbPath);
      addTearDown(fgSync.close);
      addTearDown(bgSync.close);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final fgReminders = _RecordingReminderService();
      final bgReminders = _RecordingReminderService();
      final bgStore = InstanceRegistryStore(prefsBg, syncStore: bgSync);
      final nowUtc = DateTime.now().toUtc();

      OnCueApiClient buildDelayedApi(
        String baseUrl,
        Completer<void> gate,
        String notifId,
      ) {
        final dio = Dio();
        dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
          await gate.future;
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'items': <Map<String, dynamic>>[
                <String, dynamic>{
                  'notif_id': notifId,
                  'category': 'schedule',
                  'kind': 'DUE_SOON',
                  'title': 'BG $notifId',
                  'body': 'Body',
                  'read': false,
                  'created_at': nowUtc.toIso8601String(),
                },
              ],
              'unread_count': 1,
              'total': 1,
            }),
            200,
            headers: const <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        });
        return OnCueApiClient(
          OnCueHttpClient(
            baseUrl: baseUrl,
            tokenProvider: () async => 'tok_bg',
            dioOverride: dio,
          ),
        );
      }

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefsFg),
          notificationSyncStoreProvider.overrideWithValue(fgSync),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(fgReminders),
        ],
      );
      addTearDown(container.dispose);

      // 1) Switch A -> B in foreground engine while background catch-up for A is in-flight.
      final instA = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://xe-a.example.com', name: 'A');
      final gateSwitch = Completer<void>();
      final bgSwitchFuture = performUnreadCatchup(
        api: buildDelayedApi(instA.baseUrl, gateSwitch, 'unot_xe_switch'),
        store: bgStore,
        instanceId: instA.id,
        reminders: bgReminders,
      );
      await Future<void>.delayed(Duration.zero);
      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://xe-b.example.com', name: 'B');
      gateSwitch.complete();
      expect(await bgSwitchFuture, 0);
      expect(bgReminders.instantNotifications, isEmpty);
      expect(fgSync.loadSeenNotifIds(instA.id), isEmpty);

      // 2) Remove instance B in foreground engine while background catch-up for B is in-flight.
      final instB = container.read(instanceRegistryProvider).activeInstance!;
      final gateRemove = Completer<void>();
      final bgRemoveFuture = performUnreadCatchup(
        api: buildDelayedApi(instB.baseUrl, gateRemove, 'unot_xe_remove'),
        store: bgStore,
        instanceId: instB.id,
        reminders: bgReminders,
      );
      await Future<void>.delayed(Duration.zero);
      await container
          .read(instanceRegistryProvider.notifier)
          .removeInstance(instB.id);
      gateRemove.complete();
      expect(await bgRemoveFuture, 0);
      expect(bgReminders.instantNotifications, isEmpty);
      expect(fgSync.loadSeenNotifIds(instB.id), isEmpty);

      // 3) Logout on A in foreground engine while background catch-up for A is in-flight.
      await container
          .read(instanceRegistryProvider.notifier)
          .selectInstance(instA.id);
      final gateLogout = Completer<void>();
      final bgLogoutFuture = performUnreadCatchup(
        api: buildDelayedApi(instA.baseUrl, gateLogout, 'unot_xe_logout'),
        store: bgStore,
        instanceId: instA.id,
        reminders: bgReminders,
      );
      await Future<void>.delayed(Duration.zero);
      // Simulate AuthController.logout() bumping the cross-engine epoch immediately.
      fgSync.bumpSession(clearInstanceId: instA.id);
      gateLogout.complete();
      expect(await bgLogoutFuture, 0);
      expect(bgReminders.instantNotifications, isEmpty);
      expect(fgSync.loadSeenNotifIds(instA.id), isEmpty);
    },
  );

  test(
    'cross-engine SQLite WAL coalesces concurrent SSE and background sends across aliases, merges distinct IDs, and retries failures',
    () async {
      final tmpDir = Directory.systemTemp.createTempSync('oncue_xe_dedup_');
      final dbPath = p.join(tmpDir.path, 'oncue_notification_sync.sqlite');
      addTearDown(() {
        try {
          tmpDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefsFg = await SharedPreferences.getInstance();
      final prefsBg = await SharedPreferences.getInstance();
      final fgSync = SqliteNotificationSyncStore.openFile(dbPath);
      final bgSync = SqliteNotificationSyncStore.openFile(dbPath);
      addTearDown(fgSync.close);
      addTearDown(bgSync.close);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final sharedDriver = _GatedNotificationDriver();
      final fgReminders = LocalReminderService(
        driver: sharedDriver,
        prefs: prefsFg,
      );
      final bgReminders = LocalReminderService(
        driver: sharedDriver,
        prefs: prefsBg,
      );
      await fgReminders.initialize();
      await bgReminders.initialize();

      final bgStore = InstanceRegistryStore(prefsBg, syncStore: bgSync);
      final nowUtc = DateTime.now().toUtc();
      var bgItems = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_xe_same',
          'category': 'schedule',
          'kind': 'DUE_SOON',
          'title': 'Same XE',
          'body': 'Body',
          'detail': <String, dynamic>{'pending_notif_id': 'ntf_xe_same'},
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      final bgDio = Dio();
      bgDio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'items': bgItems,
            'unread_count': bgItems.length,
            'total': bgItems.length,
          }),
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });
      final bgApi = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://xe-dedup.example.com',
          tokenProvider: () async => 'tok_xe',
          dioOverride: bgDio,
        ),
      );
      final tray = DesktopTrayService(platformOverride: TargetPlatform.windows);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefsFg),
          notificationSyncStoreProvider.overrideWithValue(fgSync),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(fgReminders),
          desktopTrayServiceProvider.overrideWithValue(tray),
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
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final inst = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(
            baseUrl: 'https://xe-dedup.example.com',
            name: 'XE',
          );
      final coord = container.read(realtimeCoordinatorProvider);
      await coord.onAppLifecycleChanged(AppLifecycleState.paused);

      // 1) Initial concurrent failure across FG (alias ntf_xe_same only) and BG (unot_xe_same + ntf_xe_same).
      sharedDriver.gate = Completer<void>();
      sharedDriver.failuresRemaining = 1;
      final fgEventAlias = OnCueDomainEvent(
        eventId: 1001,
        eventUid: 'evt_1001',
        eventType: 'notification.dispatched',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'pending_notif_id': 'ntf_xe_same',
          'title': 'Same XE',
          'body': 'Body',
        },
      );
      final fFailFg = coord.handleDomainEvent(fgEventAlias);
      final fFailBg = performUnreadCatchup(
        api: bgApi,
        store: bgStore,
        instanceId: inst.id,
        reminders: bgReminders,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      sharedDriver.gate!.complete();
      await Future.wait(<Future<Object?>>[fFailFg, fFailBg]);
      expect(sharedDriver.calls, 1);
      expect(sharedDriver.shown, isEmpty);
      expect(fgSync.loadSeenNotifIds(inst.id), isEmpty);
      expect(bgSync.loadSeenNotifIds(inst.id), isEmpty);

      // 2) Concurrent retry succeeds once across BOTH engines and records BOTH aliases.
      sharedDriver.gate = Completer<void>();
      final fOkFg = coord.handleDomainEvent(fgEventAlias);
      final fOkBg = performUnreadCatchup(
        api: bgApi,
        store: bgStore,
        instanceId: inst.id,
        reminders: bgReminders,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      sharedDriver.gate!.complete();
      await Future.wait(<Future<Object?>>[fOkFg, fOkBg]);
      expect(sharedDriver.calls, 2);
      expect(sharedDriver.shown, hasLength(1));
      expect(
        fgSync.loadSeenNotifIds(inst.id),
        containsAll(<String>['unot_xe_same', 'ntf_xe_same']),
      );
      expect(
        bgSync.loadSeenNotifIds(inst.id),
        containsAll(<String>['unot_xe_same', 'ntf_xe_same']),
      );

      // 3) Distinct concurrent notifications from FG SSE and BG catch-up are atomically merged.
      sharedDriver.gate = null;
      bgItems = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_xe_bg_distinct',
          'category': 'schedule',
          'kind': 'DUE_SOON',
          'title': 'BG Distinct',
          'body': 'Body',
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      final fgDistinct = OnCueDomainEvent(
        eventId: 1002,
        eventUid: 'evt_1002',
        eventType: 'notification.created',
        occurredAt: nowUtc,
        payload: <String, dynamic>{
          'notif_id': 'unot_xe_fg_distinct',
          'title': 'FG Distinct',
          'body': 'Body',
        },
      );
      await Future.wait(<Future<Object?>>[
        coord.handleDomainEvent(fgDistinct),
        performUnreadCatchup(
          api: bgApi,
          store: bgStore,
          instanceId: inst.id,
          reminders: bgReminders,
        ),
      ]);
      final expectedAll = <String>[
        'unot_xe_same',
        'ntf_xe_same',
        'unot_xe_fg_distinct',
        'unot_xe_bg_distinct',
      ];
      expect(fgSync.loadSeenNotifIds(inst.id), containsAll(expectedAll));
      expect(bgSync.loadSeenNotifIds(inst.id), containsAll(expectedAll));
    },
  );
}

class _MutableAuthController extends AuthController {
  _MutableAuthController(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;

  void setStateValue(AuthState next) => state = next;
}

class _GatedNotificationDriver implements NotificationDriver {
  Completer<void>? gate;
  int failuresRemaining = 0;
  int calls = 0;
  final List<String> shown = <String>[];

  @override
  void updateLocale(Locale locale) {}

  @override
  Future<void> initialize({void Function(String? payload)? onSelect}) async {}

  @override
  Future<void> schedule(PlannedReminder item) async {}

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    calls++;
    if (gate != null) {
      await gate!.future;
    }
    if (failuresRemaining > 0) {
      failuresRemaining--;
      throw StateError('transient error');
    }
    shown.add(title);
  }

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> requestExactAlarmPermission() async {}
}

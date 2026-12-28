import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/app/realtime_coordinator.dart';
import 'package:oncue_client/core/config/server_instance.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/realtime/background_catchup.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/instance_registry_store.dart';
import 'package:oncue_client/core/storage/notification_sync_store.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ServerInstance makeInstance(String id, String host) => ServerInstance(
    id: id,
    name: host,
    baseUrl: 'https://$host',
    lastConnectedAt: DateTime.utc(2026, 12, 28, 8, 0),
  );

  User makeUser(String userId) => User(
    userId: userId,
    username: userId,
    displayName: userId,
    personalScopeId: 'personal/$userId',
    preferences: const UserPreferences(
      timezone: 'UTC',
      dueSoonMinutes: 60,
    ),
  );

  group('Issue #1: SQLite init failure fails closed and keeps legacy seen IDs', () {
    test('headless background catch-up aborts without API call when shared store unavailable', () async {
      final inst = makeInstance('inst_a', 'a.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
        'oncue_seen_notif_ids_${inst.id}': <String>['legacy_seen_1'],
      });
      final prefs = await SharedPreferences.getInstance();
      final tokenStore = _InMemoryTokenStore()..tokens[inst.id] = 'tok_a';
      var apiCalls = 0;
      final driver = _FakeDriver();

      await runBackgroundUnreadCatchup(
        openSyncStore: () async => null,
        prefsProvider: () async => prefs,
        tokenStore: tokenStore,
        invokeCompletionChannel: false,
        apiBuilder: (active, tokens) {
          final http = OnCueHttpClient(
            baseUrl: active.baseUrl,
            tokenProvider: () => tokens.readToken(active.id),
            dioOverride: Dio()
              ..httpClientAdapter = _CallbackAdapter((options) async {
                apiCalls++;
                return ResponseBody.fromString(
                  jsonEncode(<String, dynamic>{
                    'items': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'notif_id': 'unot_should_not_send',
                        'category': 'schedule',
                        'kind': 'DUE_SOON',
                        'title': 'Do not send',
                        'body': 'Body',
                        'read': false,
                        'created_at': DateTime.now().toUtc().toIso8601String(),
                      },
                    ],
                    'unread_count': 1,
                  }),
                  200,
                  headers: <String, List<String>>{
                    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
                  },
                );
              }),
          );
          return OnCueApiClient(http);
        },
        reminderBuilder: (p, sync) => LocalReminderService(
          driver: driver,
          prefs: p,
          syncStore: sync,
        ),
      );

      expect(apiCalls, 0);
      expect(driver.shownTitles, isEmpty);
      expect(
        prefs.getStringList('oncue_seen_notif_ids_${inst.id}'),
        <String>['legacy_seen_1'],
      );
    });

    test('legacy seen IDs stay in SharedPreferences during memory fallback and migrate once SQLite recovers', () async {
      final inst = makeInstance('inst_mig', 'mig.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
        'oncue_seen_notif_ids_${inst.id}': <String>['unot_legacy'],
      });
      final prefs = await SharedPreferences.getInstance();

      // Degraded memory store reads legacy IDs without deleting SharedPreferences backup.
      final memStore = InstanceRegistryStore(
        prefs,
        syncStore: MemoryNotificationSyncStore(),
      );
      expect(memStore.loadSeenNotifIds(inst.id), contains('unot_legacy'));
      expect(
        prefs.getStringList('oncue_seen_notif_ids_${inst.id}'),
        <String>['unot_legacy'],
      );

      await memStore.saveSeenNotifIds(inst.id, <String>['unot_legacy', 'unot_mem']);
      expect(
        prefs.getStringList('oncue_seen_notif_ids_${inst.id}'),
        <String>['unot_legacy'],
      );

      // Once shared SQLite store recovers, legacy IDs migrate durably and prefs key is removed.
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i1_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final dbPath = p.join(tempDir.path, 'sync.sqlite');
      final sqlite = SqliteNotificationSyncStore.openFile(dbPath);
      addTearDown(sqlite.close);

      final recoveredStore = InstanceRegistryStore(prefs, syncStore: sqlite);
      expect(recoveredStore.loadSeenNotifIds(inst.id), contains('unot_legacy'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(prefs.getStringList('oncue_seen_notif_ids_${inst.id}'), isNull);
    });
  });

  group('Issue #2: Logout and 401 block old and newly-started catch-ups immediately', () {
    test('during pending logout API call, new background catch-up sends nothing until re-login', () async {
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i2_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final dbPath = p.join(tempDir.path, 'sync.sqlite');
      final fgSync = SqliteNotificationSyncStore.openFile(dbPath);
      addTearDown(fgSync.close);

      final inst = makeInstance('inst_auth', 'auth.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
      });
      final prefs = await SharedPreferences.getInstance();
      final tokenStore = _InMemoryTokenStore()..tokens[inst.id] = 'tok_old';
      final logoutGate = Completer<void>();
      final nowUtc = DateTime.now().toUtc();
      var notifCalls = 0;

      final http = OnCueHttpClient(
        baseUrl: inst.baseUrl,
        tokenProvider: () => tokenStore.readToken(inst.id),
        dioOverride: Dio()
          ..httpClientAdapter = _CallbackAdapter((options) async {
            if (options.path == '/api/v1/auth/logout') {
              await logoutGate.future;
              return _jsonBody(<String, dynamic>{'ok': true});
            }
            if (options.path == '/api/v1/auth/login') {
              return _jsonBody(<String, dynamic>{
                'session_token': 'tok_new',
                'user': makeUser('u_alice').toJson(),
              });
            }
            if (options.path == '/api/v1/capabilities') {
              return _jsonBody(<String, dynamic>{});
            }
            if (options.path == '/api/v1/me/notifications') {
              notifCalls++;
              return _jsonBody(<String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'notif_id': 'unot_after_login',
                    'category': 'schedule',
                    'kind': 'INFO',
                    'title': 'Fresh Alert',
                    'body': 'Body',
                    'read': false,
                    'created_at': nowUtc.toIso8601String(),
                  },
                ],
                'unread_count': 1,
              });
            }
            return _jsonBody(<String, dynamic>{});
          }),
      );
      final api = OnCueApiClient(http);
      final fgDriver = _FakeDriver();
      final fgReminders = LocalReminderService(
        driver: fgDriver,
        prefs: prefs,
        syncStore: fgSync,
      );
      await fgReminders.initialize();

      final appDb = AppDatabase(NativeDatabase.memory());
      addTearDown(appDb.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationSyncStoreProvider.overrideWithValue(fgSync),
          tokenStoreProvider.overrideWithValue(tokenStore),
          appDatabaseProvider.overrideWithValue(appDb),
          reminderServiceProvider.overrideWithValue(fgReminders),
          apiClientProvider.overrideWithValue(api),
          androidKeepAliveServiceProvider.overrideWithValue(_NoopAndroidKeepAlive()),
          iosBackgroundServiceProvider.overrideWithValue(_NoopIosBackground()),
          authControllerProvider.overrideWith(
            () => _TestAuthController(
              AuthState(
                status: AuthStatus.authenticated,
                user: makeUser('u_alice'),
                capabilities: const Capabilities(),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(instanceRegistryProvider);

      // Start logout; server call is paused so token is still present in tokenStore.
      final logoutFuture = container.read(authControllerProvider.notifier).logout();
      expect(fgSync.isInstanceBlocked(inst.id), isTrue);

      // A brand-new headless background catch-up started mid-logout MUST fail closed.
      final bgDriver = _FakeDriver();
      await runBackgroundUnreadCatchup(
        openSyncStore: () async => SqliteNotificationSyncStore.openFile(dbPath),
        prefsProvider: () async => prefs,
        tokenStore: tokenStore,
        invokeCompletionChannel: false,
        apiBuilder: (_, _) => api,
        reminderBuilder: (p, sync) => LocalReminderService(
          driver: bgDriver,
          prefs: p,
          syncStore: sync,
        ),
      );
      expect(bgDriver.shownTitles, isEmpty);
      expect(notifCalls, 0);

      logoutGate.complete();
      await logoutFuture;
      expect(fgSync.isInstanceBlocked(inst.id), isTrue);
      expect(await tokenStore.readToken(inst.id), isNull);

      // Re-login unblocks the instance and resumes background catch-up normally.
      await container.read(authControllerProvider.notifier).login(
        usernameOrEmail: 'u_alice',
        password: 'pw',
      );
      expect(fgSync.isInstanceBlocked(inst.id), isFalse);

      await runBackgroundUnreadCatchup(
        openSyncStore: () async => SqliteNotificationSyncStore.openFile(dbPath),
        prefsProvider: () async => prefs,
        tokenStore: tokenStore,
        invokeCompletionChannel: false,
        apiBuilder: (_, _) => api,
        reminderBuilder: (p, sync) => LocalReminderService(
          driver: bgDriver,
          prefs: p,
          syncStore: sync,
        ),
      );
      expect(bgDriver.shownTitles, <String>['Fresh Alert']);
    });

    test('handleUnauthorized and refresh 401 block instance immediately before token deletion', () async {
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i2b_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final sync = SqliteNotificationSyncStore.openFile(p.join(tempDir.path, 'sync.sqlite'));
      addTearDown(sync.close);

      final inst = makeInstance('inst_401', 'u401.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
      });
      final prefs = await SharedPreferences.getInstance();
      final deleteGate = Completer<void>();
      final tokens = _GatedDeleteTokenStore(deleteGate)..tokens[inst.id] = 'tok_401';
      final appDb = AppDatabase(NativeDatabase.memory());
      addTearDown(appDb.close);

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: inst.baseUrl,
          tokenProvider: () => tokens.readToken(inst.id),
          dioOverride: Dio()
            ..httpClientAdapter = _CallbackAdapter((options) async {
              if (options.path == '/api/v1/auth/me') {
                return _jsonBody(
                  <String, dynamic>{
                    'code': 'UNAUTHORIZED',
                    'title': 'Unauthorized',
                    'detail': 'Expired',
                  },
                  status: 401,
                );
              }
              return _jsonBody(<String, dynamic>{});
            }),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationSyncStoreProvider.overrideWithValue(sync),
          tokenStoreProvider.overrideWithValue(tokens),
          appDatabaseProvider.overrideWithValue(appDb),
          apiClientProvider.overrideWithValue(api),
          androidKeepAliveServiceProvider.overrideWithValue(_NoopAndroidKeepAlive()),
          iosBackgroundServiceProvider.overrideWithValue(_NoopIosBackground()),
          authControllerProvider.overrideWith(
            () => _TestAuthController(
              AuthState(
                status: AuthStatus.authenticated,
                user: makeUser('u_bob'),
                capabilities: const Capabilities(),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(instanceRegistryProvider);

      final unauthFuture = container.read(authControllerProvider.notifier).handleUnauthorized();
      expect(sync.isInstanceBlocked(inst.id), isTrue);
      deleteGate.complete();
      await unauthFuture;

      // Reset block and verify refresh() 401 also blocks before token deletion completes.
      sync.setInstanceBlocked(inst.id, blocked: false);
      tokens.tokens[inst.id] = 'tok_401_again';
      final deleteStarted2 = Completer<void>();
      final deleteGate2 = Completer<void>();
      tokens.deleteStarted = deleteStarted2;
      tokens.deleteGate = deleteGate2;
      final refreshFuture = container.read(authControllerProvider.notifier).refresh();
      await deleteStarted2.future;
      expect(sync.isInstanceBlocked(inst.id), isTrue);
      deleteGate2.complete();
      await refreshFuture;
      expect(sync.isInstanceBlocked(inst.id), isTrue);
    });
  });

  group('Issue #3: Removing non-active instance preserves active session and seen persistence', () {
    test('removing server B while A has an in-flight notification does not bump epoch or duplicate A', () async {
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i3_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final sync = SqliteNotificationSyncStore.openFile(p.join(tempDir.path, 'sync.sqlite'));
      addTearDown(sync.close);

      final instA = makeInstance('inst_a', 'a.example.test');
      final instB = makeInstance('inst_b', 'b.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[instA, instB]),
        'oncue_active_instance_id_v1': instA.id,
      });
      final prefs = await SharedPreferences.getInstance();
      final tokens = _InMemoryTokenStore()
        ..tokens[instA.id] = 'tok_a'
        ..tokens[instB.id] = 'tok_b';
      sync.addSeenNotifIds(instB.id, <String>['unot_b_old']);
      final appDb = AppDatabase(NativeDatabase.memory());
      addTearDown(appDb.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationSyncStoreProvider.overrideWithValue(sync),
          tokenStoreProvider.overrideWithValue(tokens),
          appDatabaseProvider.overrideWithValue(appDb),
        ],
      );
      addTearDown(container.dispose);
      container.read(instanceRegistryProvider);

      final epochBefore = sync.readSessionSnapshot().sessionEpoch;
      final store = container.read(instanceRegistryStoreProvider);
      final claim = store.tryClaimDelivery(
        instanceId: instA.id,
        keys: <String>['unot_a_inflight'],
        expectedEpoch: epochBefore,
      );
      expect(claim.status, DeliveryClaimStatus.claimed);

      // Remove non-active server B while A's notification is in flight.
      await container.read(instanceRegistryProvider.notifier).removeInstance(instB.id);

      expect(sync.readSessionSnapshot().sessionEpoch, epochBefore);
      expect(sync.loadSeenNotifIds(instB.id), isEmpty);
      expect(await tokens.readToken(instB.id), isNull);

      // A's in-flight claim finishes and persists cleanly so it will NOT duplicate.
      store.completeClaim(
        instanceId: instA.id,
        claimToken: claim.claimToken!,
        keys: <String>['unot_a_inflight'],
        expectedEpoch: epochBefore,
        succeeded: true,
      );
      expect(sync.loadSeenNotifIds(instA.id), contains('unot_a_inflight'));
      final retryClaim = store.tryClaimDelivery(
        instanceId: instA.id,
        keys: <String>['unot_a_inflight'],
        expectedEpoch: epochBefore,
      );
      expect(retryClaim.status, DeliveryClaimStatus.alreadySeen);
    });
  });

  group('Issue #4: Unified foreground DND suppression across SSE and catch-up', () {
    test('suppressForegroundNotifications suppresses foreground catch-up while keeping tray-hidden/paused/background alerts active', () async {
      final inst = makeInstance('inst_fg', 'fg.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
        'oncue_suppress_fg_notif_v1': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final sync = MemoryNotificationSyncStore();
      final tray = _FakeTrayService()..hidden = false;
      final driver = _FakeDriver();
      final reminders = LocalReminderService(
        driver: driver,
        prefs: prefs,
        syncStore: sync,
      );
      await reminders.initialize();
      final nowUtc = DateTime.now().toUtc();
      var unreadItems = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_fg_1',
          'category': 'schedule',
          'kind': 'INFO',
          'title': 'Catchup Hidden',
          'body': 'Body',
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: inst.baseUrl,
          tokenProvider: () async => 'tok_fg',
          dioOverride: Dio()
            ..httpClientAdapter = _CallbackAdapter((options) async {
              return _jsonBody(<String, dynamic>{
                'items': unreadItems,
                'unread_count': unreadItems.length,
              });
            }),
        ),
      );
      final appDb = AppDatabase(NativeDatabase.memory());
      addTearDown(appDb.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationSyncStoreProvider.overrideWithValue(sync),
          appDatabaseProvider.overrideWithValue(appDb),
          reminderServiceProvider.overrideWithValue(reminders),
          apiClientProvider.overrideWithValue(api),
          desktopTrayServiceProvider.overrideWithValue(tray),
          authControllerProvider.overrideWith(
            () => _TestAuthController(
              AuthState(
                status: AuthStatus.authenticated,
                user: makeUser('u_fg'),
                capabilities: const Capabilities(),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(instanceRegistryProvider);
      final coord = container.read(realtimeCoordinatorProvider);

      // Foreground visible -> catch-up suppresses popup and marks seen.
      expect(await coord.catchUpUnread(), 0);
      expect(driver.shownTitles, isEmpty);
      expect(sync.loadSeenNotifIds(inst.id), contains('unot_fg_1'));

      // Minimized to tray -> catch-up alerts normally.
      tray.hidden = true;
      unreadItems = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_fg_2',
          'category': 'schedule',
          'kind': 'INFO',
          'title': 'Tray Alert',
          'body': 'Body',
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      expect(await coord.catchUpUnread(), 1);
      expect(driver.shownTitles, <String>['Tray Alert']);

      // Paused lifecycle -> catch-up alerts normally even with window not hidden.
      tray.hidden = false;
      await coord.onAppLifecycleChanged(AppLifecycleState.paused);
      unreadItems = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_fg_3',
          'category': 'schedule',
          'kind': 'INFO',
          'title': 'Paused Alert',
          'body': 'Body',
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      expect(await coord.catchUpUnread(), 1);
      expect(driver.shownTitles, <String>['Tray Alert', 'Paused Alert']);

      // Foreground visible with suppression disabled -> alerts normally.
      await coord.onAppLifecycleChanged(AppLifecycleState.resumed);
      await container
          .read(instanceRegistryStoreProvider)
          .saveSuppressForegroundNotifications(false);
      unreadItems = <Map<String, dynamic>>[
        <String, dynamic>{
          'notif_id': 'unot_fg_4',
          'category': 'schedule',
          'kind': 'INFO',
          'title': 'Unsuppressed Alert',
          'body': 'Body',
          'read': false,
          'created_at': nowUtc.toIso8601String(),
        },
      ];
      expect(await coord.catchUpUnread(), 1);
      expect(
        driver.shownTitles,
        <String>['Tray Alert', 'Paused Alert', 'Unsuppressed Alert'],
      );
    });
  });

  group('Issue #5: Startup reconciliation after crash during instance switch', () {
    test('reconcileActiveInstance aligns SQLite with SharedPreferences and invalidates old epoch', () async {
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i5_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final dbPath = p.join(tempDir.path, 'sync.sqlite');
      final instA = makeInstance('inst_a', 'a.example.test');
      final instB = makeInstance('inst_b', 'b.example.test');

      // Simulate crash: SQLite updated to instB at epoch 3, SharedPreferences still has instA.
      final preCrash = SqliteNotificationSyncStore.openFile(dbPath);
      preCrash.ensureInitialized(activeInstanceId: instA.id);
      preCrash.bumpSession(activeInstanceId: instB.id, updateActiveInstance: true);
      preCrash.bumpSession(activeInstanceId: instB.id, updateActiveInstance: true);
      final staleEpoch = preCrash.bumpSession(
        activeInstanceId: instB.id,
        updateActiveInstance: true,
      );
      preCrash.close();

      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[instA, instB]),
        'oncue_active_instance_id_v1': instA.id,
      });
      final prefs = await SharedPreferences.getInstance();
      final restarted = SqliteNotificationSyncStore.openFile(dbPath);
      addTearDown(restarted.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationSyncStoreProvider.overrideWithValue(restarted),
        ],
      );
      addTearDown(container.dispose);

      // Build triggers reconcileActiveInstance(instA).
      expect(container.read(instanceRegistryProvider).activeInstanceId, instA.id);
      final snap = restarted.readSessionSnapshot();
      expect(snap.activeInstanceId, instA.id);
      expect(snap.sessionEpoch, staleEpoch + 1);

      // New notifications for instA succeed while pre-crash stale epoch stays rejected.
      expect(
        restarted.isSessionValid(instanceId: instA.id, expectedEpoch: snap.sessionEpoch),
        isTrue,
      );
      expect(
        restarted.isSessionValid(instanceId: instB.id, expectedEpoch: staleEpoch),
        isFalse,
      );
      expect(
        restarted.isSessionValid(instanceId: instA.id, expectedEpoch: staleEpoch),
        isFalse,
      );
    });
  });

  group('Issue #6: Unified dedup between local due-soon alarms and server DUE_SOON', () {
    TaskCard makeTask(String id, DateTime dueUtc) => TaskCard(
      taskId: id,
      scopeId: 'personal/u_due',
      creatorId: 'u_due',
      assigneeId: 'u_due',
      state: TaskState.ready,
      title: 'Submit Report',
      dueAt: dueUtc,
      durationMinutes: 30,
      timeMode: TimeMode.exact,
      rigidity: Rigidity.negotiable,
      createdAt: dueUtc.subtract(const Duration(hours: 3)),
      updatedAt: dueUtc.subtract(const Duration(hours: 3)),
    );

    test('local alarm already fired suppresses duplicate server DUE_SOON popup across SQLite', () async {
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i6a_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final dbPath = p.join(tempDir.path, 'sync.sqlite');
      var now = DateTime.utc(2026, 12, 28, 10, 0);
      final sync = SqliteNotificationSyncStore.openFile(dbPath, clock: () => now);
      addTearDown(sync.close);

      final inst = makeInstance('inst_due', 'due.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
        'oncue_suppress_fg_notif_v1': false,
      });
      final prefs = await SharedPreferences.getInstance();
      sync.ensureInitialized(activeInstanceId: inst.id);
      final dueAt = DateTime.utc(2026, 12, 28, 12, 0);
      final driver = _FakeDriver();
      final reminders = LocalReminderService(
        driver: driver,
        clock: () => now,
        prefs: prefs,
        syncStore: sync,
      );
      await reminders.initialize();

      // At 10:00, schedule local reminder to fire at 11:00.
      await reminders.syncDueReminders(
        <TaskCard>[makeTask('tsk_1', dueAt)],
        dueSoonMinutes: 60,
        timezone: 'UTC',
        instanceId: inst.id,
      );
      expect(driver.scheduled, hasLength(1));

      // Advance past 11:00 so local alarm has already fired.
      now = DateTime.utc(2026, 12, 28, 11, 0, 5);
      final bgSync = SqliteNotificationSyncStore.openFile(dbPath, clock: () => now);
      addTearDown(bgSync.close);
      final bgStore = InstanceRegistryStore(prefs, syncStore: bgSync);
      final bgDriver = _FakeDriver();
      final bgReminders = LocalReminderService(
        driver: bgDriver,
        clock: () => now,
        prefs: prefs,
        syncStore: bgSync,
      );
      await bgReminders.initialize();

      final bgApi = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: inst.baseUrl,
          tokenProvider: () async => 'tok_due',
          dioOverride: Dio()
            ..httpClientAdapter = _CallbackAdapter((_) async {
              return _jsonBody(<String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'notif_id': 'unot_due_1',
                    'category': 'schedule',
                    'kind': 'DUE_SOON',
                    'title': 'Starting soon: Submit Report',
                    'body': 'Starts in 60 min.',
                    'read': false,
                    'action_type': 'task',
                    'action_target_id': 'tsk_1',
                    'detail': <String, dynamic>{
                      'pending_notif_id': 'ntf_due_1',
                      'task_id': 'tsk_1',
                      'due_at': dueAt.toIso8601String(),
                    },
                    'created_at': now.toIso8601String(),
                  },
                ],
                'unread_count': 1,
              });
            }),
        ),
      );

      final alerted = await performUnreadCatchup(
        api: bgApi,
        store: bgStore,
        instanceId: inst.id,
        reminders: bgReminders,
        requireSharedSyncStore: true,
      );
      expect(alerted, 0);
      expect(bgDriver.shownTitles, isEmpty);
      expect(
        bgSync.loadSeenNotifIds(inst.id),
        containsAll(<String>[
          'unot_due_1',
          'ntf_due_1',
          dueSoonReminderDedupeKey(taskId: 'tsk_1', dueAt: dueAt)!,
        ]),
      );
    });

    test('server DUE_SOON arriving first cancels pending local alarm, failure keeps it for retry, and rescheduling re-arms', () async {
      final tempDir = await Directory.systemTemp.createTemp('oncue_r12_i6b_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      var now = DateTime.utc(2026, 12, 28, 10, 0);
      final sync = SqliteNotificationSyncStore.openFile(
        p.join(tempDir.path, 'sync.sqlite'),
        clock: () => now,
      );
      addTearDown(sync.close);

      final inst = makeInstance('inst_due2', 'due2.example.test');
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_server_instances_v1': ServerInstance.encodeList(<ServerInstance>[inst]),
        'oncue_active_instance_id_v1': inst.id,
        'oncue_suppress_fg_notif_v1': false,
      });
      final prefs = await SharedPreferences.getInstance();
      sync.ensureInitialized(activeInstanceId: inst.id);
      final dueAt = DateTime.utc(2026, 12, 28, 12, 0);
      final driver = _FakeDriver();
      final reminders = LocalReminderService(
        driver: driver,
        clock: () => now,
        prefs: prefs,
        syncStore: sync,
      );
      await reminders.initialize();

      await reminders.syncDueReminders(
        <TaskCard>[makeTask('tsk_2', dueAt)],
        dueSoonMinutes: 60,
        timezone: 'UTC',
        instanceId: inst.id,
      );
      expect(driver.scheduled, hasLength(1));

      final appDb = AppDatabase(NativeDatabase.memory());
      addTearDown(appDb.close);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationSyncStoreProvider.overrideWithValue(sync),
          appDatabaseProvider.overrideWithValue(appDb),
          reminderServiceProvider.overrideWithValue(reminders),
          desktopTrayServiceProvider.overrideWithValue(_FakeTrayService()),
          realtimeCoordinatorProvider.overrideWith(
            (ref) => RealtimeCoordinator(ref, clock: () => now),
          ),
          authControllerProvider.overrideWith(
            () => _TestAuthController(
              AuthState(
                status: AuthStatus.authenticated,
                user: makeUser('u_due'),
                capabilities: const Capabilities(),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(instanceRegistryProvider);
      final coord = container.read(realtimeCoordinatorProvider);
      await coord.onAppLifecycleChanged(AppLifecycleState.paused);

      // 1) Server DUE_SOON arrives early at 10:59:58, but OS showInstant fails -> local alarm kept!
      now = DateTime.utc(2026, 12, 28, 10, 59, 58);
      driver.failNextInstant = true;
      final ev = OnCueDomainEvent(
        eventId: 501,
        eventUid: 'evt_501',
        eventType: 'notification.dispatched',
        occurredAt: now,
        payload: <String, dynamic>{
          'notif_id': 'unot_early_1',
          'pending_notif_id': 'ntf_early_1',
          'task_id': 'tsk_2',
          'trigger_kind': 'DUE_SOON',
          'title': 'Starting soon: Submit Report',
          'body': 'Starts in 60 min.',
          'due_at': dueAt.toIso8601String(),
        },
      );
      await coord.handleDomainEvent(ev);
      expect(driver.cancelledIds, isEmpty);
      expect(sync.getLocalDueReminder(instanceId: inst.id, taskId: 'tsk_2'), isNotNull);

      // 2) Retry succeeds -> pops once and cancels pending local alarm.
      await coord.handleDomainEvent(ev);
      expect(driver.shownTitles, <String>['Starting soon: Submit Report']);
      expect(driver.cancelledIds, contains(stableReminderId('tsk_2')));

      // 3) Re-syncing inside the window does NOT re-schedule a repeat for 12:00.
      driver.scheduled.clear();
      now = DateTime.utc(2026, 12, 28, 11, 5);
      await reminders.syncDueReminders(
        <TaskCard>[makeTask('tsk_2', dueAt)],
        dueSoonMinutes: 60,
        timezone: 'UTC',
        instanceId: inst.id,
      );
      expect(driver.scheduled, isEmpty);

      // 4) Rescheduling task to 14:00 creates a new key and arms a fresh local alarm.
      final newDueAt = DateTime.utc(2026, 12, 28, 14, 0);
      await reminders.syncDueReminders(
        <TaskCard>[makeTask('tsk_2', newDueAt)],
        dueSoonMinutes: 60,
        timezone: 'UTC',
        instanceId: inst.id,
      );
      expect(driver.scheduled, hasLength(1));
      expect(
        sync.getLocalDueReminder(instanceId: inst.id, taskId: 'tsk_2')?.dedupeKey,
        dueSoonReminderDedupeKey(taskId: 'tsk_2', dueAt: newDueAt),
      );
    });
  });
}

ResponseBody _jsonBody(Map<String, dynamic> body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}

class _InMemoryTokenStore implements TokenStore {
  final Map<String, String> tokens = <String, String>{};

  @override
  Future<void> deleteToken(String instanceId) async {
    tokens.remove(instanceId);
  }

  @override
  Future<String?> readToken(String instanceId) async => tokens[instanceId];

  @override
  Future<void> writeToken(String instanceId, String token) async {
    tokens[instanceId] = token;
  }
}

class _GatedDeleteTokenStore extends _InMemoryTokenStore {
  _GatedDeleteTokenStore(this.deleteGate);

  Completer<void> deleteGate;
  Completer<void>? deleteStarted;

  @override
  Future<void> deleteToken(String instanceId) async {
    if (deleteStarted != null && !deleteStarted!.isCompleted) {
      deleteStarted!.complete();
    }
    await deleteGate.future;
    tokens.remove(instanceId);
  }
}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _FakeTrayService extends DesktopTrayService {
  bool hidden = false;

  @override
  bool get isWindowHidden => hidden;
}

class _NoopAndroidKeepAlive extends AndroidKeepAliveService {
  @override
  bool get isSupported => false;
}

class _NoopIosBackground extends IosBackgroundService {
  @override
  Future<void> cancelRefresh() async {}
}

class _FakeDriver implements NotificationDriver {
  final List<PlannedReminder> scheduled = <PlannedReminder>[];
  final List<String> shownTitles = <String>[];
  final List<int> cancelledIds = <int>[];
  bool failNextInstant = false;

  @override
  void updateLocale(Locale locale) {}

  @override
  Future<void> initialize({void Function(String? payload)? onSelect}) async {}

  @override
  Future<void> schedule(PlannedReminder item) async {
    scheduled.add(item);
  }

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (failNextInstant) {
      failNextInstant = false;
      throw StateError('transient plugin error');
    }
    shownTitles.add(title);
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {}

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> requestExactAlarmPermission() async {}
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/server_instance.dart';
import '../network/oncue_api_client.dart';
import '../network/oncue_http_client.dart';
import '../notifications/local_reminder_service.dart';
import '../storage/instance_registry_store.dart';
import '../storage/notification_sync_store.dart';
import '../storage/secure_token_store.dart';

/// Pulls unread notifications from `GET /api/v1/me/notifications?unread_only=true`,
/// deduplicates against cross-engine persisted IDs, local scheduled due-soon
/// reminders, and in-flight claims for [instanceId], and fires instant OS
/// notifications for missed items.
Future<int> performUnreadCatchup({
  required OnCueApiClient api,
  required InstanceRegistryStore store,
  required String instanceId,
  required ReminderService reminders,
  bool Function()? isStillValid,
  Future<bool> Function()? isStillValidAsync,
  bool Function()? shouldSuppressNotification,
  bool requireSharedSyncStore = false,
}) async {
  if (requireSharedSyncStore && !store.syncStore.isSharedPersistent) {
    return 0;
  }
  store.ensureSyncInitialized(
    activeInstanceId: store.loadActiveInstanceId() ?? instanceId,
  );
  if (store.isInstanceBlocked(instanceId)) {
    return 0;
  }
  final startSyncEpoch = store.readSessionSnapshot().sessionEpoch;
  final startReminderEpoch = reminders.sessionEpoch;
  final startActiveId = store.loadActiveInstanceId();

  Future<bool> checkValid({bool reloadPrefs = false}) async {
    if (reminders.sessionEpoch != startReminderEpoch) return false;
    if (!store.isSessionValid(
      instanceId: instanceId,
      expectedEpoch: startSyncEpoch,
    )) {
      return false;
    }
    if (reloadPrefs) {
      await store.reload();
    }
    final curActiveId = store.loadActiveInstanceId();
    if (startActiveId != null && curActiveId != startActiveId) return false;
    if (curActiveId != null && curActiveId != instanceId) return false;
    final instances = store.loadInstances();
    if (instances.isNotEmpty && !instances.any((e) => e.id == instanceId)) {
      return false;
    }
    if (isStillValid != null && !isStillValid()) return false;
    if (isStillValidAsync != null && !(await isStillValidAsync())) {
      return false;
    }
    return true;
  }

  final res = await api.listNotifications(unreadOnly: true, limit: 25);
  if (!await checkValid(reloadPrefs: true)) return 0;

  final isInitialSeed = store.loadSeenNotifIds(instanceId).isEmpty;
  final now = DateTime.now().toUtc();
  var alerted = 0;

  for (final item in res.items) {
    if (!await checkValid()) return alerted;
    if (item.read) continue;
    final dueTarget = extractDueSoonTargetFromItem(item);
    final fallbackDueAt = (dueTarget != null && dueTarget.dueAt == null)
        ? (() {
            final local = store.syncStore.getLocalDueReminder(
              instanceId: instanceId,
              taskId: dueTarget.taskId,
            );
            return local != null
                ? DateTime.fromMillisecondsSinceEpoch(
                    local.dueAtMs,
                    isUtc: true,
                  )
                : null;
          })()
        : null;
    final effectiveDueAt = dueTarget?.dueAt ?? fallbackDueAt;
    final keys = notificationDedupeKeysForItem(
      item,
      fallbackDueAt: fallbackDueAt,
    );
    if (keys.isEmpty) continue;

    final createdUtc = item.createdAt?.toUtc();
    final isRecent =
        createdUtc != null && now.difference(createdUtc).inMinutes.abs() <= 15;
    if (isInitialSeed && !isRecent) {
      if (!store.markSeenIfValid(
        instanceId: instanceId,
        keys: keys,
        expectedEpoch: startSyncEpoch,
      )) {
        return alerted;
      }
      if (dueTarget != null) {
        await reminders.cancelForTaskIfDueAt(
          dueTarget.taskId,
          dueAt: effectiveDueAt,
          instanceId: instanceId,
        );
      }
      continue;
    }

    if (shouldSuppressNotification?.call() == true) {
      if (!store.markSeenIfValid(
        instanceId: instanceId,
        keys: keys,
        expectedEpoch: startSyncEpoch,
      )) {
        return alerted;
      }
      if (dueTarget != null) {
        await reminders.cancelForTaskIfDueAt(
          dueTarget.taskId,
          dueAt: effectiveDueAt,
          instanceId: instanceId,
        );
      }
      continue;
    }

    final claim = store.tryClaimDelivery(
      instanceId: instanceId,
      keys: keys,
      expectedEpoch: startSyncEpoch,
    );
    if (claim.status == DeliveryClaimStatus.invalidSession) {
      return alerted;
    }
    if (claim.status != DeliveryClaimStatus.claimed ||
        claim.claimToken == null) {
      continue;
    }

    final route = resolveNotificationRoute(
      actionType: item.actionType,
      actionTargetId: item.actionTargetId,
      payload: item.detail,
      kind: item.kind,
    );
    var shown = false;
    var stillOk = false;
    try {
      shown = await reminders.showInstantNotification(
        dedupeKey: keys.first,
        dedupeKeys: keys,
        title: item.title,
        body: item.body,
        routePayload: route,
      );
    } finally {
      stillOk = shown && await checkValid(reloadPrefs: true);
      store.completeClaim(
        instanceId: instanceId,
        claimToken: claim.claimToken!,
        keys: keys,
        expectedEpoch: startSyncEpoch,
        succeeded: stillOk,
      );
      if (stillOk) {
        alerted++;
      }
    }
    if (stillOk && dueTarget != null) {
      await reminders.cancelForTaskIfDueAt(
        dueTarget.taskId,
        dueAt: effectiveDueAt,
        instanceId: instanceId,
      );
    }
  }

  return alerted;
}

/// Background catch-up implementation invoked from the top-level VM
/// entrypoint in `main.dart`. Fails closed when the shared SQLite WAL store
/// cannot be opened or when the active instance is auth-blocked/switching.
Future<void> runBackgroundUnreadCatchup({
  Future<NotificationSyncStore?> Function()? openSyncStore,
  Future<SharedPreferences> Function()? prefsProvider,
  TokenStore? tokenStore,
  OnCueApiClient Function(ServerInstance active, TokenStore tokens)? apiBuilder,
  ReminderService Function(
    SharedPreferences prefs,
    NotificationSyncStore syncStore,
  )?
  reminderBuilder,
  bool invokeCompletionChannel = true,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.github.u4e0a.oncue/android_catchup_worker');
  NotificationSyncStore? syncStore;

  try {
    final prefs = await (prefsProvider ?? SharedPreferences.getInstance)();
    try {
      await prefs.reload();
    } catch (_) {}
    syncStore = await (openSyncStore ?? tryOpenSharedNotificationSyncStore)();
    if (syncStore == null || (!kIsWeb && !syncStore.isSharedPersistent)) {
      return;
    }
    final store = InstanceRegistryStore(prefs, syncStore: syncStore);
    final instances = store.loadInstances();
    final activeId = store.loadActiveInstanceId();
    if (activeId == null || instances.isEmpty) return;

    final active = instances.where((e) => e.id == activeId).firstOrNull;
    if (active == null) return;
    final snap = store.readSessionSnapshot();
    if (snap.initialized && snap.activeInstanceId != active.id) {
      return;
    }
    store.ensureSyncInitialized(activeInstanceId: active.id);
    if (store.isInstanceBlocked(active.id)) {
      return;
    }

    final resolvedTokens = tokenStore ?? SecureTokenStore();
    final token = await resolvedTokens.readToken(active.id);
    if (token == null || token.isEmpty) return;

    final api = apiBuilder != null
        ? apiBuilder(active, resolvedTokens)
        : OnCueApiClient(
            OnCueHttpClient(
              baseUrl: active.baseUrl,
              tokenProvider: () => resolvedTokens.readToken(active.id),
            ),
          );
    final reminders = reminderBuilder != null
        ? reminderBuilder(prefs, syncStore)
        : LocalReminderService(prefs: prefs, syncStore: syncStore);
    await reminders.initialize();

    await performUnreadCatchup(
      api: api,
      store: store,
      instanceId: active.id,
      reminders: reminders,
      requireSharedSyncStore: !kIsWeb,
      isStillValidAsync: () async =>
          (await resolvedTokens.readToken(active.id)) == token,
    );
  } catch (_) {
    // Background worker retries safely on transient failures.
  } finally {
    syncStore?.close();
    if (invokeCompletionChannel) {
      try {
        await channel.invokeMethod<void>('complete');
      } catch (_) {}
    }
  }
}

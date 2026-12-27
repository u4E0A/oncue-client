import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/oncue_api_client.dart';
import '../network/oncue_http_client.dart';
import '../notifications/local_reminder_service.dart';
import '../storage/instance_registry_store.dart';
import '../storage/notification_sync_store.dart';
import '../storage/secure_token_store.dart';

/// Pulls unread notifications from `GET /api/v1/me/notifications?unread_only=true`,
/// deduplicates against cross-engine persisted IDs and in-flight claims for
/// [instanceId], and fires instant OS notifications for missed items.
Future<int> performUnreadCatchup({
  required OnCueApiClient api,
  required InstanceRegistryStore store,
  required String instanceId,
  required ReminderService reminders,
  bool Function()? isStillValid,
  Future<bool> Function()? isStillValidAsync,
}) async {
  store.ensureSyncInitialized(
    activeInstanceId: store.loadActiveInstanceId() ?? instanceId,
  );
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
    final keys = notificationDedupeKeysForItem(item);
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
    try {
      shown = await reminders.showInstantNotification(
        dedupeKey: keys.first,
        dedupeKeys: keys,
        title: item.title,
        body: item.body,
        routePayload: route,
      );
    } finally {
      final stillOk = shown && await checkValid(reloadPrefs: true);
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
  }

  return alerted;
}

/// Background catch-up implementation invoked from the top-level VM
/// entrypoint in `main.dart`. Keeps Bearer tokens strictly inside
/// `SecureTokenStore` (Android Keystore / iOS Keychain) and shares session
/// epoch + delivery claims via SQLite WAL.
Future<void> runBackgroundUnreadCatchup() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.github.u4e0a.oncue/android_catchup_worker');
  NotificationSyncStore? syncStore;

  try {
    final prefs = await SharedPreferences.getInstance();
    try {
      await prefs.reload();
    } catch (_) {}
    syncStore = await openDefaultNotificationSyncStore();
    final store = InstanceRegistryStore(prefs, syncStore: syncStore);
    final instances = store.loadInstances();
    final activeId = store.loadActiveInstanceId();
    if (activeId == null || instances.isEmpty) return;

    final active = instances.where((e) => e.id == activeId).firstOrNull;
    if (active == null) return;
    store.ensureSyncInitialized(activeInstanceId: active.id);

    final tokenStore = SecureTokenStore();
    final token = await tokenStore.readToken(active.id);
    if (token == null || token.isEmpty) return;

    final http = OnCueHttpClient(
      baseUrl: active.baseUrl,
      tokenProvider: () => tokenStore.readToken(active.id),
    );
    final api = OnCueApiClient(http);
    final reminders = LocalReminderService(prefs: prefs);
    await reminders.initialize();

    await performUnreadCatchup(
      api: api,
      store: store,
      instanceId: active.id,
      reminders: reminders,
      isStillValidAsync: () async =>
          (await tokenStore.readToken(active.id)) == token,
    );
  } catch (_) {
    // Background worker retries safely on transient failures.
  } finally {
    syncStore?.close();
    try {
      await channel.invokeMethod<void>('complete');
    } catch (_) {}
  }
}

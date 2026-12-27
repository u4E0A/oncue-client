import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/oncue_api_client.dart';
import '../network/oncue_http_client.dart';
import '../notifications/local_reminder_service.dart';
import '../storage/instance_registry_store.dart';
import '../storage/secure_token_store.dart';

/// Pulls unread notifications from `GET /api/v1/me/notifications?unread_only=true`,
/// deduplicates against persisted IDs for [instanceId], and fires instant OS
/// notifications for missed items.
Future<int> performUnreadCatchup({
  required OnCueApiClient api,
  required InstanceRegistryStore store,
  required String instanceId,
  required ReminderService reminders,
  bool Function()? isStillValid,
}) async {
  final startEpoch = reminders.sessionEpoch;
  final startActiveId = store.loadActiveInstanceId();
  bool stillValid() {
    if (reminders.sessionEpoch != startEpoch) return false;
    final curActiveId = store.loadActiveInstanceId();
    if (startActiveId != null && curActiveId != startActiveId) return false;
    if (curActiveId != null && curActiveId != instanceId) return false;
    final instances = store.loadInstances();
    if (instances.isNotEmpty && !instances.any((e) => e.id == instanceId)) {
      return false;
    }
    if (isStillValid != null && !isStillValid()) return false;
    return true;
  }

  final res = await api.listNotifications(unreadOnly: true, limit: 25);
  if (!stillValid()) return 0;

  final isInitialSeed = store.loadSeenNotifIds(instanceId).isEmpty;
  final now = DateTime.now().toUtc();
  var alerted = 0;

  for (final item in res.items) {
    if (!stillValid()) return alerted;
    if (item.read) continue;
    final keys = notificationDedupeKeysForItem(item);
    if (keys.isEmpty) continue;

    final currentSeen = store.loadSeenNotifIds(instanceId);
    if (keys.any(currentSeen.contains)) {
      if (keys.any((k) => !currentSeen.contains(k)) && stillValid()) {
        await store.addSeenNotifIds(instanceId, keys);
      }
      continue;
    }

    final createdUtc = item.createdAt?.toUtc();
    final isRecent =
        createdUtc != null && now.difference(createdUtc).inMinutes.abs() <= 15;
    if (isInitialSeed && !isRecent) {
      if (stillValid()) {
        await store.addSeenNotifIds(instanceId, keys);
      }
      continue;
    }

    final route = resolveNotificationRoute(
      actionType: item.actionType,
      actionTargetId: item.actionTargetId,
      payload: item.detail,
      kind: item.kind,
    );
    final shown = await reminders.showInstantNotification(
      dedupeKey: keys.first,
      dedupeKeys: keys,
      title: item.title,
      body: item.body,
      routePayload: route,
    );
    if (!stillValid()) return alerted;
    if (shown) {
      await store.addSeenNotifIds(instanceId, keys);
      alerted++;
    }
  }

  return alerted;
}

/// Background catch-up implementation invoked from the top-level VM
/// entrypoint in `main.dart`. Keeps Bearer tokens strictly inside
/// `SecureTokenStore` (Android Keystore / iOS Keychain).
Future<void> runBackgroundUnreadCatchup() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.github.u4e0a.oncue/android_catchup_worker');

  try {
    final prefs = await SharedPreferences.getInstance();
    final store = InstanceRegistryStore(prefs);
    final instances = store.loadInstances();
    final activeId = store.loadActiveInstanceId();
    if (activeId == null || instances.isEmpty) return;

    final active = instances.where((e) => e.id == activeId).firstOrNull;
    if (active == null) return;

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
    );
  } catch (_) {
    // Background worker retries safely on transient failures.
  } finally {
    try {
      await channel.invokeMethod<void>('complete');
    } catch (_) {}
  }
}

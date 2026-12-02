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
}) async {
  final res = await api.listNotifications(unreadOnly: true, limit: 25);
  final seen = store.loadSeenNotifIds(instanceId);
  final isInitialSeed = seen.isEmpty;
  final now = DateTime.now().toUtc();
  var alerted = 0;

  for (final item in res.items) {
    if (item.read) continue;
    final alreadySeen = seen.contains(item.notifId);
    seen.add(item.notifId);
    if (alreadySeen) continue;

    final createdUtc = item.createdAt?.toUtc();
    final isRecent =
        createdUtc != null && now.difference(createdUtc).inMinutes.abs() <= 15;
    if (isInitialSeed && !isRecent) {
      continue;
    }

    final route = resolveNotificationRoute(
      actionType: item.actionType,
      actionTargetId: item.actionTargetId,
      payload: item.detail,
      kind: item.kind,
    );
    await reminders.showInstantNotification(
      dedupeKey: item.notifId,
      title: item.title,
      body: item.body,
      routePayload: route,
    );
    alerted++;
  }

  await store.saveSeenNotifIds(instanceId, seen);
  return alerted;
}

/// Headless background isolate entrypoint invoked by Android `OnCueCatchupWorker`
/// (`WorkManager`) and iOS `BGAppRefreshTask`. Keeps Bearer tokens strictly inside
/// `SecureTokenStore` (Android Keystore / iOS Keychain).
@pragma('vm:entry-point')
Future<void> onCueBackgroundCatchupMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.oncue.client/android_catchup_worker');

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

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/network/oncue_api_client.dart';
import '../core/network/sse_client.dart';
import '../core/notifications/local_reminder_service.dart';
import '../core/providers/core_providers.dart';
import '../core/realtime/background_catchup.dart';
import '../core/storage/notification_sync_store.dart';
import '../features/auth/auth_controller.dart';
import '../features/billing/billing_providers.dart';
import '../features/workspace/workspace_providers.dart';

/// Coordinates SSE lifecycle, `AppLifecycleState` catch-up, connectivity
/// recovery, SSE `billing.updated` / `notification.*` / `task.*` synchronization,
/// ghost-reminder cleanup, and desktop tray unread badge sync.
class RealtimeCoordinator {
  RealtimeCoordinator(this._ref, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Ref _ref;
  final DateTime Function() _clock;
  bool _wasOffline = false;
  int _sessionEpoch = 0;
  final Set<String> _inFlightCatchupKeys = <String>{};
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;

  AppLifecycleState get lifecycleState => _lifecycleState;

  void invalidateSession() {
    _sessionEpoch++;
  }

  bool _isSessionValid({
    required String instanceId,
    required String? userId,
    required OnCueApiClient? api,
    required int sessionEpoch,
    required int reminderEpoch,
  }) {
    if (_sessionEpoch != sessionEpoch) return false;
    if (_ref.read(reminderServiceProvider).sessionEpoch != reminderEpoch) {
      return false;
    }
    final auth = _ref.read(authControllerProvider);
    if (!auth.isAuthenticated || auth.user?.userId != userId) return false;
    final active = _ref.read(instanceRegistryProvider).activeInstance;
    if (active?.id != instanceId) return false;
    if (api != null && !identical(_ref.read(apiClientProvider), api)) {
      return false;
    }
    return true;
  }

  Future<void> syncKeepAlivePreferences() async {
    final store = _ref.read(instanceRegistryStoreProvider);
    final android = _ref.read(androidKeepAliveServiceProvider);
    final auth = _ref.read(authControllerProvider);

    if (android.isSupported) {
      if (auth.isAuthenticated && store.loadAndroidForegroundSyncEnabled()) {
        final l10n = _ref.read(appL10nProvider);
        await android.startForegroundSync(
          title: 'OnCue',
          text: l10n.androidSyncForegroundText,
        );
      } else {
        await android.stopForegroundSync();
      }
      if (auth.isAuthenticated && store.loadAndroidPeriodicCatchupEnabled()) {
        await android.schedulePeriodicCatchup(intervalMinutes: 15);
      } else {
        await android.cancelPeriodicCatchup();
      }
    }
  }

  bool _shouldSuppressForegroundNotification() {
    final store = _ref.read(instanceRegistryStoreProvider);
    final suppressForeground = store.loadSuppressForegroundNotifications();
    final windowHidden = _ref.read(desktopTrayServiceProvider).isWindowHidden;
    return suppressForeground &&
        _lifecycleState == AppLifecycleState.resumed &&
        !windowHidden;
  }

  Future<int> catchUpUnread() async {
    final auth = _ref.read(authControllerProvider);
    final active = _ref.read(instanceRegistryProvider).activeInstance;
    final api = _ref.read(apiClientProvider);
    if (!auth.isAuthenticated || active == null || api == null) {
      return 0;
    }
    final originInstanceId = active.id;
    final originUserId = auth.user?.userId;
    final originSessionEpoch = _sessionEpoch;
    final reminders = _ref.read(reminderServiceProvider);
    final originReminderEpoch = reminders.sessionEpoch;
    final flightKey = '$originInstanceId|$originUserId|$originSessionEpoch';
    if (!_inFlightCatchupKeys.add(flightKey)) return 0;

    bool stillValid() => _isSessionValid(
      instanceId: originInstanceId,
      userId: originUserId,
      api: api,
      sessionEpoch: originSessionEpoch,
      reminderEpoch: originReminderEpoch,
    );

    try {
      final count = await performUnreadCatchup(
        api: api,
        store: _ref.read(instanceRegistryStoreProvider),
        instanceId: originInstanceId,
        reminders: reminders,
        isStillValid: stillValid,
        shouldSuppressNotification: _shouldSuppressForegroundNotification,
      );
      if (stillValid()) {
        _ref.read(lastCatchupSyncAtProvider.notifier).record(_clock());
        _ref.invalidate(notificationsProvider);
      }
      return count;
    } catch (_) {
      return 0;
    } finally {
      _inFlightCatchupKeys.remove(flightKey);
    }
  }

  Future<void>? _recovering;
  Future<void> _recoverOfflineSession() async {
    if (!_ref.read(authControllerProvider).isOfflineSession) return;
    final pending = _recovering;
    if (pending != null) return pending;
    final request = _ref.read(authControllerProvider.notifier).refresh();
    _recovering = request;
    try {
      await request;
      if (_ref.read(authControllerProvider).isAuthenticated) {
        invalidateWorkspaceFromRef(_ref);
        _ref.invalidate(taskDetailProvider);
      }
    } finally {
      _recovering = null;
    }
  }

  Future<void> handleSseReconnected() async {
    await _recoverOfflineSession();
    final auth = _ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    await catchUpUnread();
    invalidateWorkspaceFromRef(_ref);
  }

  Future<void> onAppLifecycleChanged(AppLifecycleState state) async {
    _lifecycleState = state;
    if (state == AppLifecycleState.resumed) await _recoverOfflineSession();
    final auth = _ref.read(authControllerProvider);
    if (state == AppLifecycleState.resumed) {
      if (auth.isAuthenticated) {
        _ref.read(sseClientProvider)?.reconnectNow();
        await catchUpUnread();
        await _ref.read(activeCheckoutProvider.notifier).checkOrderNow();
      }
    } else if (state == AppLifecycleState.paused) {
      if (auth.isAuthenticated) {
        await _ref
            .read(iosBackgroundServiceProvider)
            .scheduleRefresh(intervalMinutes: 15);
      }
    }
  }

  Future<void> handleConnectivityChanged(
    List<ConnectivityResult> results,
  ) async {
    final isOffline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (isOffline) {
      _wasOffline = true;
      return;
    }
    if (_wasOffline || _ref.read(authControllerProvider).isOfflineSession) {
      await _recoverOfflineSession();
      _wasOffline = false;
      final auth = _ref.read(authControllerProvider);
      if (auth.isAuthenticated) {
        _ref.read(sseClientProvider)?.reconnectNow();
        await catchUpUnread();
        invalidateWorkspaceFromRef(_ref);
      }
    }
  }

  Future<void> handleDomainEvent(OnCueDomainEvent ev) async {
    final t = ev.eventType;
    if (t == 'stream.resync_required') {
      await _ref
          .read(authControllerProvider.notifier)
          .refreshCapabilitiesOnly();
      invalidateWorkspaceFromRef(_ref);
      _ref.invalidate(taskDetailProvider);
      if (_ref.read(isBillingEnabledProvider)) {
        _ref.invalidate(billingSummaryProvider);
      }
      if (_ref.read(isSubscriptionManagementEnabledProvider)) {
        _ref.invalidate(billingPlansProvider);
      }
      await catchUpUnread();
      return;
    }
    if (t == 'instance.settings_updated') {
      await _ref
          .read(authControllerProvider.notifier)
          .refreshCapabilitiesOnly();
      if (_ref.read(isBillingEnabledProvider)) {
        _ref.invalidate(billingSummaryProvider);
      }
      if (_ref.read(isSubscriptionManagementEnabledProvider)) {
        _ref.invalidate(billingPlansProvider);
      }
    } else if (t == 'billing.updated') {
      if (!_ref.read(isBillingEnabledProvider)) return;
      final orderId = ev.payload['order_id']?.toString();
      await _ref
          .read(activeCheckoutProvider.notifier)
          .markUpdatedFromSse(orderId: orderId);
      _ref
          .read(billingUpdateBannerProvider.notifier)
          .show(_ref.read(appL10nProvider).billingUpdatedToast);
    } else if (t == 'run.interrupted' ||
        t == 'run.completed' ||
        t == 'run.cancelled' ||
        t == 'run.failed') {
      _ref.invalidate(pendingRunsProvider);
      _ref.invalidate(myInboxProvider);
      if (t == 'run.completed') {
        _ref.invalidate(myScheduleProvider);
        _ref.invalidate(teamScheduleProvider);
        _ref.invalidate(myFactsProvider);
      }
    } else if (t == 'scope.updated') {
      _ref.invalidate(scopesProvider);
      _ref.invalidate(membersByScopeProvider);
      _ref.read(orgSyncTickProvider.notifier).bump();
      _ref.read(scopeInvitesSyncTickProvider.notifier).bump();
    } else if (t == 'member.added' || t == 'member.shadow_promoted') {
      invalidateWorkspaceFromRef(_ref);
    } else if (t == 'invite.created' || t == 'invite.updated') {
      _ref.invalidate(myInvitesProvider);
      _ref.invalidate(scopesProvider);
      _ref.invalidate(membersByScopeProvider);
      _ref.invalidate(organizationsProvider);
      _ref.read(orgSyncTickProvider.notifier).bump();
      _ref.read(scopeInvitesSyncTickProvider.notifier).bump();
    } else if (t == 'organization.updated' ||
        t == 'organization.member_removed') {
      _ref.invalidate(organizationsProvider);
      _ref.invalidate(scopesProvider);
      _ref.invalidate(membersByScopeProvider);
      _ref.invalidate(myInvitesProvider);
      _ref.invalidate(developerTokensProvider);
      _ref.invalidate(scopeBotGrantsProvider);
      _ref.invalidate(billingSummaryProvider);
      _ref.read(orgSyncTickProvider.notifier).bump();
      _ref.read(scopeInvitesSyncTickProvider.notifier).bump();
    } else if (t == 'bot.grant_updated') {
      _ref.invalidate(scopesProvider);
      _ref.invalidate(developerTokensProvider);
      _ref.invalidate(scopeBotGrantsProvider);
      _ref.read(orgSyncTickProvider.notifier).bump();
    } else if (t == 'scope.member_removed') {
      invalidateWorkspaceFromRef(_ref);
      final removedScopeId = ev.payload['scope_id']?.toString();
      final removedUserId = ev.payload['user_id']?.toString();
      final currentUserId = _ref.read(authControllerProvider).user?.userId;
      if (removedScopeId != null &&
          removedScopeId == _ref.read(selectedScopeFilterProvider) &&
          (removedUserId == null || removedUserId == currentUserId)) {
        _ref.read(selectedScopeFilterProvider.notifier).reset();
      }
    } else if (t == 'notification.created' || t == 'notification.dispatched') {
      _ref.invalidate(notificationsProvider);
      await _dispatchRealtimeOsNotification(ev);
    } else if (t.startsWith('notification.')) {
      _ref.invalidate(notificationsProvider);
    } else if (t.startsWith('fact.')) {
      _ref.invalidate(myFactsProvider);
    }

    if (t == 'task.completed' || t == 'task.cancelled') {
      final taskId = ev.payload['task_id']?.toString() ?? '';
      if (taskId.isNotEmpty) {
        await _ref.read(reminderServiceProvider).cancelForTask(taskId);
      }
    }

    if (t.startsWith('task.') || t.startsWith('rebalance.')) {
      _ref.invalidate(myScheduleProvider);
      _ref.invalidate(teamScheduleProvider);
      _ref.invalidate(myInboxProvider);
      final taskId = ev.payload['task_id']?.toString();
      if (taskId != null && taskId.isNotEmpty) {
        _ref.invalidate(taskDetailProvider(taskId));
      }
    }
  }

  Future<void> _dispatchRealtimeOsNotification(OnCueDomainEvent ev) async {
    final auth = _ref.read(authControllerProvider);
    final active = _ref.read(instanceRegistryProvider).activeInstance;
    if (!auth.isAuthenticated || active == null) return;
    final originInstanceId = active.id;
    final originUserId = auth.user?.userId;
    final originSessionEpoch = _sessionEpoch;
    final store = _ref.read(instanceRegistryStoreProvider);
    final reminders = _ref.read(reminderServiceProvider);
    final originReminderEpoch = reminders.sessionEpoch;
    store.ensureSyncInitialized(activeInstanceId: originInstanceId);
    final startSyncEpoch = store.readSessionSnapshot().sessionEpoch;

    bool stillValid() =>
        store.isSessionValid(
          instanceId: originInstanceId,
          expectedEpoch: startSyncEpoch,
        ) &&
        _isSessionValid(
          instanceId: originInstanceId,
          userId: originUserId,
          api: null,
          sessionEpoch: originSessionEpoch,
          reminderEpoch: originReminderEpoch,
        );

    final diff = _clock().toUtc().difference(ev.occurredAt.toUtc()).abs();
    if (diff > const Duration(minutes: 5)) return;

    final dueTarget = extractDueSoonTargetFromPayload(ev.payload);
    final fallbackDueAt = (dueTarget != null && dueTarget.dueAt == null)
        ? (() {
            final local = store.syncStore.getLocalDueReminder(
              instanceId: originInstanceId,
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
    final keys = notificationDedupeKeysFromPayload(
      ev.payload,
      eventId: ev.eventId,
      fallbackDueAt: fallbackDueAt,
    );
    if (keys.isEmpty) return;
    final primaryKey = keys.first;

    if (_shouldSuppressForegroundNotification()) {
      final marked = store.markSeenIfValid(
        instanceId: originInstanceId,
        keys: keys,
        expectedEpoch: startSyncEpoch,
      );
      if (marked && dueTarget != null) {
        await reminders.cancelForTaskIfDueAt(
          dueTarget.taskId,
          dueAt: effectiveDueAt,
          instanceId: originInstanceId,
        );
      }
      return;
    }

    final claim = store.tryClaimDelivery(
      instanceId: originInstanceId,
      keys: keys,
      expectedEpoch: startSyncEpoch,
    );
    if (claim.status != DeliveryClaimStatus.claimed ||
        claim.claimToken == null) {
      return;
    }

    final title = ev.payload['title']?.toString().trim().isNotEmpty == true
        ? ev.payload['title'].toString().trim()
        : _ref.read(appL10nProvider).notifDefaultTitle;
    final body = ev.payload['body']?.toString() ?? '';
    final route = resolveNotificationRoute(
      actionType: ev.payload['action_type']?.toString(),
      actionTargetId: ev.payload['action_target_id']?.toString(),
      payload: ev.payload,
      kind: ev.payload['kind']?.toString(),
    );

    var shown = false;
    var stillOk = false;
    try {
      shown = await reminders.showInstantNotification(
        dedupeKey: primaryKey,
        dedupeKeys: keys,
        title: title,
        body: body,
        routePayload: route,
      );
    } finally {
      stillOk = shown && stillValid();
      store.completeClaim(
        instanceId: originInstanceId,
        claimToken: claim.claimToken!,
        keys: keys,
        expectedEpoch: startSyncEpoch,
        succeeded: stillOk,
      );
    }
    if (stillOk && dueTarget != null) {
      await reminders.cancelForTaskIfDueAt(
        dueTarget.taskId,
        dueAt: effectiveDueAt,
        instanceId: originInstanceId,
      );
    }
  }
}

final realtimeCoordinatorProvider = Provider<RealtimeCoordinator>((ref) {
  final coordinator = RealtimeCoordinator(ref);

  ref.listen<String?>(
    instanceRegistryProvider.select((s) => s.activeInstanceId),
    (prev, next) {
      if (prev != next) {
        coordinator.invalidateSession();
      }
    },
  );

  ref.listen<(bool, String?)>(
    authControllerProvider.select((s) => (s.isAuthenticated, s.user?.userId)),
    (prev, next) {
      if (prev != next) {
        coordinator.invalidateSession();
        if ((prev?.$1 ?? false) && !next.$1) {
          final active = ref.read(instanceRegistryProvider).activeInstance;
          final store = ref.read(instanceRegistryStoreProvider);
          final snap = store.readSessionSnapshot();
          if (active != null &&
              snap.initialized &&
              snap.activeInstanceId == active.id &&
              !store.isInstanceBlocked(active.id)) {
            store.bumpSession(blockInstanceId: active.id);
          }
        }
      }
    },
  );

  ref.listen<AsyncValue<List<ConnectivityResult>>>(connectivityStreamProvider, (
    _,
    next,
  ) {
    next.whenData((results) {
      unawaited(coordinator.handleConnectivityChanged(results));
    });
  });

  ref.listen<AsyncValue<CachedData<NotificationsResponse>>>(
    notificationsProvider,
    (_, next) {
      final unread = next.valueOrNull?.data.unreadCount;
      if (unread != null) {
        ref.read(desktopTrayServiceProvider).updateUnreadCount(unread);
      }
    },
  );

  ref.listen<AsyncValue<SseConnectionState>>(sseConnectionStateProvider, (
    _,
    next,
  ) {
    final conn = next.valueOrNull;
    if (conn == null) return;
    ref.read(desktopTrayServiceProvider).updateConnectionState(conn);
  });

  return coordinator;
});

bool _refConnected(Ref ref) =>
    ref
        .read(connectivityStreamProvider)
        .valueOrNull
        ?.any((r) => r != ConnectivityResult.none) ??
    false;

/// Keeps the SSE stream lifecycle aligned with auth state, handles reconnect
/// catch-up, and invalidates affected workspace caches on incoming events.
final realtimeSyncProvider = Provider<void>((ref) {
  final auth = ref.watch(
    authControllerProvider.select((s) => s.isAuthenticated),
  );
  final sse = ref.watch(sseClientProvider);
  final coordinator = ref.watch(realtimeCoordinatorProvider);
  ref.listen<bool>(authControllerProvider.select((s) => s.isOfflineSession), (
    _,
    offline,
  ) {
    if (offline && _refConnected(ref)) {
      unawaited(coordinator._recoverOfflineSession());
    }
  });
  if (sse == null) return;

  if (!auth) {
    sse.stop();
    unawaited(coordinator.syncKeepAlivePreferences());
    return;
  }

  sse.start();
  unawaited(coordinator.syncKeepAlivePreferences());
  unawaited(coordinator.catchUpUnread());

  final eventSub = sse.events.listen((ev) {
    unawaited(coordinator.handleDomainEvent(ev));
  });
  final reconnectSub = sse.reconnected.listen((_) {
    unawaited(coordinator.handleSseReconnected());
  });

  ref.onDispose(() {
    unawaited(eventSub.cancel());
    unawaited(reconnectSub.cancel());
    sse.stop();
  });
});

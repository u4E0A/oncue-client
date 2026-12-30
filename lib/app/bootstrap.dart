import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/notifications/local_reminder_service.dart';
import '../core/providers/core_providers.dart';
import '../core/routing/deep_link_handler.dart';
import '../core/storage/notification_sync_store.dart';
import '../features/auth/auth_controller.dart';
import '../features/billing/billing_providers.dart';
import '../features/workspace/workspace_providers.dart';
import 'app_router.dart';
import 'realtime_coordinator.dart';

const Set<String> _kRootShellRoutes = <String>{
  '/schedule',
  '/inbox',
  '/facts',
  '/notifications',
  '/settings',
};

/// Wires application-level provider overrides without leaking `features/` into
/// `core/`.
List<Override> buildAppProviderOverrides({
  required SharedPreferences prefs,
  required ReminderService reminderService,
  NotificationSyncStore? notificationSyncStore,
}) {
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    reminderServiceProvider.overrideWithValue(reminderService),
    if (notificationSyncStore != null)
      notificationSyncStoreProvider.overrideWithValue(notificationSyncStore),
    unauthorizedHandlerProvider.overrideWith(
      (ref) => () {
        Future.microtask(
          () => ref.read(authControllerProvider.notifier).handleUnauthorized(),
        );
      },
    ),
    manualCatchupRunnerProvider.overrideWith(
      (ref) =>
          () => ref.read(realtimeCoordinatorProvider).catchUpUnread(),
    ),
  ];
}

void openWindowAndNavigate(ProviderContainer container, String? routePath) {
  container.read(desktopTrayServiceProvider).showMainWindow();
  final target = routePath?.trim() ?? '';
  if (target.isEmpty) return;
  final authState = container.read(authControllerProvider);
  if (!authState.isAuthenticated) return;
  final router = container.read(appRouterProvider);
  if (_kRootShellRoutes.contains(target)) {
    router.go(target);
  } else {
    router.push(target);
  }
}

/// Defers incoming deep links until initial session verification finishes,
/// then dispatches them to GoRouter and foregrounds the desktop window.
class AppDeepLinkDispatcher {
  AppDeepLinkDispatcher(this._container);

  final ProviderContainer _container;
  ParsedDeepLink? _deferredLink;

  void start() {
    _container.listen<String?>(
      instanceRegistryProvider.select((s) => s.activeInstanceId),
      (prev, next) {
        if (prev != next) {
          _deferredLink = null;
        }
      },
    );
    _container.listen<AuthState>(authControllerProvider, (_, next) {
      final pending = _deferredLink;
      if (pending != null && next.status != AuthStatus.checking) {
        if (next.isAuthenticated ||
            pending is ResetPasswordDeepLink ||
            pending is InviteDeepLink) {
          _deferredLink = null;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => dispatch(pending),
          );
        }
      }
    });

    unawaited(
      _container.read(deepLinkHandlerProvider).start((link) {
        final authState = _container.read(authControllerProvider);
        if (authState.status == AuthStatus.checking) {
          _deferredLink = link;
          return;
        }
        if (authState.isAuthenticated ||
            link is ResetPasswordDeepLink ||
            link is InviteDeepLink) {
          dispatch(link);
        } else {
          // Preserve unauthenticated links until sign-in completes.
          _deferredLink = link;
        }
      }),
    );
  }

  void dispatch(ParsedDeepLink link) {
    _container.read(desktopTrayServiceProvider).showMainWindow();
    final router = _container.read(appRouterProvider);
    switch (link) {
      case BillingResultDeepLink(:final orderId):
        unawaited(
          _container
              .read(activeCheckoutProvider.notifier)
              .checkOrderNow(manual: true, orderIdOverride: orderId),
        );
        if (_container.read(isBillingEnabledProvider)) {
          final qs = (orderId != null && orderId.isNotEmpty)
              ? '?order_id=${Uri.encodeQueryComponent(orderId)}'
              : '';
          router.push('/billing$qs');
        }
      case RouteDeepLink(:final routePath):
        if (_kRootShellRoutes.contains(routePath) ||
            routePath == '/organizations') {
          router.go(routePath);
        } else {
          router.push(routePath);
        }
      case ResetPasswordDeepLink(:final token):
        final active = _container.read(instanceRegistryProvider).activeInstance;
        if (active == null) return;
        final qs = token.isNotEmpty
            ? '?reset_token=${Uri.encodeQueryComponent(token)}'
            : '';
        router.go('/auth$qs');
      case InviteDeepLink(:final code):
        unawaited(
          _container.read(pendingInviteCodeProvider.notifier).setCode(code),
        );
        if (!_container.read(authControllerProvider).isAuthenticated) {
          router.go('/auth');
        }
      case ScheduleDeepLink(:final view, :final scopeId, :final weekOffset):
        if (view != null) {
          final mode = switch (view.toLowerCase()) {
            'week' => ScheduleViewMode.week,
            'board' => ScheduleViewMode.board,
            _ => ScheduleViewMode.timeline,
          };
          _container.read(scheduleViewModeProvider.notifier).setMode(mode);
        }
        if (scopeId != null && scopeId.isNotEmpty) {
          final resolvedScope = scopeId.toLowerCase() == 'personal'
              ? (_container.read(authControllerProvider).user?.personalScopeId ??
                    'ALL')
              : scopeId;
          _container
              .read(selectedScopeFilterProvider.notifier)
              .select(resolvedScope);
        }
        if (weekOffset != null) {
          _container
              .read(weekOffsetProvider.notifier)
              .setOffset(weekOffset.clamp(-52, 52));
        }
        router.go('/schedule');
    }
  }
}

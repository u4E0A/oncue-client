import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/version_gate.dart';
import '../core/l10n/l10n_x.dart';
import '../core/providers/core_providers.dart';
import '../core/routing/deep_link_handler.dart';
import '../core/theme/oncue_theme.dart';
import '../features/admin/admin_console.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/upgrade_required_screen.dart';
import '../features/billing/billing_screen.dart';
import '../features/facts/facts_screen.dart';
import '../features/inbox/inbox_screen.dart';
import '../features/instances/instance_setup_screen.dart';
import '../features/instances/welcome_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/organizations/organizations_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/workspaces_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/task_detail/task_detail_screen.dart';

/// Normalizes custom-scheme `oncue://` URIs into internal GoRouter paths.
String? normalizeDeepLinkUriToRoute(Uri uri, {required bool billingEnabled}) {
  final parsed = parseOnCueDeepLink(uri);
  if (parsed == null) return null;
  return switch (parsed) {
    BillingResultDeepLink(:final orderId) =>
      !billingEnabled
          ? '/schedule'
          : (orderId != null && orderId.isNotEmpty
                ? '/billing?order_id=${Uri.encodeQueryComponent(orderId)}'
                : '/billing'),
    RouteDeepLink(:final routePath) => routePath,
    ResetPasswordDeepLink(:final token) =>
      token.isNotEmpty
          ? '/auth?reset_token=${Uri.encodeQueryComponent(token)}'
          : '/auth',
    InviteDeepLink() => null,
    ScheduleDeepLink() => '/schedule',
  };
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<String?>(
    instanceRegistryProvider.select((s) => s.activeInstanceId),
    (_, _) => refreshNotifier.trigger(),
  );
  ref.listen<AuthStatus>(
    authControllerProvider.select((s) => s.status),
    (_, _) => refreshNotifier.trigger(),
  );
  ref.listen<bool>(
    authControllerProvider.select(
      (s) => s.capabilities?.commercial?.billingEnabled == true,
    ),
    (_, _) => refreshNotifier.trigger(),
  );

  ref.listen<bool>(
    authControllerProvider.select((s) => s.canAdminister),
    (_, _) => refreshNotifier.trigger(),
  );
  ref.listen<String?>(
    authControllerProvider.select((s) => s.capabilities?.serverVersion),
    (_, _) => refreshNotifier.trigger(),
  );

  return GoRouter(
    initialLocation: '/schedule',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final activeInstance = ref.read(instanceRegistryProvider).activeInstance;
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      if (activeInstance == null || auth.status == AuthStatus.unconfigured) {
        return (loc == '/welcome' || loc == '/instances') ? null : '/welcome';
      }
      if (auth.status == AuthStatus.checking) {
        return (loc == '/loading' || loc == '/instances' || loc == '/welcome')
            ? null
            : '/loading';
      }
      if (isServerVersionUnsupported(auth.capabilities?.serverVersion)) {
        return (loc == '/instances' ||
                loc == '/welcome' ||
                loc == '/upgrade-required')
            ? null
            : '/upgrade-required';
      }
      if (loc == '/upgrade-required') {
        return auth.isAuthenticated ? '/schedule' : '/auth';
      }
      if (!auth.isAuthenticated) {
        if (loc == '/welcome' || loc == '/instances' || loc == '/auth') {
          return null;
        }
        return '/auth';
      }
      final hasResetToken =
          (state.uri.queryParameters['reset_token'] ?? '').isNotEmpty;
      if (loc == '/welcome' ||
          (loc == '/auth' && !hasResetToken) ||
          loc == '/loading' ||
          loc == '/') {
        return '/schedule';
      }
      final normalizedDeepLink = normalizeDeepLinkUriToRoute(
        state.uri,
        billingEnabled: auth.capabilities?.commercial?.billingEnabled == true,
      );
      if (normalizedDeepLink != null) {
        return normalizedDeepLink;
      }
      if (loc == '/admin' && !auth.canAdminister) return '/schedule';
      if (loc == '/billing' &&
          auth.capabilities?.commercial?.billingEnabled != true) {
        return '/schedule';
      }
      return null;
    },
    onException: (context, state, router) {
      final target =
          normalizeDeepLinkUriToRoute(
            state.uri,
            billingEnabled:
                ref
                    .read(authControllerProvider)
                    .capabilities
                    ?.commercial
                    ?.billingEnabled ==
                true,
          ) ??
          '/schedule';
      router.go(target);
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const _SessionBootstrapScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/instances',
        builder: (context, state) => const InstanceSetupScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => AuthScreen(
          initialResetToken: state.uri.queryParameters['reset_token'],
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, state) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (context, state) => const InboxScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/facts',
                builder: (context, state) => const FactsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/upgrade-required',
        builder: (context, state) => const ServerUpgradeRequiredScreen(),
      ),
      GoRoute(
        path: '/organizations',
        builder: (context, state) => const OrganizationsScreen(),
      ),
      GoRoute(path: '/admin', builder: (_, _) => const AdminConsole()),
      GoRoute(
        path: '/settings/ai',
        builder: (context, state) => const ServiceSettingsScreen(ai: true),
      ),
      GoRoute(
        path: '/settings/developer',
        builder: (context, state) => const ServiceSettingsScreen(ai: false),
      ),
      GoRoute(
        path: '/settings/workspaces',
        builder: (context, state) => WorkspacesSettingsScreen(
          initialScopeId: state.uri.queryParameters['scope_id'],
        ),
      ),
      GoRoute(
        path: '/tasks/:taskId',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          opaque: false,
          barrierColor: const Color(0x44000000),
          transitionDuration: const Duration(milliseconds: 200),
          reverseTransitionDuration: const Duration(milliseconds: 160),
          transitionsBuilder: (context, animation, secondary, child) =>
              SlideTransition(
                position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                    .animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                child: child,
              ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final side =
                  constraints.maxWidth >= 1000 &&
                  Navigator.of(context).canPop();
              final compact =
                  OnCueTextStyles.isDesktop &&
                  MediaQuery.textScalerOf(context).scale(13) <= 14;
              return Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: side
                          ? () => Navigator.of(context).maybePop()
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: side ? (compact ? 436 : 540) : constraints.maxWidth,
                    child: Material(
                      elevation: side ? 8 : 0,
                      child: TaskDetailScreen(
                        taskId: state.pathParameters['taskId'] ?? '',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      GoRoute(
        path: '/billing',
        builder: (context, state) => BillingScreen(
          initialOrderId:
              state.uri.queryParameters['order_id'] ??
              state.uri.queryParameters['billing_order'],
        ),
      ),
    ],
  );
});

class _SessionBootstrapScreen extends StatelessWidget {
  const _SessionBootstrapScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(context.l10n.authCheckingSession),
          ],
        ),
      ),
    );
  }
}

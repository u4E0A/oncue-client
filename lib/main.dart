import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/local_reminder_service.dart';
import 'core/providers/core_providers.dart';
import 'core/realtime/background_catchup.dart';
import 'core/routing/app_router.dart';
import 'core/routing/deep_link_handler.dart';
import 'core/storage/portable_storage.dart';
import 'features/auth/auth_controller.dart';
import 'features/billing/billing_providers.dart';

/// Headless background isolate entrypoint registered directly in the root
/// library (`package:oncue_client/main.dart`) for Android WorkManager and iOS
/// `BGAppRefreshTask`.
@pragma('vm:entry-point')
Future<void> onCueBackgroundCatchupMain() => runBackgroundUnreadCatchup();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureWindowsPortableStorageIfNeeded();
  final prefs = await SharedPreferences.getInstance();
  final reminderService = LocalReminderService(prefs: prefs);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      reminderServiceProvider.overrideWithValue(reminderService),
    ],
  );

  unawaited(
    reminderService.initialize(
      onTapRoute: (routePath) {
        container.read(appRouterProvider).push(routePath);
      },
    ),
  );

  final registryStore = container.read(instanceRegistryStoreProvider);
  unawaited(
    container
        .read(desktopTrayServiceProvider)
        .initialize(minimizeToTray: registryStore.loadDesktopMinimizeToTray()),
  );

  void dispatchDeepLink(ParsedDeepLink link) {
    final router = container.read(appRouterProvider);
    switch (link) {
      case BillingResultDeepLink(:final orderId):
        unawaited(
          container
              .read(activeCheckoutProvider.notifier)
              .checkOrderNow(manual: true, orderIdOverride: orderId),
        );
        if (container.read(isBillingEnabledProvider)) {
          final qs = (orderId != null && orderId.isNotEmpty)
              ? '?order_id=${Uri.encodeQueryComponent(orderId)}'
              : '';
          router.push('/billing$qs');
        }
      case RouteDeepLink(:final routePath):
        router.push(routePath);
    }
  }

  ParsedDeepLink? deferredLink;
  container.listen<AuthState>(authControllerProvider, (_, next) {
    final pending = deferredLink;
    if (pending != null && next.status != AuthStatus.checking) {
      deferredLink = null;
      if (next.isAuthenticated) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => dispatchDeepLink(pending),
        );
      }
    }
  });

  unawaited(
    container.read(deepLinkHandlerProvider).start((link) {
      final authState = container.read(authControllerProvider);
      if (authState.status == AuthStatus.checking) {
        deferredLink = link;
        return;
      }
      if (authState.isAuthenticated) {
        dispatchDeepLink(link);
      }
    }),
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const OnCueApp(),
    ),
  );
}

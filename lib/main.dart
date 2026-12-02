import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/local_reminder_service.dart';
import 'core/providers/core_providers.dart';
import 'core/routing/app_router.dart';
import 'core/routing/deep_link_handler.dart';
import 'features/billing/billing_providers.dart';

export 'core/realtime/background_catchup.dart' show onCueBackgroundCatchupMain;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  unawaited(
    container.read(deepLinkHandlerProvider).start((link) {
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
    }),
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const OnCueApp(),
    ),
  );
}

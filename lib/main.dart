import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/notifications/local_reminder_service.dart';
import 'core/providers/core_providers.dart';
import 'core/realtime/background_catchup.dart';
import 'core/storage/notification_sync_store.dart';
import 'core/storage/portable_storage.dart';

/// Headless background isolate entrypoint registered directly in the root
/// library (`package:oncue_client/main.dart`) for Android WorkManager and iOS
/// `BGAppRefreshTask`.
@pragma('vm:entry-point')
Future<void> onCueBackgroundCatchupMain() => runBackgroundUnreadCatchup();

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await configureWindowsPortableStorageIfNeeded();
  final startMinimized = args.contains('--minimized');
  final prefs = await SharedPreferences.getInstance();
  final notificationSyncStore = await openDefaultNotificationSyncStore();
  final reminderService = LocalReminderService(
    prefs: prefs,
    syncStore: notificationSyncStore,
  );

  final container = ProviderContainer(
    overrides: buildAppProviderOverrides(
      prefs: prefs,
      reminderService: reminderService,
      notificationSyncStore: notificationSyncStore,
    ),
  );
  final initialLocale = container.read(resolvedLocaleProvider);
  reminderService.updateLocale(initialLocale);
  container.read(desktopTrayServiceProvider).updateLocale(initialLocale);

  void onNavigate(String? routePath) =>
      openWindowAndNavigate(container, routePath);

  unawaited(reminderService.initialize(onTapRoute: onNavigate));

  final registryStore = container.read(instanceRegistryStoreProvider);
  unawaited(
    container
        .read(desktopTrayServiceProvider)
        .initialize(
          minimizeToTray: registryStore.loadDesktopMinimizeToTray(),
          startMinimized: startMinimized,
          onNavigateRoute: onNavigate,
        ),
  );

  AppDeepLinkDispatcher(container).start();

  runApp(
    UncontrolledProviderScope(container: container, child: const OnCueApp()),
  );
}

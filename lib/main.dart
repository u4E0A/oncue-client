import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/local_reminder_service.dart';
import 'core/providers/core_providers.dart';
import 'core/routing/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final reminderService = LocalReminderService();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      reminderServiceProvider.overrideWithValue(reminderService),
    ],
  );

  unawaited(
    reminderService.initialize(
      onTapTask: (taskId) {
        container.read(appRouterProvider).push('/tasks/$taskId');
      },
    ),
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const OnCueApp(),
    ),
  );
}

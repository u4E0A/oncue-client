import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers/core_providers.dart';
import 'core/realtime/realtime_coordinator.dart';
import 'core/routing/app_router.dart';
import 'core/theme/oncue_theme.dart';

class OnCueApp extends ConsumerStatefulWidget {
  const OnCueApp({super.key});

  @override
  ConsumerState<OnCueApp> createState() => _OnCueAppState();
}

class _OnCueAppState extends ConsumerState<OnCueApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(
      ref.read(realtimeCoordinatorProvider).onAppLifecycleChanged(state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'OnCue',
      debugShowCheckedModeBanner: false,
      theme: OnCueTheme.light(),
      darkTheme: OnCueTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

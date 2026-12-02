import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/core_providers.dart';
import 'core/routing/app_router.dart';
import 'core/theme/oncue_theme.dart';

class OnCueApp extends ConsumerWidget {
  const OnCueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

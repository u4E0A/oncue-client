import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_locale.dart';
import '../core/providers/core_providers.dart';
import '../core/theme/oncue_theme.dart';
import '../features/auth/auth_controller.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_router.dart';
import 'realtime_coordinator.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final serverLocale = ref
          .read(authControllerProvider)
          .user
          ?.preferences
          .locale;
      ref
          .read(serverLocaleHintProvider.notifier)
          .updateFromServerTag(serverLocale);
    });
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
  void didChangeLocales(List<Locale>? locales) {
    if (locales != null) {
      ref.read(systemLocalesProvider.notifier).update(locales);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(realtimeSyncProvider);
    ref.listen<String?>(
      authControllerProvider.select((s) => s.user?.preferences.locale),
      (prev, next) {
        ref.read(serverLocaleHintProvider.notifier).updateFromServerTag(next);
      },
    );
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(resolvedLocaleProvider);
    ref.listen<Locale>(resolvedLocaleProvider, (_, next) {
      ref.read(desktopTrayServiceProvider).updateLocale(next);
      ref.read(reminderServiceProvider).updateLocale(next);
    });

    return MaterialApp.router(
      title: 'OnCue',
      debugShowCheckedModeBanner: false,
      theme: OnCueTheme.light(),
      darkTheme: OnCueTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: kSupportedAppLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: router,
    );
  }
}

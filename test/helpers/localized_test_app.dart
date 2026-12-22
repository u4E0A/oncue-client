import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/l10n/generated/app_localizations.dart';

export 'package:oncue_client/core/l10n/app_locale.dart' show kSupportedAppLocales;

/// Shared delegates for widget tests pumping bare `MaterialApp` instances.
const List<LocalizationsDelegate<dynamic>> kTestLocalizationDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

/// Wraps [home] in a localized [MaterialApp] defaulting to `zh-CN` so existing
/// Chinese widget assertions remain stable while new tests pass `Locale('en')`.
MaterialApp buildLocalizedTestApp({
  required Widget home,
  Locale locale = const Locale('zh', 'CN'),
  ThemeData? theme,
  ThemeData? darkTheme,
  ThemeMode? themeMode,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: kSupportedAppLocales,
    localizationsDelegates: kTestLocalizationDelegates,
    theme: theme,
    darkTheme: darkTheme,
    themeMode: themeMode,
    home: home,
  );
}

import 'dart:ui';

import '../../l10n/generated/app_localizations.dart';

/// User-selected app language preference stored in [InstanceRegistryStore].
enum AppLocalePreference {
  system('system'),
  en('en'),
  zhCN('zh-CN');

  const AppLocalePreference(this.storageValue);

  final String storageValue;

  static AppLocalePreference fromStorage(String? raw) {
    final normalized = raw?.trim().replaceAll('_', '-').toLowerCase();
    if (normalized == null || normalized.isEmpty || normalized == 'system') {
      return AppLocalePreference.system;
    }
    if (normalized == 'en' || normalized.startsWith('en-')) {
      return AppLocalePreference.en;
    }
    if (normalized == 'zh' || normalized.startsWith('zh-')) {
      return AppLocalePreference.zhCN;
    }
    return AppLocalePreference.system;
  }

  /// Resolves this preference against the ordered device locale list.
  Locale resolve(List<Locale> systemLocales) {
    switch (this) {
      case AppLocalePreference.en:
        return const Locale('en');
      case AppLocalePreference.zhCN:
        return const Locale('zh', 'CN');
      case AppLocalePreference.system:
        return resolvePlatformLocale(systemLocales);
    }
  }
}

/// Supported Flutter app locales (English is default fallback).
const List<Locale> kSupportedAppLocales = <Locale>[
  Locale('en'),
  Locale('zh', 'CN'),
];

/// Normalizes a single BCP-47 locale tag into one of the supported locales, or null.
Locale? normalizeLocaleTag(String? raw) {
  if (raw == null) return null;
  final cleaned = raw.trim().replaceAll('_', '-').toLowerCase();
  if (cleaned.isEmpty || cleaned == '*' || cleaned == 'system') return null;
  if (cleaned == 'en' || cleaned.startsWith('en-')) {
    return const Locale('en');
  }
  // Map Simplified Chinese and (until zh-TW is registered) Traditional Chinese to zh-CN.
  if (cleaned == 'zh' || cleaned.startsWith('zh-')) {
    return const Locale('zh', 'CN');
  }
  return null;
}

/// Resolves the best supported [Locale] from the ordered platform locale list.
///
/// Iterates the full list (not just the first element) so a user with e.g.
/// `[ja-JP, zh-CN]` still matches `zh-CN` instead of falling back prematurely.
Locale resolvePlatformLocale(List<Locale> systemLocales) {
  for (final loc in systemLocales) {
    final lang = loc.languageCode.toLowerCase();
    if (lang == 'en') {
      return const Locale('en');
    }
    if (lang == 'zh') {
      return const Locale('zh', 'CN');
    }
  }
  return const Locale('en');
}

/// Converts a resolved [Locale] into the canonical BCP-47 tag sent via `Accept-Language`.
String toAcceptLanguageTag(Locale locale) {
  if (locale.languageCode.toLowerCase() == 'zh') {
    return 'zh-CN';
  }
  return 'en';
}

/// Converts a resolved [Locale] into the `intl` DateFormat locale key.
String toIntlLocale(Locale locale) {
  if (locale.languageCode.toLowerCase() == 'zh') {
    return 'zh_CN';
  }
  return 'en_US';
}

const Set<String> _kDefaultSiteSubtitles = <String>{
  '团队协作与日程协调系统',
  '单人 / 团队统一排期工作台',
  'Team scheduling and coordination',
  'Team collaboration and schedule coordination',
};

/// Returns true when [raw] is empty or matches an unmodified default seed subtitle.
bool isDefaultSiteSubtitle(String? raw) {
  final trimmed = raw?.trim() ?? '';
  return trimmed.isEmpty || _kDefaultSiteSubtitles.contains(trimmed);
}

/// Returns the native endonym for a supported locale (never translated).
String localeEndonym(Locale locale) {
  if (locale.languageCode.toLowerCase() == 'zh') {
    return '简体中文';
  }
  return 'English';
}

/// Looks up [AppLocalizations] without requiring a [BuildContext] (for tray,
/// reminders, background isolates, and pure-Dart error localizers).
AppLocalizations lookupAppL10n(Locale locale) {
  final effective = locale.languageCode.toLowerCase() == 'zh'
      ? const Locale('zh')
      : const Locale('en');
  return lookupAppLocalizations(effective);
}

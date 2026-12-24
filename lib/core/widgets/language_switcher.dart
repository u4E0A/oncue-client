import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../l10n/app_locale.dart';
import '../providers/core_providers.dart';
import '../theme/oncue_theme.dart';

/// Callback invoked after a locale change to optionally sync the resolved
/// BCP-47 tag (e.g. `'en'` / `'zh-CN'`) with the server user preferences.
typedef LocaleSyncedCallback = Future<void> Function(String effectiveTag);

/// Compact globe menu button displaying native endonyms (`English`, `简体中文`)
/// alongside `Follow System` so users can always switch back safely.
class LanguageSwitcherButton extends ConsumerWidget {
  const LanguageSwitcherButton({super.key, this.onLocaleSynced});

  final LocaleSyncedCallback? onLocaleSynced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(appLocalePreferenceProvider);
    final resolved = ref.watch(resolvedLocaleProvider);
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<AppLocalePreference>(
      key: const ValueKey('language-switcher-button'),
      tooltip: l10n.languageLabel,
      icon: const Icon(Icons.language, size: 18),
      initialValue: pref,
      onSelected: (next) async {
        await ref
            .read(appLocalePreferenceProvider.notifier)
            .setPreference(next);
        if (onLocaleSynced != null) {
          final effective = ref.read(resolvedLocaleProvider);
          await onLocaleSynced!(toAcceptLanguageTag(effective));
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<AppLocalePreference>>[
        CheckedPopupMenuItem<AppLocalePreference>(
          value: AppLocalePreference.system,
          checked: pref == AppLocalePreference.system,
          child: Text(
            '${l10n.languageFollowSystem} (${localeEndonym(resolved)})',
          ),
        ),
        CheckedPopupMenuItem<AppLocalePreference>(
          value: AppLocalePreference.en,
          checked: pref == AppLocalePreference.en,
          child: Text(l10n.languageEnglish),
        ),
        CheckedPopupMenuItem<AppLocalePreference>(
          value: AppLocalePreference.zhCN,
          checked: pref == AppLocalePreference.zhCN,
          child: Text(l10n.languageChineseSimplified),
        ),
      ],
    );
  }
}

/// Settings dropdown variant designed to accommodate future locales without overflow.
class LanguageSwitcherField extends ConsumerWidget {
  const LanguageSwitcherField({super.key, this.onLocaleSynced});

  final LocaleSyncedCallback? onLocaleSynced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final pref = ref.watch(appLocalePreferenceProvider);
    final resolved = ref.watch(resolvedLocaleProvider);
    final l10n = AppLocalizations.of(context);

    return DropdownButtonFormField<AppLocalePreference>(
      key: ValueKey(
        'language-field-${pref.storageValue}-${resolved.languageCode}',
      ),
      isExpanded: true,
      initialValue: pref,
      style: TextStyle(fontSize: 13, color: c.ink),
      icon: Icon(Icons.keyboard_arrow_down, size: 18, color: c.inkMuted),
      dropdownColor: c.surface,
      decoration: InputDecoration(
        labelText: l10n.languageLabel,
        prefixIcon: Icon(Icons.language, size: 16, color: c.inkMuted),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 32,
        ),
      ),
      items: <DropdownMenuItem<AppLocalePreference>>[
        DropdownMenuItem<AppLocalePreference>(
          value: AppLocalePreference.system,
          child: Text(
            '${l10n.languageFollowSystem} (${localeEndonym(resolved)})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem<AppLocalePreference>(
          value: AppLocalePreference.en,
          child: Text(
            l10n.languageEnglish,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem<AppLocalePreference>(
          value: AppLocalePreference.zhCN,
          child: Text(
            l10n.languageChineseSimplified,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      onChanged: (next) {
        if (next == null) return;
        unawaited(() async {
          await ref
              .read(appLocalePreferenceProvider.notifier)
              .setPreference(next);
          if (onLocaleSynced != null) {
            final effective = ref.read(resolvedLocaleProvider);
            await onLocaleSynced!(toAcceptLanguageTag(effective));
          }
        }());
      },
    );
  }
}

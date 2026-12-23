# Localization & Translation Guide

This guide explains how **`oncue-client`** (Flutter desktop and mobile) manages localization and how third-party contributors can add or refine languages.

- Backend and Web SPA localization guide: [`oncue-core/docs/guides/localization.md`](https://github.com/u4E0A/oncue-core/blob/main/docs/guides/localization.md)
- Writing tone and cross-platform terminology glossary: [`oncue-core/docs/maintainers/writing-and-style.md`](https://github.com/u4E0A/oncue-core/blob/main/docs/maintainers/writing-and-style.md)

---

## 1. Overview & Tooling

`oncue-client` uses Flutter's official `flutter_localizations` and `gen-l10n` pipeline configured in [`l10n.yaml`](../l10n.yaml):

- **Template catalog**: `lib/l10n/app_en.arb` (`en`, default fallback)
- **Existing translation**: `lib/l10n/app_zh.arb` (`zh`, Simplified Chinese)
- **Generated output**: `lib/l10n/generated/app_localizations.dart` (`AppLocalizations`, `nullable-getter: false`)
- **Missing-key report**: `build/l10n_untranslated.txt` (must contain `{}` before opening a PR)

### Resolution & Persistence

- `AppLocalePreference` (`system`, `en`, `zhCN`) is persisted via `InstanceRegistryStore`, which keeps Windows Portable installs strictly isolated inside `portable_data/` next to `OnCue.exe`.
- In `system` mode, signed-in users receive `serverLocaleHintProvider` (`user.preferences.locale`) before falling back to the full ordered `PlatformDispatcher.instance.locales` list (so `[ja-JP, zh-CN]` still matches `zh-CN` before falling back to `en`).
- Picking an explicit language in Settings syncs back to the server via `PATCH /api/v1/me/preferences`.
- `OnCueHttpClient` and `OnCueSseClient` send the resolved BCP-47 tag via `Accept-Language` on every request.

### Locale Identifier Mapping

Different platforms expect different separators for the same language:

| Target | Example: Japanese | Example: Traditional Chinese |
| ------ | ----------------- | ---------------------------- |
| ARB filename & `"@@locale"` | `app_ja.arb` / `ja` | `app_zh_TW.arb` / `zh_TW` |
| HTTP `Accept-Language` | `ja` | `zh-TW` |
| `intl` `DateFormat` locale | `ja_JP` | `zh_TW` |
| Android `res/` directory | `values-ja/` | `values-zh-rTW/` |
| Apple `CFBundleLocalizations` | `ja` | `zh_TW` |

---

## 2. Adding a New Locale (Step-by-Step)

1. **Create the ARB catalog**
   - Copy `lib/l10n/app_en.arb` to `lib/l10n/app_<locale>.arb` (for example, `app_ja.arb` or `app_zh_TW.arb`) and set `"@@locale": "<locale>"`.
   - Translate every message value while preserving all `{placeholder}` names and ICU syntax (`{count, plural, =1{...} other{...}}`). Leave `@key` metadata definitions unchanged (or omit them in non-template ARB files unless overriding placeholders).
   - Add a native endonym key for the new language (for example, `"languageJapanese": "日本語"`) to **every** ARB file. If the endonym uses non-Latin characters, add its key to the English-lint exemption check in `test/core/l10n/i18n_and_locale_test.dart` (alongside `languageChineseSimplified`).

2. **Regenerate `AppLocalizations`**
   - Run `flutter gen-l10n` (keep generated files under `lib/l10n/generated/` in sync).
   - Check that `build/l10n_untranslated.txt` contains `{}` (zero missing keys).

3. **Register the locale in `lib/core/l10n/app_locale.dart`**
   - Add the enum entry to `AppLocalePreference` (`storageValue`, `fromStorage()`, `resolve()`).
   - Add the `Locale(...)` entry to `kSupportedAppLocales`.
   - Update `normalizeLocaleTag()`, `resolvePlatformLocale()`, `toAcceptLanguageTag()`, `toIntlLocale()`, `localeEndonym()`, and `lookupAppL10n()`.
     > **Ordering pitfall (`zh_TW` / Traditional Chinese):** Match `tw`, `hk`, `mo`, or `Hant` script tags **before** the generic `zh` fallback to `zh-CN`.
   - Update `_kDefaultSiteSubtitles` if the server adds a new built-in default site subtitle.

4. **Expose it in `lib/core/widgets/language_switcher.dart`**
   - Add the new `AppLocalePreference` option to both `LanguageSwitcherButton` (`CheckedPopupMenuItem`) and `LanguageSwitcherField` (`DropdownMenuItem`).

5. **Check formatting and non-Widget surfaces**
   - `lib/core/utils/date_utils.dart`: review `formatShortDateTime()` (currently formats `zh` as `M/d` and other locales with `DateFormat('MMM d', toIntlLocale(locale))`).
   - `lib/core/l10n/api_problem_localizer.dart`: maps `ApiProblemException` `code` + `meta` to `AppLocalizations` without coupling `core/network/` to `BuildContext`. Add cases only if introducing new error codes.
   - Non-Widget surfaces use `lookupAppL10n(locale)` directly:
     - Desktop system tray menu & tooltip: `DesktopTrayService` (`lib/core/platform/background_keepalive_service.dart`)
     - Local schedule reminders, channel labels & test notifications: `computeReminderSchedule()` and `FlutterLocalNotificationDriver` (`lib/core/notifications/local_reminder_service.dart`)
     - Sync/notification fallbacks: `RealtimeCoordinator` (`lib/app/realtime_coordinator.dart`)
     - Date/diff formatters: `lib/core/utils/date_utils.dart`, `formatters.dart`, `task_rules.dart`

6. **Add native OS localization files**
   - **Android**: add `android/app/src/main/res/values-<qualifier>/strings.xml` (mirroring `values/strings.xml` and `values-zh-rCN/strings.xml`) with `sync_notification_default_text`, `sync_channel_name`, and `sync_channel_description`.
   - **iOS & macOS**: append the Apple locale code to `CFBundleLocalizations` in both `ios/Runner/Info.plist` and `macos/Runner/Info.plist`.

7. **Update tests and verify narrow layouts**
   - Update `test/core/l10n/i18n_and_locale_test.dart` to cover ARB parity, `resolvePlatformLocale`, `AppLocalePreference`, `Accept-Language`, tray tooltips, reminders, and date formatting for the new locale.
   - Verify widget layouts have zero `RenderFlex` overflow at mobile (`390×844`) and compact desktop (`720×800`) sizes (see `test/features/i18n/english_layout_and_overflow_test.dart`). Pay close attention to the 5 bottom navigation labels, segmented controls, badges, and dialog action bars.

---

## 3. Copy & Layout Guidelines

- Align terminology with the Web UI glossary in [`oncue-core/docs/maintainers/writing-and-style.md`](https://github.com/u4E0A/oncue-core/blob/main/docs/maintainers/writing-and-style.md) (`Workspace`, `Personal Space`, `Inbox`, `Flexible This Week`, `Project Facts`, `Notification Center`, `Negotiable` / `Locked`, `Decline` / `Propose Change`).
- Keep English UI labels in Sentence case, avoid exclamation spam and fullwidth punctuation (`：`, `、`, `（`, `）`, `「`, `」`, `。`, `…`), and preserve proper ICU plural forms (`1 min` / `30 min`, `1 unread notification` / `3 unread notifications`).
- Keep the 5 mobile bottom navigation tab labels concise (ideally one short word, `<= 10` characters in Latin scripts or `<= 4` CJK characters).
- Never literally translate `"15 Chinese characters"` for task visual-width caps (`30` title units / `50` checklist units); describe the effective cap for the target script instead.
- Never hardcode user-facing UI strings directly in `lib/`; keep all copy in `lib/l10n/app_*.arb`.

---

## 4. Verification Commands

<details open>
<summary><b>macOS / Linux (bash / zsh)</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"
flutter gen-l10n
cat build/l10n_untranslated.txt
flutter analyze
flutter test --reporter expanded
```

</details>

<details>
<summary><b>Windows (PowerShell)</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter gen-l10n
Get-Content build\l10n_untranslated.txt
flutter analyze
flutter test --reporter expanded
```

</details>

---

## 5. Translator Pull Request Checklist

- `lib/l10n/app_<locale>.arb` matches all keys, `{placeholder}` names, and ICU branches in `app_en.arb`.
- `flutter gen-l10n` succeeds and `build/l10n_untranslated.txt` is `{}`.
- `lib/l10n/generated/` files are regenerated and committed.
- Native endonym is added across ARBs and wired in `app_locale.dart` and `language_switcher.dart`.
- Android `values-<qualifier>/strings.xml` and iOS/macOS `Info.plist` (`CFBundleLocalizations`) are updated.
- `flutter analyze` reports zero issues and `flutter test --reporter expanded` passes (including narrow-screen overflow checks).
- Commit message follows Conventional Commits (e.g., `feat(l10n): add Japanese (ja) localization`).

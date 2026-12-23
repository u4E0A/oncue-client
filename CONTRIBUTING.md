# Contributing to OnCue Client (`oncue-client`)

Thank you for contributing to **`oncue-client`**. Before opening a pull request, review:

- [Client Architecture](docs/architecture.md)
- [Push & Background Sync Architecture](docs/push-architecture.md)
- [Localization & Translation Guide](docs/localization.md)
- Upstream Server Repository: [u4E0A/oncue-core](https://github.com/u4E0A/oncue-core)

---

## 1. Local Environment Setup (Project-Isolated)

Keep Dart pub caches (`.pub-cache/`) and Gradle caches (`.gradle-home/`) inside `oncue-client/` rather than installing packages globally.

### Prerequisites

- **Flutter** with **Dart SDK** `^3.14.0`
- **Android**: Android SDK (`compileSdk 37`) and **JDK 17** (if building Android)
- **iOS / macOS**: macOS + Xcode and CocoaPods (`iOS 15.0+`, `macOS 12.0+`, if building Apple targets)
- **Windows**: Visual Studio Desktop C++ workload + Developer Mode (if building Windows)

### Setup & Code Generation

<details open>
<summary><b>macOS (bash / zsh)</b></summary>

```bash
git clone https://github.com/u4E0A/oncue-client.git
cd oncue-client

export PUB_CACHE="$PWD/.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

</details>

<details>
<summary><b>Windows (PowerShell)</b></summary>

```powershell
git clone https://github.com/u4E0A/oncue-client.git
cd oncue-client

$env:PUB_CACHE = "$PWD\.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

</details>

---

## 2. Engineering Rules

1. **Zero Mock Production Code**: Never add fake repositories, stub auth bypasses, or mock API responses inside `lib/`. All test doubles stay strictly under `test/`.
2. **Protocol & Privacy Discipline**:
   - Preserve `encodeScopeIdPath` slash handling for `personal/{user_id}`.
   - Never forward Bearer `Authorization` headers across 3xx attachment download redirects, and reject non-`http(s)` redirect targets (`INVALID_REDIRECT`).
   - Keep Windows Portable builds zero-residue (data strictly inside `portable_data/`, no `%APPDATA%` or autostart registry writes, autostart switch hidden).
   - Keep capability-gated views (`commercial.billing_enabled`) strictly hidden when disabled by the server, and preserve `ENABLE_IN_APP_EXTERNAL_CHECKOUT` store compliance behavior.
   - Do not reference or couple to private commercial server extensions.
3. **Localization & Layout Consistency**: Keep all user-facing copy in `lib/l10n/app_*.arb` (no hardcoded UI strings in `lib/`), avoid exposing internal backend enums/codes, and align terminology with `oncue-core` Web UI (see [docs/localization.md](docs/localization.md)).

---

## 3. Quality Gates

Run both checks cleanly before submitting a pull request:

```bash
flutter analyze
flutter test --reporter expanded
```

If you modify ARB catalogs under `lib/l10n/`, regenerate localization classes and verify `build/l10n_untranslated.txt` is `{}`:

```bash
flutter gen-l10n
```

If you modify Freezed models, JSON serializable classes, or Drift tables, regenerate code before running checks:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 4. Submitting Pull Requests

1. Follow [Conventional Commits](https://www.conventionalcommits.org/) (e.g., `feat(schedule): ...`, `fix(sse): ...`, `docs(readme): ...`).
2. Add or update unit/widget tests under `test/` for all behavioral or copy changes.
3. Ensure `.pub-cache/`, `.gradle-home/`, `.data/`, `build/`, and signing secrets (`android/key.properties`, `*.jks`, `*.p12`) stay untracked.

By contributing, you agree that your contributions are licensed under the [Apache License 2.0](LICENSE).

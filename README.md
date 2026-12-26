<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/logo-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/logo-light.svg" />
  <img alt="OnCue" src="docs/assets/logo-light.svg" width="210" />
</picture>

<h3>Desktop &amp; Mobile Client</h3>

**Cross-platform desktop and mobile client for [OnCue](https://github.com/u4E0A/oncue-core). Coordinate team schedules, triage pending requests, and review cached plans offline.**

[![CI](https://github.com/u4E0A/oncue-client/actions/workflows/ci.yml/badge.svg)](https://github.com/u4E0A/oncue-client/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/u4E0A/oncue-client?include_prereleases&label=Release)](https://github.com/u4E0A/oncue-client/releases)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%C2%B7%20iOS%20%C2%B7%20Windows%20%C2%B7%20macOS-02569B?logo=flutter&logoColor=white)](pubspec.yaml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

[Download](#download) · [Highlights](#highlights) · [Build from Source](#build-from-source) · [简体中文](README.zh-CN.md)

<br />
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/desktop/en/timeline-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/desktop/en/timeline-light.png" />
  <img alt="OnCue desktop timeline" src="docs/screenshots/desktop/en/timeline-light.png" width="880" />
</picture>
<br />
<table>
  <tr>
    <td align="center" width="46%">
      <img alt="Desktop 7-Day Week View" src="docs/screenshots/desktop/en/week-light.png" width="390" /><br />
      <sub><b>Desktop Week Grid</b></sub>
    </td>
    <td align="center" width="27%">
      <img alt="Mobile Light Theme" src="docs/screenshots/android/en/mobile-timeline-light.png" width="160" /><br />
      <sub><b>Mobile (Light)</b></sub>
    </td>
    <td align="center" width="27%">
      <img alt="Mobile Dark Theme" src="docs/screenshots/android/en/mobile-timeline-dark.png" width="160" /><br />
      <sub><b>Mobile (Dark)</b></sub>
    </td>
  </tr>
</table>

</div>

---

## Download

Requires an [`oncue-core`](https://github.com/u4E0A/oncue-core) server (`>= 0.4.0`; older servers are prompted to upgrade). Prebuilt packages are published on [GitHub Releases](https://github.com/u4E0A/oncue-client/releases):

| Platform | Package | Notes |
| -------- | ------- | ----- |
| **Windows (Installer)** | `OnCue-*-windows-x64-setup.exe` | Per-user installer with shortcuts and `oncue://` links *(unsigned community build: click "More info -> Run anyway" on SmartScreen)* |
| **Windows (Portable)** | `OnCue-*-windows-x64-portable.zip` | Extract and run `OnCue.exe` directly; keeps runtime data inside `portable_data/` next to `OnCue.exe` |
| **Android** | `OnCue-*-android-arm64-v8a.apk` / `universal.apk` | Signed with the official release keystore (`SHA256SUMS.txt` included for verification) |
| **macOS (Universal)** | `OnCue-*-macos-universal.dmg` | Apple Silicon & Intel DMG: drag `OnCue.app` to `Applications` *(unsigned: allow once in System Settings -> Privacy & Security -> "Open Anyway", or run `xattr -cr /Applications/OnCue.app`)* |
| **iOS** | Source build (`Xcode`) | Built locally on macOS (prebuilt iOS distribution deferred); Linux desktop is not supported |

---

## Highlights

- **Welcome onboarding & multi-server switching**: Start with an optional default hosted server or connect to any self-hosted instance, preview invite codes before joining, and isolate credentials and caches per server.
- **Timeline, 7-Day Week Grid & Status Board**: Switch across daily schedules, an adaptive weekly grid (`1 / 3 / 7`-day mobile view), and status columns, plus quick task creation that needs no AI or LLM.
- **Light, Dark & System themes + Bilingual UI**: Supports English and Simplified Chinese with an in-app language switcher and OS appearance sync.
- **Global Search, Workspaces & Recovery**: Jump to tasks or facts with `Ctrl+K` / `Cmd+K`, manage workspace members and roles, and reset forgotten passwords via email.
- **Organizations, privacy & Bot access**: Manage organization members, workspace assignments, and auditable admin joins; control outside-organization search and invite confirmation rules; and manage Personal, Workspace, and Organization Bots with per-workspace grants.
- **Inbox, dependencies & attachments**: Confirm, negotiate, hand off, or decline tasks; preview schedule impact before saving edits; manage dependencies; review project fact changes; and preview image attachments inline.
- **Offline read-only cache & local reminders**: Review cached schedules when offline (write actions pause automatically) and get upcoming reminders that cancel automatically when tasks finish.
- **Desktop tray & compliant mobile sync**: Optional Windows/macOS tray minimize and autostart (hidden in Windows Portable mode), unread count on the macOS menu bar, instant catch-up on resume, and opt-in background sync on Android and iOS.

---

## Build from Source

### Prerequisites

- **Flutter** with **Dart SDK** `^3.14.0`
- **Android**: Android SDK (platform SDK `37`) and **JDK 17**
- **iOS / macOS**: macOS with **Xcode** and CocoaPods (`iOS 15.0+`, `macOS 12.0+`)
- **Windows**: Visual Studio (**Desktop development with C++**) and Windows Developer Mode

Keep package and Gradle caches project-local (`.pub-cache/`, `.gradle-home/`) to avoid polluting global directories.

### Setup & Verify

```bash
git clone https://github.com/u4E0A/oncue-client.git
cd oncue-client
```

<details open>
<summary><b>Windows (PowerShell)</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n # Required after editing lib/l10n/*.arb

flutter analyze
flutter test --reporter expanded
```

</details>

<details>
<summary><b>macOS (bash / zsh)</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n # Required after editing lib/l10n/*.arb

flutter analyze
flutter test --reporter expanded
```

</details>

### Platform Builds

<details>
<summary><b>Android</b></summary>

Configure `android/local.properties` (`sdk.dir`, `flutter.sdk`). Unsigned local builds fall back to debug keys; distribute outside local testing only with `android/key.properties` configured.

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
$env:GRADLE_USER_HOME = "$PWD\.gradle-home"
flutter build apk --debug
# Release App Bundle once android/key.properties is set:
flutter build appbundle --release
```

</details>

<details>
<summary><b>iOS & macOS (Xcode on macOS)</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"
flutter build ios --release
flutter build macos --release
```

</details>

<details>
<summary><b>Windows Desktop</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter build windows --release
```

</details>

When testing against a local `oncue-core` server: use `http://10.0.2.2:8000` in the Android emulator, `http://127.0.0.1:8000` on desktop or iOS simulator, or bind `oncue-core` to `0.0.0.0:8000` for physical devices on LAN.

---

## Technical Details & Documentation

- **Application ID & Deep Link Scheme**: `io.github.u4e0a.oncue` (`oncue://`)
- **Architecture & Sync**: Targets `oncue-core >= 0.4.0` (`/api/v1/*`); see [docs/architecture.md](docs/architecture.md) and [docs/push-architecture.md](docs/push-architecture.md).
- **Localization & Translations**: Add or refine app languages via [docs/localization.md](docs/localization.md).
- **Default Server Flags**: Pass `--dart-define=DEFAULT_SERVER_URL=<url>` and `--dart-define=DEFAULT_SERVER_NAME=<label>` at build time to pre-configure a one-tap hosted server alongside self-hosted instances (empty by default in source builds).
- **Store Compliance Flag**: Override `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true|false` at build time (defaults `false` on iOS, `true` on Android/Windows/macOS; billing views stay hidden on community servers).
- **Governance & Releases**: [CHANGELOG.md](CHANGELOG.md) · [CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md)

## License

Released under the [Apache License 2.0](LICENSE).

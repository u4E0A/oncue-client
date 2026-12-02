<div align="center">

# OnCue Client (`oncue-client`)

**Cross-platform Flutter client for [OnCue](https://github.com/u4E0A/oncue-core) (`0.1.0+1` · `io.github.u4e0a.oncue`).**

[![Flutter](https://img.shields.io/badge/Flutter-Android%20%C2%B7%20iOS%20%C2%B7%20Windows%20%C2%B7%20macOS-02569B?logo=flutter&logoColor=white)](pubspec.yaml)
[![Dart SDK](https://img.shields.io/badge/Dart-%5E3.14.0-0175C2?logo=dart&logoColor=white)](pubspec.yaml)
[![Protocol](https://img.shields.io/badge/oncue--core-%3E%3D%200.1.0%20(%2Fapi%2Fv1)-0E7490)](https://github.com/u4E0A/oncue-core)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

**English** · [简体中文](README.zh-CN.md)

</div>

---

## Overview

`oncue-client` is the native desktop and mobile application for connecting to any self-hosted or hosted [`oncue-core`](https://github.com/u4E0A/oncue-core) (`>= 0.1.0`) server.

- **Supported Platforms**: Android (`compileSdk 37`, JDK 17), iOS (`>= 15.0`), Windows (Desktop C++), and macOS. *(Linux desktop is not supported at this time.)*
- **Package / Bundle ID**: `io.github.u4e0a.oncue` (`oncue://` deep links)

---

## Core Features

- **Multi-Server Connection**: Connect to and switch between multiple OnCue servers via `GET /api/v1/capabilities` probing.
- **Auth, Invites & Sessions**: Sign in, register, preview invitation codes (`GET /api/v1/invites/{code}`), verify email, manage active sessions, and store per-server Bearer tokens in system secure storage (`FlutterSecureStorage`).
- **Schedule Views & Quick Create**:
  - **Timeline**: Flexible task dock (`本周弹性任务`), day-grouped schedule list with a live `此刻 HH:mm` marker, status badges, lock toggles, and a 5-second undo bar (`undo_complete`).
  - **7-Day Week Grid**: Week navigation and `08:00–22:00` multi-lane overlap layout.
  - **Status Board**: Responsive columns across task states (`PENDING_CONFIRM`, `WAITING`, `READY`, and optional `DONE`).
  - **Quick Create**: Zero-LLM task creation enforcing the 30 Unicode visual-unit title cap.
- **Pending Inbox (`待处理`)**: Handle confirmations, schedule conflicts, direct declines and negotiations, missing slot requests, cancellation notices, and cross-team rebalance approvals.
- **Task Detail Inspector**: Edit tasks inline with live `ripple-preview` conflict checks, `If-Match` optimistic locking, all 12 permission-gated task actions, linked fact change confirmation, binary attachments (upload, safe raster inline preview, S3-redirect-safe download, delete), and audit history.
- **Canonical Facts (`项目资料`)**: Search, create, and update shared facts (`仅更新内容` vs `修改说明（通知核对）`).
- **Real-Time SSE & Notification Center**: Reconnectable `/api/v1/me/events` stream with persisted `Last-Event-ID`, `: ping` keepalive handling, filterable Notification Center, and notification deep links.
- **Offline Read-Only Cache & Local Reminders**: Per-server Drift SQLite read-only cache with explicit offline banner, plus `flutter_local_notifications` due-soon reminders that automatically cancel when tasks complete or cancel.
- **Compliant Background Sync & Desktop Tray**: Unread notification catch-up on app resume and network recovery, desktop system tray minimize/autostart (`tray_manager`, `window_manager`), opt-in Android Foreground Service + WorkManager catch-up, and iOS `BGAppRefreshTask` (`io.github.u4e0a.oncue.refresh`).
- **Capability-Gated Plan & Quota Views**: Automatically hidden on community/self-hosted servers (`capabilities.commercial.billing_enabled != true`); when enabled on a server, displays current plan quota metrics, order history, QR/redirect checkout, and `oncue://billing/result` deep links (`ENABLE_IN_APP_EXTERNAL_CHECKOUT` store compliance switch supported).

---

## Screenshots

Store and release screenshots live under [`docs/screenshots/`](docs/screenshots/.gitkeep) (`android/`, `ios/`, `desktop/`).

---

## Protocol Compatibility with `oncue-core`

`oncue-client` (`0.1.0+1`) targets [`oncue-core`](https://github.com/u4E0A/oncue-core) `>= 0.1.0` over `/api/v1/*`:

| Capability / Mechanism | Requirement |
| ---------------------- | ----------- |
| Capability probing | `GET /api/v1/capabilities` (`initialized`, `registration_mode`, `email_verification_required`, `site`, `blob_backend`, `max_attachment_bytes`, `commercial`) |
| Auth & tokens | Bearer `Authorization` header (`/api/v1/auth/*`, `/api/v1/invites/{code}`) |
| Slash-preserving scopes | FastAPI `{scope_id:path}` routing for `personal/{user_id}` |
| Optimistic locking & idempotency | `ETag` / `If-Match: "v{version}"`, `Idempotency-Key` (UUID v4), RFC 7807 `application/problem+json` |
| Event streaming | `GET /api/v1/me/events` SSE with `Last-Event-ID`, `?after_event_id=`, and `: ping` keepalives |
| Attachment downloads | `/api/v1/attachments/{id}/download` (`?inline=true` for raster images; 302 presigned redirects fetched without `Authorization`) |
| Optional billing endpoints | `/api/v1/billing/{plans,me,checkout,orders,orders/{id}}` when `commercial.billing_enabled == true` |

See [docs/architecture.md](docs/architecture.md) and [docs/push-architecture.md](docs/push-architecture.md) for architecture and background sync details.

---

## Build & Run

### Prerequisites

- **Flutter** with **Dart SDK** `^3.14.0`
- **Android**: Android SDK (with platform SDK `37` matching `compileSdk = 37`) and **JDK 17**
- **iOS / macOS**: macOS with **Xcode** and CocoaPods (iOS deployment target `15.0+`)
- **Windows**: Visual Studio with **Desktop development with C++** workload and Windows Developer Mode enabled

All Dart/Flutter package caches (`.pub-cache/`) and Android Gradle caches (`.gradle-home/`) can stay isolated inside `oncue-client/`.

### 1. Clone, Dependencies & Codegen

```bash
git clone https://github.com/u4E0A/oncue-client.git
cd oncue-client
```

<details open>
<summary><b>macOS / Linux (bash / zsh)</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Verify code health
flutter analyze
flutter test --reporter expanded
```

</details>

<details>
<summary><b>Windows (PowerShell)</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Verify code health
flutter analyze
flutter test --reporter expanded
```

</details>

### 2. Platform Builds

<details open>
<summary><b>Android</b></summary>

Configure `android/local.properties` (`sdk.dir=...`, `flutter.sdk=...`) and, for release builds, configure signing in `android/key.properties` before distributing outside debug builds (`android/app/build.gradle.kts` falls back to debug keys by default).

```powershell
# PowerShell example with isolated Gradle cache
$env:PUB_CACHE = "$PWD\.pub-cache"
$env:GRADLE_USER_HOME = "$PWD\.gradle-home"
flutter build apk --debug
# Or release App Bundle once key.properties is configured:
flutter build appbundle --release
```

</details>

<details>
<summary><b>iOS & macOS (on macOS with Xcode)</b></summary>

```bash
export PUB_CACHE="$PWD/.pub-cache"

# iOS (defaults ENABLE_IN_APP_EXTERNAL_CHECKOUT=false for App Store compliance)
flutter build ios --release

# macOS
flutter build macos --release
```

Override store checkout presentation explicitly when building enterprise or internal distributions:

```bash
flutter build ios --release --dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true
```

</details>

<details>
<summary><b>Windows Desktop</b></summary>

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
flutter build windows --release
```

</details>

### 3. Connecting to a Local `oncue-core` Server

Start `oncue-core` (`python -m oncue serve --host 127.0.0.1 --port 8000` or `--host 0.0.0.0 --port 8000` for LAN devices):

- **Android Emulator**: `http://10.0.2.2:8000`
- **Desktop / iOS Simulator**: `http://127.0.0.1:8000`
- **Physical Mobile Devices on LAN**: bind `oncue-core` to `0.0.0.0:8000` and use your host LAN IP (or HTTPS reverse proxy).

---

## Store Compliance Flag

Pass `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true|false` at build time if overriding platform defaults:

- **iOS**: defaults to `false` (displays current plan and quota status without external purchase links).
- **Android / Windows / macOS**: defaults to `true`.

---

## Contributing & Security

- See [CONTRIBUTING.md](CONTRIBUTING.md) and [CHANGELOG.md](CHANGELOG.md).
- Report security issues privately via [SECURITY.md](SECURITY.md) (GitHub Private Vulnerability Reporting).

## License

Released under the [Apache License 2.0](LICENSE).

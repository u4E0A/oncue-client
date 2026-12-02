# OnCue Flutter Client (`oncue-client`)

Cross-platform Flutter client for **OnCue** (iOS, Android, Windows, macOS), designed against the `oncue-core` headless OpenAPI v1 & SSE backend (`main @ 85cdffd`).

## Key Features (Phase 1 MVP)

- **Multi-Instance Self-Hosted Support**: Connect and switch between multiple OnCue servers via live `GET /api/v1/capabilities` probing (no hardcoded server URL).
- **Secure Auth & Session Management**: Login, registration, invite code preview (`GET /api/v1/invites/{code}`), email verification flows, per-instance Bearer token storage in system Keychain/Keystore (`flutter_secure_storage`), and active device session management.
- **My Schedule**:
  - **Timeline**: Flexible backlog dock, day-grouped task list with live `此刻 HH:mm` needle, status dots, scope accent bars, rigidity toggles, and 5-second `undo_complete` SnackBar.
  - **7-Day Week Grid**: Week navigation, `08:00–22:00` hour grid with overlapping lane layout.
  - **Status Board**: Responsive columns for `PENDING_CONFIRM`, `WAITING`, `READY`, and optional `DONE`.
  - **Deterministic Quick Create**: Zero-LLM task creation with 30-visual-unit CJK/ASCII title validation.
- **Pending Inbox**: Task negotiations & direct declines, schedule conflicts, pending confirmations, cancelled notices, missing slot requests, and cross-team rebalance cards.
- **Task Detail Inspector**: Inline editing with live `ripple-preview` conflict checks, `If-Match` optimistic locking, all 12 FSM actions gated by `task.permissions`, linked `CanonicalFact` semantic change acknowledgement, binary attachments (upload / safe inline raster preview / download / delete), and audit history.
- **Canonical Facts**: Search, create, and update (`value_only` silent sync vs `semantic_definition` alert).
- **Real-Time SSE & Notification Center**: Reconnectable `/api/v1/me/events` stream with `Last-Event-ID` and `: ping` keepalive handling, filterable Notification Center, and click-to-navigate targets.
- **Offline Read-Only Cache & Local Reminders**: Instance-isolated Drift (SQLite) read-only cache and `flutter_local_notifications` due-soon reminders (with immediate ghost-reminder cancellation on task completion/cancellation and exact/inexact alarm fallback).
- **Commercial Billing Integration (`oncue-billing`, Phase 2)**: Capability-gated plan comparison, quota KPIs, idempotent checkout (`Idempotency-Key`), native SVG QR code matrix rendering (`qr_code_url`) with live countdown & 3s order polling, `oncue://billing/result` deep links, `billing.updated` SSE instant refresh, `403 PLAN_LIMIT_EXCEEDED` / `429 AI_QUOTA_EXCEEDED` upgrade guidance, and `ENABLE_IN_APP_EXTERNAL_CHECKOUT` store compliance flag. Completely hidden on open-source self-hosted instances (`billing_enabled != true`).
- **Multi-Platform Push & Legal Keep-Alive (Phase 2)**: Persisted SSE `Last-Event-ID`, automatic `AppLifecycleState.resumed` and connectivity-recovery unread catch-up, desktop system tray (`tray_manager` / `window_manager`), opt-in Android Foreground Service (`dataSync`) + WorkManager periodic catch-up + battery/autostart settings shortcuts, iOS `BGAppRefreshTask`, and pluggable `PushTransport` abstraction.

See [docs/architecture.md](docs/architecture.md) and [docs/push-architecture.md](docs/push-architecture.md) for the full architecture, push SPI contract, and phased roadmap.

### Store Compliance Flag (Billing Checkout)

Pass `--dart-define=ENABLE_IN_APP_EXTERNAL_CHECKOUT=true|false` at build time if overriding platform defaults (defaults to `true` on Android/Windows/macOS/Linux and `false` read-only quota mode on iOS App Store builds).

---

## Local Development (Project-Isolated)

All Flutter/Dart package caches and Gradle caches are kept local to `oncue-client/` so global environments remain clean.

### 1. Run Code Generation (`build_runner`)

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
D:\ProgramData\Environment\Flutter\bin\cache\dart-sdk\bin\dart.exe run build_runner build --delete-conflicting-outputs
```

### 2. Static Analysis & Tests

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
D:\ProgramData\Environment\Flutter\bin\flutter.bat analyze
D:\ProgramData\Environment\Flutter\bin\flutter.bat test
```

### 3. Android Debug Build

`android/local.properties` configures the local Android SDK and Flutter SDK paths. Run with JDK 17 and local Gradle home:

```powershell
$env:PUB_CACHE = "$PWD\.pub-cache"
$env:ANDROID_HOME = "D:\ProgramData\Environment\Android\Sdk"
$env:JAVA_HOME = "D:\ProgramData\Environment\Java\jdk-17"
$env:GRADLE_USER_HOME = "$PWD\.gradle-home"
D:\ProgramData\Environment\Flutter\bin\flutter.bat build apk --debug
```

### 4. Local Backend Integration (`oncue-core`)

From the parent `OnCue/` workspace root, start the backend using the project `.venv`:

```powershell
.\.venv\Scripts\python.exe -m oncue serve --host 127.0.0.1 --port 8000
```

- Android Emulator connects to host loopback via `http://10.0.2.2:8000`.
- Desktop / physical LAN devices connect via `http://127.0.0.1:8000` or LAN IP.

### Platform Notes

- **Windows Desktop**: Requires Visual Studio "Desktop development with C++" workload (MSVC, C++ CMake tools for Windows, Windows 10/11 SDK) and Windows Developer Mode enabled for plugin symlinks.
- **iOS / macOS**: Requires Xcode on macOS (`macos/Runner/*.entitlements` already include `com.apple.security.network.client` and user-selected file read/write entitlements).

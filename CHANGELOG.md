# Changelog

All notable changes to **OnCue Client (`oncue-client`)** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.1] - 2026-12-03

### Fixed
- **Android Release Startup Crash (AGP 9 / R8 Full Mode)**:
  - Added `android/app/proguard-rules.pro` and wired it in `android/app/build.gradle.kts` to preserve `RoomDatabase` / `androidx.work.impl.WorkDatabase_Impl` no-arg constructors (preventing `NoSuchMethodException` inside `InitializationProvider` -> `WorkManagerInitializer`), plus `OnCueCatchupWorker` and `OnCueSyncForegroundService`.
  - Added `android/app/src/main/res/raw/keep.xml` to protect dynamically referenced launcher/notification icon resources from R8 resource shrinking.
  - Set `android:allowBackup="false"` in `AndroidManifest.xml` to prevent `flutter_secure_storage` Keystore decryption failures after Android Auto Backup restores.

## [0.1.0] - 2026-12-03

Initial open-source release under the **Apache License 2.0**.

### Added
- **Multi-Server & Secure Authentication**:
  - Multi-instance onboarding (`GET /api/v1/capabilities`), server switching, sign-in, registration, invitation preview (`GET /api/v1/invites/{code}`), email verification, and active session management.
  - Per-instance Bearer session storage via `FlutterSecureStorage` (Android Keystore, Apple Keychain, Windows Credential Manager) with `oncue://` deep links (`io.github.u4e0a.oncue`).
- **Schedule, Inbox, Facts & Task Inspector**:
  - Schedule screen with Timeline (live now indicator, flexible task dock, lock toggles, 5-second undo bar), 7-Day Week Grid (`08:00–22:00`), Status Board, and deterministic Quick Create with 30 visual-unit title validation.
  - Pending Inbox (`待处理`) covering confirmations, conflicts, declines/negotiations, cancellation notices, missing slot requests, and cross-team rebalances.
  - Task Inspector supporting inline edits with live `ripple-preview`, `If-Match` optimistic locking, all 12 permission-gated task actions, fact change confirmation, attachments (upload, safe raster preview, S3-redirect-safe download, delete), and audit history.
  - Canonical Facts view supporting content updates vs semantic change review flags.
- **Real-Time SSE, Offline Cache & Multi-Platform Background Sync**:
  - Reconnectable `/api/v1/me/events` SSE client with persisted `Last-Event-ID`, `: ping` heartbeat handling, unread notification catch-up on app resume/connectivity restore, Notification Center filters, and deep-link routing.
  - Instance-isolated Drift SQLite offline read-only cache with read-only banner fallback, plus `flutter_local_notifications` due-soon reminders with automatic cancellation on task completion or cancellation.
  - Desktop tray integration (`tray_manager` / `window_manager`), opt-in Android Foreground Service (`OnCueSyncForegroundService`) + WorkManager periodic catch-up (`OnCueCatchupWorker`), iOS `BGAppRefreshTask` (`io.github.u4e0a.oncue.refresh`), and extensible `PushTransport` interface.
- **Capability-Gated Plan & Quota Views**:
  - Plan overview, quota metrics, order history, SVG QR code renderer, 3s polling, and `ENABLE_IN_APP_EXTERNAL_CHECKOUT` store compliance flag (hidden automatically on community instances when `commercial.billing_enabled != true`).
- **Release Readiness & CI**:
  - Standardized package/bundle identifiers (`io.github.u4e0a.oncue`), unified cross-platform Chinese UI copy & friendly error formatting, Apache-2.0 `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`, bilingual READMEs, and GitHub Actions CI (`flutter analyze`, `flutter test`).

# Changelog

All notable changes to **OnCue Client (`oncue-client`)** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Windows Self-Contained Portable Mode**: The portable zip now runs in isolated portable mode (`portable.mode` marker + `portable_data/` beside `OnCue.exe`), keeping local caches and runtime data inside the extracted folder without writing to `%APPDATA%` or the startup registry, and hiding the Windows autostart toggle in Settings.
- **Windows Installer Optional Cleanup**: Uninstalling interactively now prompts whether to remove local user data, while silent uninstalls preserve user data by default.

## [0.1.1] - 2026-12-03

### Fixed
- **Android Release Startup Crash**: Fixed an immediate launch crash on signed release builds where R8 full mode stripped `androidx.work.impl.WorkDatabase_Impl`'s no-arg constructor (along with `OnCueCatchupWorker`, `OnCueSyncForegroundService`, and launcher/notification icon resources) during WorkManager initialization.
- **Credential Persistence Across Android Backups**: Disabled Android Auto Backup (`android:allowBackup="false"`) so restored app installs no longer break Keystore-encrypted session storage.

## [0.1.0] - 2026-12-03

Initial open-source release under the **Apache License 2.0**.

### Added
- **Multi-Server Onboarding & Secure Sessions**: Connect to and switch between multiple `oncue-core` (`>= 0.1.0`) servers with capability probing, invitation preview, email verification, session management, `oncue://` deep links, and per-server credentials stored in system secure storage.
- **Schedule Views & Quick Capture**: Timeline (live now indicator, flexible weekly task dock, lock toggles, 5-second undo bar), 7-Day Week Grid (`08:00–22:00`), Status Board, and instant offline task creation with 30-unit title validation.
- **Pending Inbox, Project Facts & Task Inspector**: Handle confirmations, schedule conflicts, declines and negotiations, missing-slot requests, cancellations, and cross-team rebalances; inspect and edit tasks inline with conflict previews, permission-gated actions, file attachments (upload, safe image preview, download, delete), and audit history.
- **Real-Time Sync, Offline Cache & Background Reminders**: Reconnectable live event stream with missed-event catch-up, filterable Notification Center, per-server read-only offline cache, due-soon local reminders (auto-canceled on completion/cancellation), desktop system tray/autostart, optional Android background sync, and iOS background refresh.
- **Capability-Gated Plan Views**: Automatically hidden on community/self-hosted servers (`commercial.billing_enabled != true`); adapts dynamically when connected to commercial deployments with store compliance flags (`ENABLE_IN_APP_EXTERNAL_CHECKOUT`).
- **Release Packaging & CI**: Automated Android release APK builds (ARM64 + multi-ABI) verified with `apksigner`, Windows x64 Inno Setup installer and portable zip packaging, Apache-2.0 governance docs, and GitHub Actions CI (`flutter analyze`, `flutter test`).

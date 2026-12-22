# Changelog

All notable changes to **OnCue Client (`oncue-client`)** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.1] - 2026-12-23

### Fixed
- **Safe Undo After Navigation**: Fixed a crash when tapping **撤销** on the task-completion SnackBar after leaving the triggering screen by capturing `ProviderContainer` before async operations.
- **Dropdown State Resets Across Workspaces**: Fixed runtime `DropdownButtonFormField` assertion crashes when switching between workspaces with different member lists in Quick Create, Task Handoff, Reminder Settings, and Task Negotiation dialogs.
- **HTTP Client Lifecycle, Redirect Validation & Reminder Isolation**: Rejected non-`http(s)` attachment download redirect schemes (`INVALID_REDIRECT`), closed owned `Dio` clients on provider disposal and server probing, cleared previous-server local reminders when switching or removing the active server instance, and allowed failed instant OS notifications to retry instead of permanently deduplicating them.

### Changed
- **Modular Client Architecture & Performance**: Organized app bootstrap, routing, and realtime coordination under `lib/app/`, split API client mixins under `lib/core/network/api/`, extracted shared UI widgets and section cards, parallelized workspace member loading, and narrowed Riverpod `authControllerProvider` subscriptions with `.select(...)` to reduce unnecessary rebuilds.

## [0.2.0] - 2026-12-16

### Added
- **Password Recovery & Account Preferences**: Added self-service forgot-password, reset-password (`oncue://reset-password?token=...`), password change, profile editing, and schedule preferences (work hours, quiet hours, cooldown, and timezone) synced with `oncue-core` `v0.2.0`.
- **Workspace & Member Management**: Added a dedicated **工作区与成员** screen in Settings to create workspaces, join via invite codes, rename teams, generate invite codes, search and add registered users, manage member roles, remove members, and leave workspaces cleanly.
- **Global Search & Command Bar**: Added an interactive search and quick-command dialog (`Ctrl+K` / `Cmd+K` or header search button) powered by `/api/v1/me/search`, supporting archive inclusion toggles and direct jump navigation.
- **Task Dependencies, Negotiations & Inline Attachment Previews**: Added dependency selection/removal, full task negotiation proposals with deterministic presets and impact previews, copyable task links, `Ctrl+S` / `Cmd+S` quick save, and safe raster image thumbnails with lightbox downloads in Task Details.

### Changed
- **Web v0.2.0 Visual & Layout Alignment**: Aligned light and dark surfaces, typography hierarchy, sidebar workspace switcher with team/role badges, dismissible site announcement banner, and `980px` / `1280px` centered content containers with the Web app.
- **Adaptive Week Grid & Quick-Create Slots**: Expanded the Week Grid hour range dynamically to cover early/late tasks outside `08:00–22:00`, added a `1日 / 3日 / 7日` mobile span switcher with synchronized header/column scrolling, and enabled clicking empty hour slots to create tasks at that time.
- **Notification Center & Foreground Alert Suppression**: Enabled in-session preservation of clicked unread items in the **未读** tab, paginated loading, foreground OS notification suppression while keeping app-hidden/background/tray popups active (configurable in Settings), and desktop tray tooltips reflecting sync status.
- **Confirmation Safeguards & Order Partial Refunds**: Added confirmation dialogs before discarding unsaved task edits, removing attachments, removing saved server instances, revoking device sessions, logging out across all devices, or removing workspace members; surfaced partial refund amounts (`refunded_amount_cents`) in order history.

### Fixed
- Task history refreshes after removing an attachment. If the attachment list fails to load, you can retry from the task details screen.
- Joining a workspace refreshes the roster and any tasks transferred from a placeholder member.
- Reconnecting after an interrupted event resumes from the last complete, decodable update.
- Plan and order amounts retain all digits, including for large values and currencies with no decimal places.
- Terminal billing order statuses (failed, expired, and refunded) reflect cleanly in the billing summary without resetting the active plan or payment channel selection.
- Automatic session cleanup and missing-event recovery when the live event stream returns HTTP `401`, reconnects after transient drops, or removes the active user from a workspace (`scope.member_removed`), alongside `unassign_member_removed` audit labels and preservation of custom task durations.

## [0.1.4] - 2026-12-12

### Added
- **Welcome Onboarding & Default Server Flag**: Replaced the cold-start raw URL screen with a product welcome screen supporting build-time `DEFAULT_SERVER_URL` / `DEFAULT_SERVER_NAME` injection for one-tap sign-in while keeping self-hosted server setup and switching one tap away.
- **Desktop Tray Quick Menu & Menu Bar Unread Badge**: Expanded the Windows and macOS tray context menu with direct shortcuts (`打开 OnCue`, `未读通知 (N)`, `我的日程`, `待处理`, `设置`, and `退出 OnCue`) and updated the macOS menu bar icon to show unread notification counts beside the tray icon.
- **Test Notification Button in Settings**: Added a `发送测试通知` button under **消息推送与后台保活** in Settings so desktop and mobile users can verify OS notification permissions immediately.

### Fixed
- **Windows Close-to-Tray Interception & Tray Icon Visibility**: Fixed close interception by attaching `WindowCloseRequestedEvent` directly on the native `Window` instance rather than `WindowManager.instance` (so clicking the window close button minimizes to tray instead of exiting the process on Windows), and bundled `assets/icons/tray_icon.png` for crisp system tray icons on Windows and macOS.
- **Silent `--minimized` Autostart & Notification Window Wake-Up**: Suppressed initial window presentation when launched with `--minimized` on Windows and macOS (and included `--minimized` in macOS LaunchAgent entries), and automatically restored/focused the main window when clicking OS notifications, `oncue://` deep links, or tray shortcuts.

## [0.1.3] - 2026-12-11

### Added
- **macOS Community DMG Distribution**: Added a `build-macos` job to the release workflow that builds a Universal (`arm64` + `x86_64`) `OnCue.app` and packages `OnCue-<version>-macos-universal.dmg` with Gatekeeper launch notes in release notes and READMEs (pre-built iOS distribution stays deferred until Apple signing credentials are configured).

### Fixed
- **macOS Keychain Token Storage on Unsigned Builds**: Configured `SecureTokenStore` to use the legacy macOS login Keychain (`usesDataProtectionKeychain: false`) so ad-hoc signed community builds persist server tokens without failing with `errSecMissingEntitlement` (`-34018`).
- **macOS LaunchAgents Autostart Permissions**: Disabled App Sandbox in macOS `Release.entitlements` and `DebugProfile.entitlements` for non-App-Store community builds and XML-escaped executable paths when writing `~/Library/LaunchAgents/io.github.u4e0a.oncue.plist`.
- **macOS Menu Bar Tray, Dock Reopen & Quit Lifecycle**: Kept the app alive in the menu bar when closing the main window, restored hidden windows when clicking the Dock icon, configured platform-appropriate tray menu click triggers, and ensured "退出 OnCue" exits the macOS process cleanly.
- **macOS & iOS Local Server Networking**: Added `NSAllowsLocalNetworking` under `NSAppTransportSecurity` in macOS and iOS `Info.plist` files so self-hosted localhost and LAN HTTP servers connect cleanly.
- **iOS Background Refresh Execution & Locked Keychain Reads**: Registered Flutter plugins on the headless `BGAppRefreshTask` worker engine, moved worker engine startup and teardown onto the main thread with serialized cleanup, and set iOS token storage accessibility to `KeychainAccessibility.first_unlock_this_device`.

## [0.1.2] - 2026-12-04

### Added
- **Windows Self-Contained Portable Mode**: The portable zip now runs in isolated portable mode (`portable.mode` marker + `portable_data/` beside `OnCue.exe`), keeping local caches and runtime data inside the extracted folder without writing to `%APPDATA%` or the startup registry, and hiding the Windows autostart toggle in Settings.
- **Windows Installer Optional Cleanup**: Uninstalling interactively now prompts whether to remove local user data, while silent uninstalls preserve user data by default.

### Changed
- **Clearer Limit & Rate-Limit Feedback**: Added structured dialogs and wait-time (`Retry-After`) hints for rate limits, request/attachment size limits, and plan attachment/storage caps (including `413 PLAN_LIMIT_EXCEEDED`), plus client-side pre-upload size/count checks and form length guards matching `oncue-core` security bounds.
- **Billing Downgrade & Pending-Order Safeguards**: Disabled checkout for lower-tier plans while an active or trialing higher-tier subscription has not expired, surfaced pending-order reminders near the per-user cap, and sanitized duplicate-submission conflict messages.
- **UI Copy & Terminology Alignment**: Standardized end-user labels across schedule, task detail, and project facts screens (`个人空间`, `项目资料`, `待补充信息`, `排期影响预览`) and removed internal engineering identifiers from ordinary views.

### Fixed
- **Live Sync Connection-Cap Handling**: Handled `/api/v1/me/events` `429` connection limits with `Retry-After` backoff, a `连接达上限` status badge, and an inline reconnect prompt in Settings instead of rapidly retrying.
- **Plan Attachment Limit Dialog Classification**: Recognized `413 PLAN_LIMIT_EXCEEDED` responses as plan limit dialogs (with billing navigation gated strictly to commercial deployments).
- **Task Detail Hydration Loop**: Prevented repeated attachment and history reloads during clean renders of Task Detail views by skipping redundant task rehydration on unchanged versions and scheduling side-data loading post-frame.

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

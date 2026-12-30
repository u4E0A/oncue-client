# Changelog

All notable changes to **OnCue Client (`oncue-client`)** are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Desktop Portable DPAPI Token Storage & Three-Way Feature Parity**: Added pure `dart:ffi` Win32 DPAPI `PortableWindowsTokenStore` (`tokens.dpapi.json`) for Windows portable mode; added `InitiateRebalanceDialog` on team schedules; added Fact `label` editing and `listFactReferences` dialog; added `default_work_preset` and `liaison_user_id` editing in `EditWorkspaceSettingsDialog`; added archived-org filter toggle and audit action filter/pagination in `OrganizationsScreen`; added Bot grant permission subset/expiry selection and inline edit (`patchBotGrant`) plus webhook event editing (`updateWebhook`); added negotiation counter-offer `flex_window_end` picker/clear, checklist editor (max 3 lines, 50 visual units), and `task_checklist` decoding; and wired Step-up deferred-order reconciliation controls in `admin_billing.dart`.
- **Parity, Deep Links & Desktop Undo**: Added scope link removal, bridge revocation (with tappable `contractTaskId` links), and webhook pause/resume (`PATCH /api/v1/webhooks/{id}`); extended `parseOnCueDeepLink` with `oncue://organizations` and `http`/`https` `?task=`, `?billing_order=`/`?order_id=`, `?reset_token=`, and `?view=`/`?scope=`/`?week=` links while preserving unauthenticated links across `/auth`; added desktop `Ctrl/Cmd+Z` undo (`pendingUndoProvider`) for task completion and rescheduling plus Personal Space `L` lock toggling; made Inbox `openRunReview` fullscreen on `< 640px`; and added Timeline "Jump to Today" and per-day `+` quick-create buttons.

### Fixed
- **Deep-Review Session Isolation, Deep Links, Undo & Attachment Transfer Guards**: Cleared SQLite instance cache, `lastEventId`, `seenNotifIds`, and `selectedScopeFilterProvider` on `refresh()` 401 and account switches; restricted regular-member attachment transfers to the owning org (and blocked archived org transfers); fixed `ScheduleComposer.didUpdateWidget` draft scope preservation; expanded `parseOnCueDeepLink` with `?scope=personal`, `weekOffset` clamping (`-52..52`), `?nav=`, and `..` traversal rejection; decoupled `Ctrl/Cmd+Z` undo from origin widget `context.mounted` and guarded SnackBar/offline/API errors; fixed `timeline_view.dart` day-header layout, `developer_settings.dart`/`ai_service_settings.dart` null-safe API access and admin gating, `token_dialog.dart` org team filtering, and `review_panel.dart` `flex_window_end` clearing; and updated `docs/web-client-parity.zh-CN.md`.
- **Dropdown Safety, Composer, Offline Detail & Reminder Fixes**: Fixed 6 `DropdownButton` assertion risks, replaced phantom webhook event names, added `botNoScopesAvailable` and related EN/ZH ARB strings, tightened `@member` autocomplete and extraction boundaries, cleared stale radar state when shrinking from tablet/desktop to phone width, highlighted `composer-chunk-badge` when exceeding `maxIngestChunks`, aligned `text_width` SMP CJK/emoji widths, added `updateCachedTaskIfPresent` offline detail lookup, aligned `TaskNegotiationItem` DTO fields and diff-only counter submission, fixed DST fall-back / quiet-hours reminder scheduling, and removed a duplicate `dart:async` import in `app_shell.dart`.
- **Web Parity Alignment**: Added composer char/chunk counter, inline `@member` radar strip with one-tap free-slot prefill, and dismissible pasted-message perspective banner in `ScheduleComposer` (forwarding perspective and recipient to `IngestDialog`); added active overnight carryover projection on Today in `TimelineView` with `↳ Cont.` / `↳ 接前日` and pending-change badges; added editable `flex_window_end` pickers, clear actions, backlog badges, and diff formatting across Quick Create, Task Details, and Review Panel; added synced bounded End Time pickers and overnight badges across Review Panel, Task Negotiate Dialog, and Negotiation Counter-Offer forms; added Negotiation Counter-Offer (`decision: "counter"`) in Inbox and Task Details; and added scoped Webhook creation with exact event chips plus existing Bridge listing, optional fields (`due_at`, `deliverable`, `peer_endpoint_url`), and `30` visual-unit title validation.

### Fixed
- **Billing, Auth, Notifications & Date Utilities**: Preferred `occupied_org_seats` (falling back to `seat_count`) in `BillingEntitlementSummary`; exempted `/api/v1/auth/change-password` and `INVALID_PASSWORD` / `PASSWORD_CONFIRM_REQUIRED` / `PASSWORD_CONFIRMATION_REQUIRED` / `ADMIN_STEP_UP_REQUIRED` 401 responses from clearing the active session; fixed night-shift quiet-hours wake calculation (`workStart >= quietStart`); fixed DST week arithmetic, DST fall-back segment projection, multi-day `+Nd` / `+N天` ranges, `TBD` exclusion from day segments, `1.5h` / `1.5 小时` preset labels, and the 1-minute floor in `getTaskTimingStatus`.
- **Layout Overflow, Week Grid & Composer Guards**: Wrapped `SseStatusPill` with ellipsis and tightened narrow header padding; auto-closed the desktop drawer when switching back to a pinned sidebar; wrapped mobile `TimelineTaskCard` metadata cleanly on `360px` screens; clamped compact `< 38px` `WeekTaskBlock` text scaling against `1.5x` overflow; fixed `WeekGridView` preview/ripple hour-range scroll compensation, `[0, 23:45]` drag bounds, bottom clamping, previous-week continuation previews, and ripple shift ghosts; deduplicated `ScheduleFocus` nodes by `taskId`; made `/private` resolution dynamic in `ScheduleComposer` so removing it restores the prior workspace; prevented cursor moves from reopening dismissed autocomplete; limited `KeyRepeatEvent` handling to arrow keys and ignored empty `Ctrl/Cmd+Enter`; stripped `@member` mentions into `initialAssigneeId` with clipped `30`-unit titles and unclipped `sourceText`; cleared recipient on Personal Space switches in `IngestDialog`; switched checklist validation to `50` visual units; sanitized `durationMinutes <= 0` across schedule/review/negotiate controls; and passed real `tasksById` maps into Inbox `TaskPendingDiffCard`.

## [0.4.5] - 2026-12-28

Adds cross-midnight (overnight) timed task support in the Week Grid, Quick Create, and Task Details with day-segment projection, split continuation blocks, synced End Time pickers, `15m–12h` duration presets, and next-day (`+1d` / `次日`) time range formatting. Requires `oncue-core >= 0.4.0`.

### Added
- **Cross-Midnight (Overnight) Timed Tasks & Day-Segment Week Grid**: Added `DayTimeSegment` / `projectIntervalToDaySegments` / `computeSegmentLanes` helpers in `date_utils.dart` (reusing `computeDayLanes` on top) so `WeekGridView` splits overnight tasks across local midnight boundaries and Sunday-to-Monday week transitions without zero-length `24:00` tails, renders `接前日` / `Cont.` continuation blocks with tap-to-open and bottom-edge duration resizing (preserving the original `due_at`), projects split drag previews across day columns, clamps heights inside columns, always shows `次日` / `+1d` (or `24:00`) in `formatTimeRange` across midnight, expands duration presets to `15m–12h`, and adds synced End Time pickers with overnight badges in Quick Create and Task Details (raising resize/picker cap to `1440` minutes).

## [0.4.4] - 2026-12-28

Fixes Composer bottom toolbar wrapping caused by full-width expansion of the `/ commands` button and hides the clickable `/ commands` menu button on Windows and macOS desktop (keeping Web's muted hint while preserving the touch menu on tablets and phones). Requires `oncue-core >= 0.4.0`.

### Fixed
- **Composer Bottom Toolbar Single-Row Alignment**: Removed full-width expansion caused by `alignment: Alignment.center` on the `/ commands` button container in `ScheduleComposer`, keeping the workspace selector, file import, `/ commands`, `@ members`, Quick Create, and AI Add controls aligned on one row on desktop and tablet.

### Changed
- **Desktop Composer Hint Parity**: Hidden the clickable `/ commands` menu button on Windows and macOS (showing Web's muted `/ commands · @ members` text hint instead, since desktop users type `/` and `@` directly with a physical keyboard), while keeping the clickable `/` command menu on touch tablets (`>= 720dp`) and phones (`< 720dp` `suffixIcon`).

## [0.4.3] - 2026-12-28

Brings a Web-aligned inline multi-line Composer with bilingual slash commands and @mentions, preserves desktop layouts on narrowed Windows/macOS windows (folding only the sidebar into a drawer below 720px), aligns tablet layouts (`>= 720dp`) with desktop across Settings, Quick Create, Schedule, Facts, Inbox, Notifications, and Billing, and adds a touch-friendly slash command menu with one-tap clearing. Requires `oncue-core >= 0.4.0`.

### Added
- **Web-Aligned Inline Multi-Line Composer & Slash/`@` Autocomplete (Desktop & Tablet)**: Replaced the single-line draft bar on desktop (all window widths) and tablet viewports (`>= 720dp` on Android/iOS) with a rounded inline multi-line card Composer (`ScheduleComposer`) matching Web's layout: target workspace pill dropdown (synced with sidebar/filter and defaulting to Personal Space), inline file import, clickable `/ commands` menu button, subtle `@ members` text hint (no extra `@` button; typing `@` pops up suggestions directly), active command badge with one-tap `×` clear, Clear, Quick Create, and AI Add buttons (`32px` desktop, `36px` tablet touch targets), while keeping a compact `48px` single-line bar with a lightweight `/` menu in `suffixIcon` on phones (`< 720dp`). Added bilingual `/` slash-command autocomplete (`/assign`/`/安排`, `/private`/`/私事`, `/notes`/`/纪要`, `/plan`/`/规划`, `/batch`/`/批量`) and `@` member autocomplete with IME composing protection across both card and phone modes, `Ctrl/Cmd+Enter` one-click AI submission (`autoStart`), and `/` command parsing on submit inside `IngestDialog`.

### Changed
- **Desktop-Preserved & Tablet-Aligned Responsive Layout (`isDesktopLayout`)**: Introduced `OnCueTextStyles.isDesktopLayout(context)` (`isDesktop || width >= 720`) so Windows and macOS always keep desktop layout components even when narrowed (folding only the `232px` sidebar into a drawer behind a top-left menu button below `720px` instead of switching to the mobile bottom `NavigationBar` or single-line composer), while Android/iOS tablets (`>= 720dp`) align with desktop layouts for the inline card Composer, tabbed Settings (plus sidebar/notification/search tab routing), centered Quick Create dialog with expanded suggestions, inline workspace filter chips, `1280px` board width, 2-column Project Facts, wide Inbox rows, and wide billing order tables. Hardware/OS specifics (touch target sizing, week-grid long-press gestures and hints, desktop keyboard shortcuts, tray, and mobile background services) remain gated by `OnCueTextStyles.isDesktop`.

### Fixed
- **Schedule Composer Control Height Alignment**: Matched the height of the quick-title input (`schedule-draft-title`), AI Batch Import button (`ingest-open`), and Quick Create button (`quick-create-fab`) in the compact phone composer (`48px`) and aligned desktop/tablet composer toolbar controls (`32px` desktop / `36px` tablet).

## [0.4.2] - 2026-12-28

Hardens cross-engine notification synchronization with a shared SQLite WAL store, fail-closed background catch-up, immediate logout/401 delivery blocking, unified foreground suppression, startup instance reconciliation, and local/server `DUE_SOON` deduplication, and strips raw transport boilerplate from non-JSON HTTP error fallbacks. Requires `oncue-core >= 0.4.0`.

### Fixed
- **Localized Fallback for Non-JSON HTTP 5xx/Error Responses**: Stripped raw Dio `badResponse` developer messages (such as `This exception was thrown because the response has a status code of 500...`) and cleared fallback detail for `>= 500` non-JSON responses in `ApiProblemException`, so screens render concise localized messages (`Request failed (500)` / `请求失败（500）`) instead of leaking transport boilerplate.
- **Cross-Engine Session Isolation & Concurrent Notification Dedup**: Added a shared SQLite WAL `NotificationSyncStore` (`oncue_notification_sync.sqlite`, `BEGIN IMMEDIATE` transactions with an in-memory fallback for Web/foreground resilience) persisting `session_epoch`, `active_instance_id`, `blocked_instances`, `local_due_reminders`, leased `inflight_notifications` delivery claims, and atomically merged `seen_notifications` across the foreground UI engine and headless background catch-up engines (Android WorkManager / iOS `BGAppRefreshTask`). Prevents delayed background catch-up requests from popping stale notifications or polluting seen IDs after switching instances, removing the active instance, or signing out (even with stale `SharedPreferences`), coalesces concurrent SSE/background sends across notification ID aliases while preserving retry on failure, and migrates legacy `SharedPreferences` seen IDs automatically.
- **Notification Sync Fail-Closed, Logout Gating, Foreground Suppression & Local/Server `DUE_SOON` Dedup**:
  - Failed closed in headless background catch-up when the shared SQLite store cannot be opened (via `tryOpenSharedNotificationSyncStore()`) and preserved legacy `SharedPreferences` seen IDs until persistent SQLite storage recovers.
  - Blocked instances immediately in `blocked_instances` at the start of `logout()`, `handleUnauthorized()`, and `refresh()` 401 handling (before remote logout completes or local token deletion finishes) so neither existing nor newly started catch-ups can send notifications until re-authentication succeeds.
  - Scoped non-active server removal (`removeInstance`) to `clearInstanceSyncState` without bumping the active instance's `session_epoch`, preventing lost seen-ID persistence and duplicate notifications on the active server.
  - Unified foreground suppression rules between SSE delivery and foreground `RealtimeCoordinator.catchUpUnread()` while keeping paused, tray-hidden, and headless background catch-up alerts enabled.
  - Reconciled `sync_state.active_instance_id` with persisted `SharedPreferences` via `reconcileActiveInstance()` on startup (bumping `session_epoch` and clearing stale leases on mismatch) so abnormal exits during server switching never leave valid notifications permanently rejected.
  - Unified `DUE_SOON` deduplication between local scheduled reminders and server SSE/unread notifications using `due_soon:<taskId>:<dueAtUtcSec>` and `local_due_reminders`: suppresses duplicate server popups once a local alarm has fired (while keeping server inbox records), cancels pending local alarms when server `DUE_SOON` delivers first, preserves local alarms and retryability on send failure, and re-arms cleanly when `due_at` changes.

## [0.4.1] - 2026-12-27

Fixes organization detail loading and workspace adoption flows for regular organization members, sends `draft_hash` when confirming AI drafts, and completes renewal labels, credit breakdowns, next-renewal pricing, and formatted byte limits in subscription quotes. Requires `oncue-core >= 0.4.0`.

### Fixed
- **Draft Confirmation Version Check**: Sent `draft_hash` on `POST /api/v1/runs/{run_id}/resume` from Inbox and Ingest dialogs so stale or concurrent edits are rejected cleanly.
- **Organization Member Loading, Transfers & Bot Grants**: Split regular member fetches from admin-only endpoints in `OrganizationsScreen` to prevent 403 errors from clearing workspace/member lists, hid admin-only tabs (`Org Bots`, `Audit log`) for regular members, skipped token fetches on archived organizations, showed a concise member overview card, opened workspace adoption requests and own-request cancellation to regular members (`listOrgTransfers`), restricted `Approve`/`Reject` transfer buttons to organization `OWNER`s, added workspace Bot grant listing and Approve/Pause/Resume/Revoke controls (`GET /api/v1/scopes/{scope_id}/bot-grants`) across Workspaces, Organizations, and Developer settings, and added org-to-user / user-to-org attachment ownership transfer choices on org-managed workspaces.
- **Billing Subject Isolation, Deferred-Conflict Status & Quote Breakdown**: Cleared active checkout state and polling when switching billing subjects or server instances, guarded `BillingPlanPicker` async quote/checkout flows by snapshotting the originating subject, server instance, and user before requests and checking `mounted` before reading Riverpod `ref` (dropping stale responses on subject switch, page exit, or server switch without showing QR codes, starting polling, or launching payment links), surfaced `deferred_conflict` orders with amber reconciliation status/notices and admin filter chips (stopping polling without showing success), displayed `free_orgs_count` against `max_free_orgs`, matched `order_kind: "renewal"` cleanly (instead of displaying `New subscription`), added line-item credit breakdowns (`active_prorated`, `scheduled_full`), displayed `next_renewal_price_cents`, and localized/formatted byte-based quota decreases.
- **Invite Confirmation Flow & Bound Link Invites**: Replaced deprecated `invite_claimed` parsing with `invite_bound` on `RegisterResponse` (preserving `InviteClaimInfo` for explicit accept calls), added `InviteDeepLink` parsing (`oncue://invite` and `?invite=` URLs) and per-instance `pendingInviteCodeProvider` persistence across register/login/verification (with per-instance sequencing and serialized writes so synchronous clears on authenticated deep links cannot be overwritten by delayed saves), updated misleading register/login invite copy, hardened the explicit post-auth confirmation dialog in `AppShell` to capture Riverpod references before awaiting and guard post-await callbacks against widget disposal and instance switches, and filtered pending invites while displaying `shadowTaskCount` on Inbox invite cards.
- **Billing Subject Recovery & Admin Net Revenue Labels**: Scoped `selectedBillingSubjectProvider` to the active instance, automatically reset ineligible or archived organization subjects back to personal billing, kept the subject switcher visible in loading/error states with a personal fallback button, invalidated `organizationsProvider` on refresh, and updated admin billing views to label active subscriptions, per-currency net revenue, and per-order refunded amounts.
- **SSE Snapshot Resync & Real-Time Draft/Grant Sync**: Updated `stream.resync_required` in `RealtimeCoordinator` to refresh capabilities (including site metadata) and conditionally invalidate billing summary/plans only when billing/subscription management is enabled (zero billing requests in community mode), added `stream.resync_required` to the Admin Console refresh set, and handled `run.{interrupted,completed,cancelled,failed}`, `bot.grant_updated`, `invite.{created,updated}`, and `organization.*` events (refreshing `pendingRunsProvider`, `developerTokensProvider`, `scopeBotGrantsProvider`, `orgSyncTickProvider`, and `scopeInvitesSyncTickProvider`) while keeping opaque range `Last-Event-ID` cursors intact across reconnects.
- **Reminder Isolation, Unified Dedup, Retry Safety & Admin Plan Guards**: Cleared pending local reminders across `upsertAndActivate` as well as `selectInstance`/`removeInstance` with epoch-serialized `LocalReminderService` ops and active-instance/auth checks in `myScheduleProvider`; shared `unot_*`/`ntf_*`/`broadcast_id` dedup keys between SSE events and unread catch-up; persisted `seenNotifIds` only after `showInstantNotification` succeeds (preserving foreground suppression and initial seed silence) so plugin send failures retry cleanly; tracked per-task `(dueAt, fireAt)` reminder records to prevent repeated `now + 5s` alerts inside the due-soon window while re-arming on reschedule; aligned local due-soon scope to `EXACT` + `READY`/`PENDING_CONFIRM` with quiet-hours deferral; and locked `subject_type` on edit plus `is_default_free`/`is_active` for default free plans in the Admin Console plan editor (defaulting new plans to `is_active: true`).
- **Catch-Up Isolation, Concurrent Notification Dedup & User-Timezone DND Scheduling**: Guarded `performUnreadCatchup` and `RealtimeCoordinator` (`catchUpUnread`, `_dispatchRealtimeOsNotification`) by session epoch, reminder epoch, active instance, and auth state (and triggered `cancelAll()` synchronously at the start of `logout`/`handleUnauthorized`) so delayed responses after switching, removing, or signing out never emit stale notifications or pollute `seenNotifIds`; coalesced concurrent in-flight `showInstantNotification` calls across shared keys/aliases with per-instance serialized `InstanceRegistryStore.addSeenNotifIds` merging while preserving retry on failure; distinguished already-triggered vs pending `(dueAt, fireAt, isImmediate)` reminder records so quiet-hours/work-window/timezone changes reschedule pending alerts accurately without post-due firing or duplicates; and evaluated quiet hours and work-start rollover strictly in the user's configured IANA `timezone` (handling DST and device/account timezone differences identically to Core).

## [0.4.0] - 2026-12-27

Adds organization management, outside-organization privacy controls, pending invite and AI draft review in Inbox, scoped Personal/Workspace/Organization Bot management, attachment ownership transfer, and server-calculated billing quotes. This is a breaking upgrade requiring `oncue-core >= 0.4.0`; older servers are prompted to upgrade.

### Added
- **Server Version Notice**: Displays an upgrade screen when connecting to servers older than `0.4.0`.
- **Organizations Management**: Added an Organizations screen in the sidebar, account menu, and mobile settings to manage member rosters, invites, workspace assignments, audit-logged explicit admin joins, workspace adopt/detach transfers with password confirmation, organization Bots, usage summaries, and audit logs.
- **Privacy Controls, Invites & Draft Review**: Added outside-organization search visibility and direct-add confirmation preferences, incoming workspace and organization invites (accept or decline) in Inbox, outgoing invite revocation in Workspaces, and pending Bot/AI drafts in Inbox for human review or discard.
- **Scoped Bot Management & Attachment Ownership**: Supports creating and managing Personal, Workspace, and Organization Bots (with opt-in direct write for Personal Bots), viewing Bot grants and audit logs, displaying each attachment's paying owner, and transferring ownership between members or organizations.
- **Subject Billing & Quote Confirmation**: Added a personal/organization billing switcher, four-state capability gating (preserving read-only behavior on iOS), and a server-quoted confirmation dialog with acknowledgement when any quota decreases.
- **Admin Console Updates**: Displays multi-node coordination and Redis status in Overview, removes legacy fixed-tier account controls, and supports per-subject plans, seat caps, and subscription/checkout toggles.

### Changed
- **Breaking — v0.4.0 Contract Alignment**: Removed invite codes from sign-in requests, removed fixed plan-tier comparisons and client-side downgrade blocking, cleared the offline cache immediately when a session expires or is revoked (`401`), and handled invite, organization, and Bot grant real-time events.
- **Bilingual Documentation Screenshots**: Refreshed v0.4.0 desktop and mobile README screenshots with aligned English and Simplified Chinese sets (`docs/screenshots/{desktop,android}/{en,zh-CN}/`).

### Fixed
- **Week Grid Navigation Clarity**: Moved the week-reset button before the previous/next week arrows, disabled it on the current week (`This week`), switched it to `Back to this week` on offset weeks, and added relative week prefixes (`Last week`, `Next week`, etc.) beside the date range.

## [0.3.4] - 2026-12-27

Brings full desktop and mobile workflow parity with the Web workspace, adding drag-and-resize week scheduling, batch overdue rescheduling, AI draft intake and review, an in-app instance admin console, tabbed desktop settings, and expanded keyboard navigation. Compatible with `oncue-core >= 0.1.0` (`>= 0.3.0` for synced account locale preferences).

### Added
- **Week Grid Drag, Resize & Undo**: Move and resize tasks in the week grid, check conflicts before saving, and undo a move; on phones, choose a day and long-press a task to move it.
- **Smart Quick Create & Negotiation Drafts**: Show member workloads, available slots, and editable task ideas in Quick Create; support checklist changes in negotiations; optionally generate AI drafts or parse natural-language messages for review when AI is configured.
- **Batch Overdue Rescheduling**: Move overdue tasks to available slots or the flexible backlog as a group, with a skipped-item summary and undo for successful changes.
- **Instance Admin Console**: Allow instance administrators to open the admin console from their account menu, verify with step-up authentication, and manage users, site settings, registration, mail, AI models, prompts, and audit history (billing controls appear only on servers with billing enabled).
- **AI Batch Intake & Draft Review**: Review AI-extracted drafts from pasted notes, chats, or text files before importing tasks and project facts, editing assignments and times, checking source excerpts, and choosing what to keep.

### Changed
- **Mobile Feature Parity & Multi-File Attachments**: Exposed AI connections, developer settings, workspace policies, assignment changes, and negotiation details directly on phones, and enabled picking multiple attachment files across all platforms.
- **Desktop Keyboard Navigation**: Added `C` to focus the composer, `J` / `K` to navigate task cards, `Enter` to open a task, and `L` to toggle time locks.
- **Tabbed Desktop Settings & Billing Table**: Separated desktop settings into account, schedule preferences, AI connections, workspaces, developer tools, and device options, plus a billing tab and order table on billing-enabled servers.
- **Inbox, Notifications, Search & Facts**: Added assignment changes and negotiation context to the desktop inbox, in-place notification expansion, and direct search jump to a project fact in the two-column view.
- **Task Details, Timeline, Board & Visual Polish**: Surfaced assignees, locked fields, and quick reschedule/assign/unlock actions in desktop task details; refined Windows and macOS text and control weight, wide-screen workspace filters and workload counts, short timeline ranges with handoff/dependency progress, hover previews on linked facts and week blocks, and checklist/deliverable details on board cards.

## [0.3.3] - 2026-12-24

Fixes the Windows/desktop sidebar render crash, aligns desktop navigation, header bar, help modal, typography, and schedule views with the Web workspace, and hardens task detail draft protection, pagination, and offline recovery. Compatible with `oncue-core >= 0.1.0` (`>= 0.3.0` for synced account locale preferences).

### Changed
- **Desktop Workspace & Schedule Alignment**: Added an inline schedule quick-title bar, inline rescheduling menus, a wide-screen timeline time column, and a desktop task detail side panel; rebuilt the desktop header bar with a full-width command search trigger, notification bell with unread badge, bordered Help (`?`) button, and compact `MM/dd` date badge (hidden on Settings); upgraded the Help modal to the 2-tab walkthroughs & grouped keyboard shortcuts dialog with single-key desktop shortcuts (`?`, `1/2/3`, `E`, `←/→/T`); unified `13px` form/dropdown typography, hairline dividers, switches, segmented controls, and inline theme/language switches in the account menu.

### Fixed
- **Desktop Sidebar Render Crash**: Removed invalid `clipBehavior` on unselected sidebar items that caused a grey error area in Release builds hiding navigation items, workspaces, Settings, and the account menu; clicking My Schedule now resets active workspace filters.
- **Task Detail Draft Safety**: Preserved unsaved edits when remote updates arrive, submitted partial saves against the opened version, and blocked edits while saving or after task closure.
- **Team Schedules, Boards & Filters**: Separated team schedules with assignee filtering, restored flexible and conflicting items on the Status Board, and excluded pending items from the ready-only filter.
- **Notifications, Search, Offline Recovery & Layout**: Paginated unread notifications independently, ignored stale archive search responses, refreshed offline sessions upon reconnection, and fixed out-of-range date selection, missing start times, narrow headers, long display names, overlapping short week blocks, and dark-theme contrast.

## [0.3.2] - 2026-12-24

Fixes desktop system tray right-click menu actions (including Quit OnCue) not responding on Windows, macOS, and Linux, and ensures clean app shutdown without lingering background processes. Compatible with `oncue-core >= 0.1.0` (`>= 0.3.0` for synced account locale preferences).

### Fixed
- **Desktop Tray Context Menu Actions**: Bound click listeners directly to each native tray menu item so right-click menu actions (Open OnCue, Unread, My Schedule, Inbox, Settings, and Quit OnCue) fire reliably across Windows, macOS, and Linux.
- **Windows & Desktop Quit Lifecycle**: Deferred tray teardown past native menu callback delivery, stopped releasing the native window handle before `WM_CLOSE` finishes, added a fallback process exit so Windows never leaves a headless background process after quitting, and properly disposed tray menu item and icon handles.

## [0.3.1] - 2026-12-23

Aligns the in-app language switcher dropdown appearance with other settings form fields across desktop and mobile. Compatible with `oncue-core >= 0.1.0` (`>= 0.3.0` for synced account locale preferences).

### Fixed
- **Language Switcher Styling**: Aligned the language selector dropdown in Settings with the border, corner radius, and surface styling of surrounding form fields.

## [0.3.0] - 2026-12-23

Adds bilingual English and Simplified Chinese (`en` / `zh-CN`) localization via Flutter `gen-l10n` with account locale sync, localized tray/notification/foreground-sync copy, and Android deep-link routing fixes. Compatible with `oncue-core >= 0.1.0` (`>= 0.3.0` for synced account locale preferences).

### Added
- **Bilingual English & Simplified Chinese UI**:
  - Migrated the app to Flutter `gen-l10n` (`app_en.arb` and `app_zh.arb`) with an in-app language switcher (`System`, `English`, `简体中文`), `Accept-Language` request headers, and automatic sync with account locale preferences.
  - Localized desktop system tray menus/tooltips, local reminder alerts, API error messages, and Android foreground sync strings.
  - Added [Localization & Translation Guide](docs/localization.md) and narrow-screen English layout overflow tests.

### Changed
- **Release Pipeline**: Upgraded Release workflow GitHub Actions to Node.js 24 versions (including `actions/setup-java@v6` and MIT-licensed `gradle/actions/setup-gradle@v5`).

### Fixed
- **Android Deep-Link Routing**: Registered `reset-password`, `schedule`, and `settings` hosts in the Android intent filter so `oncue://` links for password recovery, schedule, and settings open directly in the app.
- **Default Site Subtitles**: Recognized all built-in English and Chinese default site subtitles so they adapt automatically when switching app languages while preserving custom subtitles.

## [0.2.1] - 2026-12-23

### Fixed
- **Safe Undo After Navigation**: Fixed a crash when tapping Undo on the task-completion banner after leaving the screen where the task was completed.
- **Workspace Switch Crashes**: Fixed dropdown crashes when switching between workspaces with different member lists in Quick Create, Handoff, Reminder Settings, and Negotiation dialogs.
- **Redirect Safety, HTTP Lifecycle & Reminder Isolation**: Rejected non-`http(s)` attachment redirect schemes (`INVALID_REDIRECT`), closed HTTP clients on disposal and server probing, cleared previous-server local reminders when switching or removing the active server, and allowed failed instant OS notifications to retry.

### Changed
- **Internal Structure & Rebuild Efficiency**: Organized bootstrap, routing, and real-time sync under `lib/app/`, split API clients by domain, extracted shared UI widgets, parallelized workspace member loading, and narrowed Riverpod selectors to avoid unnecessary rebuilds.

## [0.2.0] - 2026-12-16

### Added
- **Password Recovery & Account Preferences**: Added email forgot/reset password (`oncue://reset-password?token=...`), password change, profile editing, and schedule preferences (work hours, quiet hours, cooldown, time zone) synced with `oncue-core` `v0.2.0`.
- **Workspace & Member Management**: Added a Settings screen to create workspaces, join by invite code, rename teams, generate invites, search and add users, adjust roles, remove members, and leave workspaces.
- **Global Search & Command Bar**: Added `Ctrl+K` / `Cmd+K` search across tasks and facts with archive inclusion toggles and direct jump navigation.
- **Task Dependencies, Negotiations & Image Previews**: Added dependency editing, structured task negotiations with offline presets and impact previews, copyable task links, `Ctrl+S` / `Cmd+S` quick save, and safe raster image thumbnails with lightbox downloads.

### Changed
- **Visual & Layout Alignment**: Aligned light/dark surfaces, typography, sidebar workspace switcher with team/role badges, dismissible site announcement banners, and centered content widths with the Web app.
- **Adaptive Week Grid & Empty-Slot Creation**: Expanded week-grid hours dynamically for early/late tasks outside `08:00–22:00`, added a `1 / 3 / 7`-day mobile switcher with synchronized scrolling, and allowed clicking empty hour slots to create tasks at that time.
- **Notifications & Foreground Suppression**: Kept clicked unread notifications visible in the Unread tab, added paginated loading, suppressed duplicate OS popups while the app is visible (configurable in Settings), and updated desktop tray tooltips with sync status.
- **Confirmation Safeguards & Partial Refunds**: Added confirmation prompts before discarding unsaved edits, deleting attachments, removing servers, revoking sessions, signing out everywhere, or removing members; showed partial refund amounts in order history.

### Fixed
- Refreshed task history after removing an attachment, and added retry controls if attachment loading fails.
- Refreshed rosters and tasks transferred from pending seats after joining a workspace.
- Advanced the event stream cursor only on complete, decodable updates after reconnects.
- Preserved full precision for large integer prices and zero-decimal currencies.
- Displayed failed, expired, and refunded order states clearly without resetting the selected plan or payment channel.
- Cleaned up expired sessions on HTTP `401`, recovered missed events after transient disconnects, handled workspace removal events cleanly, and preserved custom task durations.

## [0.1.4] - 2026-12-12

### Added
- **Welcome Onboarding & Default Server Flag**: Replaced the cold-start URL form with a welcome screen supporting build-time `DEFAULT_SERVER_URL` / `DEFAULT_SERVER_NAME` one-tap setup while keeping self-hosted servers one tap away.
- **Desktop Tray Quick Menu & Menu Bar Badge**: Added quick shortcuts (open app, unread count, schedule, inbox, settings, quit) to Windows/macOS tray menus and displayed unread counts beside the macOS menu bar icon.
- **Test Notification Button**: Added a test notification trigger under notification settings to verify OS permissions immediately.

### Fixed
- **Windows Close-to-Tray & Tray Icon**: Fixed closing the main window on Windows so it minimizes to the tray instead of exiting, and bundled crisp tray icon assets for Windows and macOS.
- **Silent `--minimized` Autostart & Wake-Up**: Suppressed initial window flash on autostart with `--minimized` and restored/focused the main window when opening OS notifications, `oncue://` links, or tray shortcuts.

## [0.1.3] - 2026-12-11

### Added
- **macOS Universal Community DMG**: Added automated `OnCue-<version>-macos-universal.dmg` builds (`arm64` + `x86_64`) to the release workflow with Gatekeeper launch notes.

### Fixed
- **macOS Keychain & Autostart**: Switched unsigned macOS community builds to the legacy login Keychain so saved server tokens persist reliably, disabled App Sandbox for non-App-Store autostart, and XML-escaped LaunchAgent executable paths.
- **macOS Menu Bar & Quit Lifecycle**: Kept the app running in the menu bar when closing the main window, reopened it on Dock clicks, and ensured Quit exits cleanly.
- **Local Server Networking on Apple Platforms**: Enabled local networking (`localhost` and LAN HTTP self-hosted servers) in macOS and iOS app configs.
- **iOS Background Refresh & Locked Keychain**: Registered plugins properly for background refresh workers on the main thread and allowed token reads after first device unlock.

## [0.1.2] - 2026-12-04

### Added
- **Windows Self-Contained Portable Mode**: Isolated runtime data and caches inside `portable_data/` beside `OnCue.exe` (marked by `portable.mode`), avoiding `%APPDATA%` and startup registry writes and hiding the autostart toggle.
- **Windows Installer Optional Cleanup**: Prompted whether to remove local user data during interactive uninstall while preserving data on silent uninstall.

### Changed
- **Limit & Rate-Limit Feedback**: Added clearer dialogs with `Retry-After` hints for rate limits, upload caps, and plan storage limits, plus pre-upload checks aligned with `oncue-core` bounds.
- **Plan Safeguards & UI Copy**: Blocked lower-tier checkout while a higher-tier subscription is active, surfaced pending-order reminders near caps, and unified user-facing terminology across schedule, task detail, and project facts screens.

### Fixed
- Handled live event stream `429` connection limits with `Retry-After` backoff and a status badge instead of tight retries.
- Classified `413 PLAN_LIMIT_EXCEEDED` responses as plan-limit prompts (commercial deployments only).
- Stopped repeated attachment and history reloads when rendering unchanged task details.

## [0.1.1] - 2026-12-03

### Fixed
- **Android Release Startup Crash**: Fixed an immediate launch crash on signed release builds where R8 full mode stripped WorkManager's internal database constructor, background sync classes, and notification/launcher icon resources.
- **Credential Persistence Across Android Backups**: Disabled Android Auto Backup so restored installs do not invalidate Keystore-encrypted session tokens.

## [0.1.0] - 2026-12-03

Initial open-source release under the **Apache License 2.0**.

### Added
- **Multi-Server Onboarding & Secure Sessions**: Connect to and switch between multiple `oncue-core` (`>= 0.1.0`) servers with invite previews, email verification, session management, `oncue://` deep links, and per-server credentials stored in OS secure storage.
- **Schedule Views & Quick Create**: Timeline (live now line, weekly flexible dock, lock toggles, 5-second undo), 7-Day Week Grid (`08:00–22:00`), Status Board, and zero-LLM quick task creation with 30-unit title validation.
- **Inbox, Project Facts & Task Inspector**: Handle confirmations, conflicts, declines, negotiations, missing slots, cancellations, and cross-team rebalances; inspect and edit tasks with impact previews, 12 workflow actions, attachments, and history.
- **Real-Time Sync, Offline Cache & Local Reminders**: Reconnectable live event sync, filterable Notification Center, per-server read-only offline cache, due-soon reminders, desktop system tray/autostart, optional Android background sync, and iOS background refresh.
- **Capability-Gated Plan Views & CI**: Automatically hidden on community servers; automated Android APK (release-signed, `apksigner` verified) and Windows x64 installer/portable builds, plus GitHub Actions CI (`flutter analyze`, `flutter test`).

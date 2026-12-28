# OnCue Flutter Client Architecture (`oncue-client`)

> **Version**: `0.4.2+15` (`io.github.u4e0a.oncue`)  
> **Backend Compatibility**: [`oncue-core`](https://github.com/u4E0A/oncue-core) `>= 0.4.0` — OpenAPI v1 (`/api/v1/*`), SSE event stream (`/api/v1/me/events`), RFC 7807 `application/problem+json`. Servers `< 0.4.0` are redirected to `/upgrade-required`.

---

## 1. Current Capabilities & Roadmap

### Current (`main`)

- **Foundation & Localization**:
  - Cross-platform Flutter shell for Android, iOS, Windows, and macOS with Light/Dark/System themes aligned to the Web Slate + `#0E7490` palette (`CueMark`, tabular numerals).
  - Bilingual English and Simplified Chinese UI via Flutter `gen-l10n` (`lib/l10n/`), in-app language switching, `Accept-Language` request headers, and `serverLocaleHintProvider` syncing in `system` mode.
  - Typed Freezed + `json_serializable` DTOs, modular Dio API mixins, slash-preserving `scope_id` path encoding, and a custom SSE client with `Last-Event-ID`, `: ping` keepalives, and `429 Retry-After` backoff.
  - Per-instance encrypted token storage (`FlutterSecureStorage`), Drift SQLite offline read-only cache, Windows self-contained portable mode (`portable.mode` + `portable_data/`), and responsive `GoRouter` navigation with Riverpod `.select(...)` narrowing.
- **Core Workflows**:
  - Welcome onboarding (supporting optional build-time `DEFAULT_SERVER_URL` / `DEFAULT_SERVER_NAME`), multi-server probing, auth, invitation preview (link invites via `oncue://invite` / `https://.../?invite=`, persisted per instance in `pendingInviteCodeProvider`, with post-auth explicit confirmation dialog in `AppShell` and bound link invites shown in Inbox with `shadowTaskCount`; registration binds invites without auto-joining), email verification, and self-service password reset (`oncue://reset-password?token=...`).
  - My Schedule (Timeline, adaptive 7-Day Week Grid with `1 / 3 / 7`-day mobile view and empty-slot quick add, Status Board, zero-LLM Quick Create), Global Search & Command Bar (`Ctrl+K` / `Cmd+K`), Organizations management (rosters, invites, workspace assignments, audit-logged admin joins, adopt/detach transfers with password confirmation, organization Bots, usage, audits), outside-organization privacy preferences, and Workspace & Member management.
  - Pending Inbox (confirmations, conflicts, declines/negotiations, cancellations, missing info requests, cross-team rebalances, incoming workspace/organization invites, and pending Bot/AI drafts), Project Facts, Notification Center, and Settings.
  - AI batch import accepts pasted text and documents parsed by the current server. The client displays the server's staging, review or planning drafts and sends only approved tasks and facts to the resume endpoint. If the response is lost, the client checks the run status before offering another submission.
  - Online instance administrators can open the console from their account when the server enables it. The console owns a separate, in-memory step-up session. Expiration locks the console and preserves edits. Leaving the console clears the token and requests revocation.
  - Task Detail Inspector with inline editing, live `ripple-preview`, dependency management, structured task negotiations with deterministic presets, 12 permission-gated actions, 5-second `undo_complete`, linked fact confirmation, attachments (pre-validation, safe image lightbox previews, redirect-safe downloads, delete), and history.
- **Sync, Reminders & Capability-Gated Billing**:
  - Complete-frame-only `Last-Event-ID` persistence, lifecycle/connectivity unread catch-up, foreground OS notification suppression (configurable in Settings), test-notification trigger, and automatic reminder cancellation on completion, cancellation, sign-out, or server switch/removal.
  - Desktop system tray with unread menu shortcuts, macOS menu bar badge, silent `--minimized` autostart (hidden in Windows Portable mode), opt-in Android `OnCueSyncForegroundService` + WorkManager catch-up (R8 keep rules + `allowBackup="false"`), iOS `BGAppRefreshTask`, and pluggable `PushTransport`.
  - Structured limit/rate-limit dialogs (`413`/`429`) and capability-gated `/api/v1/billing/*` views with four-state commercial gating (`billing_enabled`, `subscription_management`, `checkout_enabled`, `quota_enforcement_enabled`), personal/organization subject switcher (auto-resetting ineligible org subjects to personal and keeping the switcher plus personal fallback button visible during loading/error states), server-driven `POST /api/v1/billing/quote` confirmation dialog with quota-decrease acknowledgement, pending-order notices, partial refund display, admin net revenue / active subscriptions reporting, `stream.resync_required` full capabilities + conditional billing resync (zero billing requests in community mode), and `ENABLE_IN_APP_EXTERNAL_CHECKOUT` store compliance flag.

### Schedule and workflow parity

- The week grid shows the flexible backlog, snaps moves and resizes to 15-minute increments, and debounces ripple previews. A drop checks the proposed time again. Undo uses the version returned by the write. Batch moves use server-provided slots and skip conflicting tasks.
- Quick Create and negotiations request deterministic suggestions first. AI actions and natural-language parsing fill editable drafts only when requested. Extraction and negotiation use their respective model capabilities.
- [Web and native client comparison (Chinese)](web-client-parity.zh-CN.md) covers the interaction differences, display constraints and verification scenarios.

### Planned

- External calendar sync.
- Signed App Store / Google Play distribution, Apple notarization for macOS DMGs, and Windows Authenticode code signing (automated GitHub Releases builds already ship in `.github/workflows/release.yml`).

---

## 2. Module & Directory Architecture

```text
lib/
├── main.dart                        # Startup: Prefs, Reminders, DesktopTray, DeepLinks & BG entrypoint
├── app/                             # Composition root (`main.dart -> app -> features -> core`)
│   ├── app.dart                     # OnCueApp (lifecycle, theme, locale, MaterialApp.router)
│   ├── app_router.dart              # GoRouter with auth, instance, version-gate & billing_enabled guards
│   ├── bootstrap.dart               # Provider overrides, deep-link dispatcher & window wake-up
│   └── realtime_coordinator.dart    # Lifecycle/connectivity catch-up, SSE live sync & reconnect handling
├── l10n/                            # Flutter gen-l10n ARB catalogs (`app_en.arb`, `app_zh.arb`) & generated code
├── core/
│   ├── config/
│   │   ├── app_build_flags.dart     # DEFAULT_SERVER_URL, DEFAULT_SERVER_NAME, ENABLE_IN_APP_EXTERNAL_CHECKOUT & `oncue://`
│   │   ├── scope_path.dart          # encodeScopeIdPath() preserving `/` in `personal/{user_id}`
│   │   ├── server_instance.dart     # ServerInstance model + normalizeServerUrl()
│   │   └── version_gate.dart        # Minimum oncue-core >= 0.4.0 compatibility check
│   ├── l10n/
│   │   ├── app_locale.dart          # AppLocalePreference, BCP-47/intl mapping, endonyms & non-Widget lookup
│   │   ├── api_problem_localizer.dart # Maps ApiProblemException code + meta to AppLocalizations
│   │   └── l10n_x.dart              # BuildContext.l10n convenience extension
│   ├── models/                      # Freezed + json_serializable DTOs (incl. organization_models.dart)
│   ├── network/
│   │   ├── admin_session.dart       # Route-scoped step-up, expiry and logout
│   │   ├── api/                     # Modular OnCueApiClient mixins (auth, scopes, organizations, tasks, notifications, billing)
│   │   ├── api_problem.dart         # Language-neutral RFC 7807 parser, Retry-After hints & error codes
│   │   ├── oncue_http_client.dart   # Dio wrapper: Bearer auth, Accept-Language, If-Match, Idempotency-Key, safe redirects
│   │   ├── oncue_api_client.dart    # Typed REST facade combining domain API mixins
│   │   └── sse_client.dart          # SseFrameParser, Accept-Language, Last-Event-ID, 401 stop & 429 backoff
│   ├── notifications/
│   │   └── local_reminder_service.dart # Exact/inexact reminders, instant alerts, retries & test notification
│   ├── platform/
│   │   └── background_keepalive_service.dart # Desktop Tray (with locale updates), Android FG/WorkManager & iOS BGAppRefresh
│   ├── providers/
│   │   └── core_providers.dart      # Riverpod DI (`NotifierProvider`s) + `serverLocaleHintProvider`
│   ├── push/
│   │   └── push_transport.dart      # Pluggable PushTransport interface + LocalOnlyPushTransport default
│   ├── realtime/
│   │   └── background_catchup.dart  # Shared unread catch-up & background isolate entrypoint
│   ├── routing/
│   │   └── deep_link_handler.dart   # `oncue://` URI listener via app_links
│   ├── storage/
│   │   ├── app_database.dart        # Drift SQLite instance-isolated offline cache with corrupt-JSON resilience
│   │   ├── instance_registry_store.dart # Servers, Last-Event-ID, ThemeMode, locale, foreground suppression & keep-alive
│   │   ├── portable_storage.dart    # Windows portable mode (`portable.mode` + `portable_data/`) resolver
│   │   └── secure_token_store.dart  # Per-instance Bearer tokens via FlutterSecureStorage
│   ├── theme/
│   │   ├── cue_mark.dart            # CustomPainter brand glyph
│   │   ├── oncue_theme.dart         # OnCueTokens, Light/Dark Slate + #0E7490 palette & tabular numerals
│   │   └── task_state_meta.dart     # TaskStateMeta & TaskTimingVisual UI status mappings
│   ├── utils/
│   │   ├── date_utils.dart          # Grouping, week grid, lane clustering & locale-aware HH:mm formatters
│   │   ├── formatters.dart          # Byte formatting, localized `pending_diff` & string helpers
│   │   ├── task_rules.dart          # Acceptance eligibility, timing status & domain extensions
│   │   └── text_width.dart          # Pure-Dart 30-visual-unit CJK/ASCII title width validation
│   └── widgets/                     # Reusable atoms (`OnCueBadge`, `OnCueBanner`, `OnCueSectionCard`, `LanguageSwitcher`, `oncue_dialogs`, `oncue_feedback_cards`, `HardLockStripeOverlay`)
└── features/
    ├── admin/                       # Instance console, audit and optional billing management
    ├── ingest/                      # Document input, source-linked review and approval
    ├── auth/                        # AuthController (generation-guarded), UpgradeRequiredScreen & Login/Register/Reset/Verify views
    ├── billing/                     # Capability-gated BillingScreen, subject switcher, server quote confirmation, cached SVG QR painter, polling & plan cards
    ├── facts/                       # CanonicalFact search, create & edit dialogs
    ├── inbox/                       # Confirmations, conflicts, declines/negotiations, rebalances, slots, invites & pending drafts
    ├── instances/                   # Welcome onboarding, server URL probe & instance switcher
    ├── notifications/               # Notification Center filters, pagination, mark read & deep-link navigation
    ├── organizations/               # OrganizationsScreen & single-shot password confirmation dialog
    ├── schedule/                    # Timeline, adaptive 7-Day Week Grid, Status Board, Quick Create sheet
    ├── search/                      # Global search & command dialog (`Ctrl+K` / `Cmd+K`)
    ├── settings/                    # Workspace management, Account/Security, Reminders, Billing entry, Sessions, Push & Sync
    ├── shell/                       # Modular AppShell (`DesktopSidebar`, `DesktopShellHeader`, `AccountMenuButton`)
    ├── task_detail/                 # Inspector: header, diff, checklist, dependencies, schedule, negotiations, attachments, history
    └── workspace/                   # `CachedData<T>` state, shared collaboration widgets & API error feedback
```

---

## 3. OnCue Backend Protocol Matrix

| Requirement | Implementation | Source |
| ----------- | -------------- | ------ |
| **Multi-Server Discovery** | Probes `GET /api/v1/capabilities`; gates servers `< 0.4.0` to `/upgrade-required`; reads `initialized`, `registration_mode`, `email_verification_required`, `smtp_configured`, `server_version`, `coordination_mode`, `site`, `i18n`, `blob_backend`, `max_attachment_bytes`, `max_attachments_per_task`, `limits`, `features`, `commercial`. | `lib/core/config/server_instance.dart`, `lib/core/config/version_gate.dart`, `lib/features/instances/instance_setup_screen.dart` |
| **Locale Negotiation** | Sends `Accept-Language` on REST and SSE requests; `serverLocaleHintProvider` lets `user.preferences.locale` guide `system` mode before falling back to OS locales or `en`. | `lib/core/l10n/app_locale.dart`, `lib/core/providers/core_providers.dart` |
| **Bearer Auth & Secure Storage** | Sends `Authorization: Bearer <token>`; isolates tokens per `instanceId` in `FlutterSecureStorage` (macOS legacy login Keychain `usesDataProtectionKeychain: false`, iOS `first_unlock_this_device`, Android Keystore with `allowBackup="false"`, Windows Credential Manager); enables ATS `NSAllowsLocalNetworking` on Apple platforms. | `lib/core/storage/secure_token_store.dart`, `macos/Runner/Info.plist`, `ios/Runner/Info.plist`, `lib/features/settings/session_settings_card.dart` |
| **Slash-Preserving `{scope_id:path}`** | `encodeScopeIdPath("personal/u_123")` encodes segments while keeping `/`. | `lib/core/config/scope_path.dart` |
| **RFC 7807 Errors & Limits** | Parses `application/problem+json` + `Retry-After` headers; localizes `VERSION_CONFLICT`, `HARD_LOCK_CONFLICT`, `RATE_LIMITED` (`429`), `INPUT_TOO_LARGE` / `REQUEST_TOO_LARGE` / `PARSER_FILE_TOO_LARGE` / `ATTACHMENT_TOO_LARGE` (`413`), `PLAN_LIMIT_EXCEEDED`, `AI_QUOTA_EXCEEDED`, `BOT_SELF_APPROVAL_DENIED`, `COORDINATION_UNAVAILABLE`, `PASSWORD_CONFIRMATION_REQUIRED`, `PERSONAL_SCOPE_IMMUTABLE`, `QUOTE_*` / `QUOTA_DECREASE_ACK_REQUIRED` / `EXTERNAL_SUBSCRIPTION_ACTIVE`, `EMAIL_NOT_VERIFIED`, `IDEMPOTENCY_CONFLICT`, and `INVALID_REDIRECT`. | `lib/core/network/api_problem.dart`, `lib/core/l10n/api_problem_localizer.dart`, `lib/core/widgets/api_error_dialog.dart` |
| **Concurrency & Idempotency** | Sends `If-Match: "v{version}"` on task/fact mutations and generates UUID v4 `Idempotency-Key` headers. | `lib/core/network/oncue_http_client.dart` |
| **Real-Time SSE Sync** | Subscribes to `GET /api/v1/me/events` with `Last-Event-ID` + `?after_event_id=`, handles invite, organization, and Bot grant events (`invite.created`, `invite.updated`, `organization.updated`, `organization.member_removed`, `bot.grant_updated`), advances cursors only on complete decoded frames, skips 15s `: ping`, clears Drift cache and stops cleanly on `401`, and applies `429 Retry-After` backoff. | `lib/core/network/sse_client.dart`, `lib/app/realtime_coordinator.dart` |
| **Redirect-Safe Downloads** | Rejects non-`http(s)` redirect schemes (`INVALID_REDIRECT`) and follows `301/302/303/307/308` redirects with a bare Dio client **without** forwarding `Authorization`. Raster inline previews use `?inline=true`. | `lib/core/network/oncue_http_client.dart`, `lib/features/task_detail/task_attachments_section.dart` |
| **Zero-Mock Production Policy** | `lib/` contains zero mock data or stubbed endpoints; all test doubles live under `test/`. | `lib/` vs `test/` |

---

## 4. Drift SQLite Offline Read-Only Cache & Local Reminders

- **Instance Isolation**: Every Drift table (`cached_capabilities`, `cached_scopes`, `cached_scope_members`, `cached_tasks`, `cached_facts`, `cached_inbox`, `cached_notifications`) keys rows by `instance_id` so switching servers or signing out leaves no cross-server residue.
- **Read-Only Fallback**: Views wrap data in `CachedData<T>(data, isFromOfflineCache, cachedAt)`. When network calls fail, cached snapshots render with an offline read-only banner while mutating actions stay disabled.
- **Due Reminders & Cross-Engine Notification Sync**: `LocalReminderService` assigns deterministic 31-bit notification IDs to upcoming `EXACT` tasks in `READY` or `PENDING_CONFIRM` (skipping `WAITING`, `CONFLICT`, `DONE`, `CANCELLED_NOTICE`, `FLEXIBLE`, and `TBD`) using `dueAt - preferences.dueSoonMinutes`, defers alerts past `quiet_start_min..quiet_end_min` in the user's configured IANA `timezone` (independent of device timezone, handling midnight rollover and DST; skipping if deferred past `dueAt`), persists per-task `(dueAt, fireAt, isImmediate)` records distinguishing triggered vs pending reminders so refreshes inside the due-soon window do not re-trigger `now + 5s` repeats while rescheduling or preference changes re-arm alerts, and cancels stale IDs on task completion, cancellation, sign-out, or active-instance change (`upsertAndActivate`, `selectInstance`, or removing the active instance; removing a non-active instance clears only that instance's sync state without bumping `session_epoch`). Cross-engine notification delivery claims, alias-aware deduplication (including `due_soon:<taskId>:<dueAtUtcSec>` shared with local scheduled reminders), `blocked_instances` logout/unauthorized gating, startup active-instance reconciliation (`reconcileActiveInstance`), seen-ID merging, and session epochs persist in a dedicated SQLite WAL store (`oncue_notification_sync.sqlite`, `NotificationSyncStore`) shared by the foreground UI engine and headless background catch-up engines (Android WorkManager / iOS `BGAppRefreshTask`). Headless background runs fail closed when the shared SQLite store is unavailable without discarding legacy `SharedPreferences` backups, foreground catch-up matches SSE foreground suppression rules, and delayed responses or failed sends remain safe against stale popups and duplicates.

---

## 5. Visual Design Tokens (Aligned with `oncue-core` Web `index.css`)

- **Light Palette**: Canvas `#F8FAFC`, Sidebar `#F1F5F9`, Surface `#FFFFFF`, Subtle `#F4F7FA`, Hairline `#E2E8F0`, Ink `#0F172A` / `#475569` / `#64748B`, Brand `#0E7490`, Confirm `#3B5BDB`, Ready `#157347`, Warn `#B45309`, Personal `#7C3AED`, Danger `#BE123C`.
- **Dark Palette**: Canvas `#0B1120`, Sidebar `#0F172A`, Surface `#111827`, Hairline `#1E293B` (strong `#334155`), Brand `#22D3EE`.
- **Typography**: `FontFeature.tabularFigures()` for timestamps, durations, counts, and width indicators (`0–30`).

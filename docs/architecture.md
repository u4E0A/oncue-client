# OnCue Flutter Client Architecture (`oncue-client`)

> **Version**: `0.1.0+1` (`io.github.u4e0a.oncue`)  
> **Backend Compatibility**: [`oncue-core`](https://github.com/u4E0A/oncue-core) `>= 0.1.0` — OpenAPI v1 (`/api/v1/*`), SSE event stream (`/api/v1/me/events`), RFC 7807 `application/problem+json`.

---

## 1. Current Capabilities & Roadmap

### Current (`v0.1.0+1`)

- **Foundation**: Cross-platform Flutter shell (`Android`, `iOS`, `Windows`, `macOS`), Light/Dark Slate + `#0E7490` palette (`CueMark`, tabular numerals), Freezed + `json_serializable` DTOs, Dio client (`Bearer`, `If-Match`, `Idempotency-Key`, S3-redirect-safe downloads), slash-preserving `scope_id` path encoding, custom SSE parser (`Last-Event-ID`, `: ping`), `FlutterSecureStorage` token store, Drift SQLite per-instance offline cache, `flutter_local_notifications`, responsive `GoRouter` shell.
- **Core Workflows**: Multi-server probing (`GET /api/v1/capabilities`), auth & invitation preview (`GET /api/v1/invites/{code}`), email verification, My Schedule (Timeline, 7-Day Week Grid, Status Board, Quick Create), Pending Inbox (confirmations, conflicts, declines/negotiations, cancellations, missing slot requests, cross-team rebalances), Task Detail Inspector (inline editing, live `ripple-preview`, 12 permission-gated task actions, 5s `undo_complete`, linked fact confirmation, attachments upload/preview/download/delete, audit history), Canonical Facts, Notification Center, and Settings.
- **Push, Background Sync & Capability-Gated Billing**: Persisted `Last-Event-ID` + app-resume/connectivity unread catch-up, notification dedupe & deep-link routing, exact/inexact Android alarms with automatic cancellation, desktop tray + autostart, opt-in Android `OnCueSyncForegroundService` (`dataSync`) + WorkManager `OnCueCatchupWorker`, iOS `BGAppRefreshTask` (`io.github.u4e0a.oncue.refresh`), `PushTransport` interface, and capability-gated `/api/v1/billing/*` views with `ENABLE_IN_APP_EXTERNAL_CHECKOUT` store compliance flag.

### Planned (`v0.2+`)

- Week-grid drag-and-drop move/resize with debounced ripple preview.
- Natural-language task negotiation (`POST /api/v1/tasks/{id}/negotiations/parse`) and two-tier assignment/negotiation recommendations.
- AI Ingest & Planner draft review (`POST /api/v1/scopes/{id}/ingest` -> `/runs/{id}/resume`), BYOK LLM config, `.ics` / external calendar sync, and signed store/CI release pipelines.

---

## 2. Module & Directory Architecture

```text
lib/
├── app.dart                         # ProviderScope + WidgetsBindingObserver lifecycle + MaterialApp.router
├── main.dart                        # Startup: Prefs, Reminders, DesktopTray, DeepLinks & BG entrypoint
├── core/
│   ├── config/
│   │   ├── app_build_flags.dart     # ENABLE_IN_APP_EXTERNAL_CHECKOUT & `oncue://` deep-link constants
│   │   ├── scope_path.dart          # encodeScopeIdPath() preserving `/` in `personal/{user_id}`
│   │   └── server_instance.dart     # ServerInstance model + normalizeServerUrl()
│   ├── models/                      # Freezed + json_serializable DTOs
│   ├── network/
│   │   ├── api_problem.dart         # RFC 7807 parser, friendly Chinese error mapping & quota codes
│   │   ├── oncue_http_client.dart   # Dio wrapper: Bearer auth, If-Match, Idempotency-Key, S3-safe 302
│   │   ├── oncue_api_client.dart    # Typed REST client covering /api/v1/* & /api/v1/billing/*
│   │   └── sse_client.dart          # SseFrameParser + persisted Last-Event-ID + reconnectNow()
│   ├── notifications/
│   │   └── local_reminder_service.dart # Exact/inexact reminders, instant alerts & task cancellation
│   ├── platform/
│   │   └── background_keepalive_service.dart # Desktop Tray, Android Foreground/WorkManager & iOS BGAppRefresh
│   ├── providers/
│   │   └── core_providers.dart      # Riverpod DI for stores, DB, HTTP, SSE, tray, connectivity, deep links
│   ├── push/
│   │   └── push_transport.dart      # Pluggable PushTransport interface + LocalOnlyPushTransport default
│   ├── realtime/
│   │   ├── background_catchup.dart  # Shared unread catch-up & background isolate entrypoint
│   │   └── realtime_coordinator.dart # Lifecycle/connectivity catch-up & SSE live sync
│   ├── routing/
│   │   ├── app_router.dart          # GoRouter with auth, instance & billing_enabled guards
│   │   └── deep_link_handler.dart   # `oncue://` URI listener via app_links
│   ├── storage/
│   │   ├── app_database.dart        # Drift SQLite instance-isolated offline read-only cache
│   │   ├── instance_registry_store.dart # Multi-server list, Last-Event-ID, seen notifs & keep-alive prefs
│   │   └── secure_token_store.dart  # Per-instance Bearer tokens via FlutterSecureStorage
│   ├── theme/
│   │   ├── cue_mark.dart            # CustomPainter brand glyph
│   │   └── oncue_theme.dart         # Light/Dark Slate + #0E7490 palette & tabular numerals
│   └── utils/
│       ├── date_utils.dart          # Grouping, week grid, lane clustering & timing helpers
│       └── text_width.dart          # 30-visual-unit CJK/ASCII title width validation
└── features/
    ├── auth/                        # AuthController + Login/Register/Invite/Verify screen
    ├── billing/                     # Capability-gated BillingScreen, SVG QR painter, polling & quota dialog
    ├── facts/                       # CanonicalFact search, create & update screens
    ├── inbox/                       # Confirmations, conflicts, declines/negotiations, rebalances, slots
    ├── instances/                   # Server URL probe (/api/v1/capabilities) & multi-server switcher
    ├── notifications/               # Notification Center filters, mark read & deep-link navigation
    ├── schedule/                    # Timeline, 7-Day Week Grid, Status Board, Quick Create sheet
    ├── settings/                    # Billing entry (gated), push & sync controls, sessions, prefs, theme
    ├── shell/                       # Responsive AppShell (<720dp bottom nav / >=720dp rail sidebar)
    ├── task_detail/                 # Inspector: inline edits, 12 actions, ripple, attachments, facts
    └── workspace/                   # CachedData<T> state, SSE invalidation & friendly error handling
```

---

## 3. OnCue Backend Protocol Matrix

| Requirement | Implementation | Source |
| ----------- | -------------- | ------ |
| **Multi-Server Discovery** | Probes `GET /api/v1/capabilities`; reads `initialized`, `registration_mode`, `email_verification_required`, `site`, `blob_backend`, `max_attachment_bytes`, `commercial`. | `lib/core/config/server_instance.dart`, `lib/features/instances/instance_setup_screen.dart` |
| **Bearer Auth & Secure Storage** | Sends `Authorization: Bearer <token>`; isolates tokens per `instanceId` in `FlutterSecureStorage` (Apple Keychain / Android Keystore / Windows Credential Manager). Supports session list & revocation. | `lib/core/storage/secure_token_store.dart`, `lib/features/settings/settings_screen.dart` |
| **Slash-Preserving `{scope_id:path}`** | `encodeScopeIdPath("personal/u_123")` encodes path segments while keeping `/`. | `lib/core/config/scope_path.dart` |
| **RFC 7807 Error Parsing** | Parses `application/problem+json` and maps codes (`VERSION_CONFLICT`, `HARD_LOCK_CONFLICT`, `ATTACHMENT_TOO_LARGE`, `LLM_NOT_CONFIGURED`, `EMAIL_NOT_VERIFIED`, `IDEMPOTENCY_CONFLICT`, quota/billing codes). | `lib/core/network/api_problem.dart` |
| **Concurrency & Idempotency** | Sends `If-Match: "v{version}"` on task/fact mutations and generates UUID v4 `Idempotency-Key` headers. | `lib/core/network/oncue_http_client.dart` |
| **Real-Time SSE Sync** | Subscribes to `GET /api/v1/me/events` with `Last-Event-ID` + `?after_event_id=`, skips 15s `: ping` keepalives, reconnects with exponential backoff (`800ms` -> `12s`). | `lib/core/network/sse_client.dart`, `lib/features/workspace/workspace_providers.dart` |
| **S3-Redirect-Safe Downloads** | Follows 301/302/303/307/308 redirects with a bare Dio client **without** forwarding `Authorization`. Raster inline previews use `?inline=true`. | `lib/core/network/oncue_http_client.dart`, `lib/features/task_detail/task_detail_screen.dart` |
| **Zero-Mock Production Policy** | `lib/` contains zero mock data or stubbed endpoints; all test doubles live under `test/`. | `lib/` vs `test/` |

---

## 4. Drift SQLite Offline Read-Only Cache & Local Reminders

- **Instance Isolation**: Every Drift table (`cached_capabilities`, `cached_scopes`, `cached_scope_members`, `cached_tasks`, `cached_facts`, `cached_inbox`, `cached_notifications`) keys rows by `instance_id` so switching servers or signing out leaves no cross-server residue.
- **Read-Only Fallback**: Views wrap data in `CachedData<T>(data, isFromOfflineCache, cachedAt)`. When network calls fail, cached snapshots render with an offline read-only banner while mutating actions stay disabled.
- **Due Reminders**: `LocalReminderService` assigns deterministic 31-bit notification IDs to upcoming `EXACT` tasks using `dueAt - preferences.dueSoonMinutes` and cancels stale IDs when tasks complete, cancel, or sign out.

---

## 5. Visual Design Tokens (Aligned with `oncue-core` Web `index.css`)

- **Light Palette**: Canvas `#F8FAFC`, Sidebar `#F1F5F9`, Surface `#FFFFFF`, Subtle `#F4F7FA`, Hairline `#E2E8F0`, Ink `#0F172A` / `#475569` / `#64748B`, Brand `#0E7490`, Confirm `#3B5BDB`, Ready `#157347`, Warn `#B45309`, Personal `#7C3AED`, Danger `#BE123C`.
- **Dark Palette**: Canvas `#0B1120`, Sidebar `#0F172A`, Surface `#162033`, Subtle `#1E293B`, Hairline `#334155`, Brand `#22D3EE`.
- **Typography**: `FontFeature.tabularFigures()` for timestamps, durations, counts, and width indicators (`0–30`).

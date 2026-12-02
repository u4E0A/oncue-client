# OnCue Flutter Client Architecture (`oncue-client`)

> **Backend Compatibility Baseline**: `oncue-core` (`main @ 85cdffd`) — OpenAPI v1 (`/api/v1/*`), SSE domain stream (`/api/v1/me/events`), RFC 7807 `application/problem+json`.

---

## 1. Phased Delivery Roadmap

| Phase | Scope & Deliverables | Status |
| ----- | -------------------- | ------ |
| **Phase 0: Foundation** | Independent Git repo, isolated `.pub-cache` / `.gradle-home`, Light/Dark Slate + `#0E7490` design tokens (`CueMark`, tabular numerals), Freezed + `json_serializable` DTOs, Dio client with RFC 7807 + `If-Match` + `Idempotency-Key` + S3-redirect-safe download, slash-preserving `scope_id` encoder, custom SSE parser (`Last-Event-ID`, `: ping`), `FlutterSecureStorage` per-instance tokens, Drift SQLite instance-scoped offline cache, `flutter_local_notifications` due reminders, responsive GoRouter shell. | **Implemented** |
| **Phase 1: Core Closed-Loop MVP** | Multi-instance discovery (`GET /api/v1/capabilities`), Login / Register / Invite preview (`GET /api/v1/invites/{code}`) / Email verification, My Schedule (Timeline + 7-Day Week View + Status Board) + Deterministic Quick Create, Pending Inbox (negotiations, direct declines, conflicts, pending confirm, cancelled notices, slot requests, cross-team rebalances), Task Detail Inspector (12 FSM actions, `task.permissions` gating, 5s `undo_complete` SnackBar, live ripple preview, linked fact semantic ack, binary attachments upload/preview/download/delete, audit trail), CanonicalFacts (`value_only` silent propagation vs `semantic_definition` change alerts), Notification Center, Settings (sessions, preferences, `due_soon_minutes`, theme, server switcher), unit/Drift/SSE/widget test suite. | **Implemented** |
| **Phase 2: Advanced Collaboration & AI** | Week-grid drag-and-drop move/resize with debounced ripple preview, natural-language task bargaining dialog (`/tasks/{id}/negotiations/parse`) + two-tier recommendations (`/scopes/{id}/suggestions`, `/tasks/{id}/negotiations/suggestions`, and on-demand `/ai`), AI Ingest & Planner draft review (`/scopes/{id}/ingest` -> `/runs/{id}/resume` + `/parsers/upload`), BYOK LLM configuration (`/me/llm-config*`), `.ics` subscription & external calendar sync (`/me/calendar.ics`, `/me/external-blocks/sync`), workspace governance & member/shadow invite management. | Planned |
| **Phase 3: Release Hardening & CI** | iOS / macOS CI signing builds, Windows desktop packaging, deep links (`/?invite=`, `/verify-email`), accessibility & performance profiling. | Planned |

---

## 2. Module & Directory Architecture

```text
lib/
├── app.dart                         # ProviderScope + MaterialApp.router + OnCue Light/Dark themes
├── main.dart                        # Entrypoint initializing SharedPreferences, TimeZone & Reminders
├── core/
│   ├── config/
│   │   ├── scope_path.dart          # encodeScopeIdPath() preserving `/` in `personal/{user_id}`
│   │   └── server_instance.dart     # ServerInstance model + normalizeServerUrl()
│   ├── models/                      # Freezed + json_serializable DTOs matching schemas.py & types.ts
│   ├── network/
│   │   ├── api_problem.dart         # RFC 7807 application/problem+json parser & localized messages
│   │   ├── oncue_http_client.dart   # Dio wrapper: Bearer auth, If-Match, Idempotency-Key, S3-safe 302
│   │   ├── oncue_api_client.dart    # Typed REST client covering OnCue /api/v1/*
│   │   └── sse_client.dart          # SseFrameParser + reconnectable /api/v1/me/events stream
│   ├── notifications/
│   │   └── local_reminder_service.dart # Pure schedule planner + flutter_local_notifications sync
│   ├── providers/
│   │   └── core_providers.dart      # Riverpod 2.x DI for stores, DB, HTTP, SSE, theme, registry
│   ├── routing/
│   │   └── app_router.dart          # GoRouter with auth/instance guards & shell branches
│   ├── storage/
│   │   ├── app_database.dart        # Drift SQLite instance-scoped offline read-only cache
│   │   ├── instance_registry_store.dart # Multi-instance list, active ID & ThemeMode persistence
│   │   └── secure_token_store.dart  # Per-instance Bearer session tokens via FlutterSecureStorage
│   ├── theme/
│   │   ├── cue_mark.dart            # CustomPainter brand glyph matching Web CueMark.tsx
│   │   └── oncue_theme.dart         # Light/Dark Slate + #0E7490 ColorExtension & tabular numerals
│   └── utils/
│       ├── date_utils.dart          # Grouping, week grid, lane clustering & timing status helpers
│       └── text_width.dart          # 30-visual-unit CJK/ASCII title width rule
└── features/
    ├── auth/                        # AuthController + Login/Register/Invite/Verify screen
    ├── facts/                       # CanonicalFact search, create, value_only/semantic_definition edit
    ├── inbox/                       # Pending confirm, conflicts, declines/negotiations, rebalances, slots
    ├── instances/                   # Server URL probe (/api/v1/capabilities) & multi-instance switcher
    ├── notifications/               # Notification Center filters, mark read & deep-link navigation
    ├── schedule/                    # Timeline, 7-day Week Grid, Status Board, Quick Create sheet
    ├── settings/                    # Profile/sessions, work/reminder preferences, theme, server switch
    ├── shell/                       # Responsive AppShell (<720dp bottom nav / >=720dp rail sidebar)
    ├── task_detail/                 # Inspector: inline edits, 12 FSM actions, ripple, attachments, facts
    └── workspace/                   # CachedData<T> Riverpod state + SSE live invalidation
```

---

## 3. OnCue Backend Protocol Compliance Matrix

| Requirement | Implementation | Source |
| ----------- | -------------- | ------ |
| **Multi-Instance Discovery** | Probing `GET /api/v1/capabilities` before saving; reads `initialized`, `registration_mode`, `email_verification_required`, `site`, `blob_backend`, `max_attachment_bytes`, `llm_configured`, `commercial`. | `lib/core/config/server_instance.dart`, `lib/features/instances/instance_setup_screen.dart` |
| **Bearer Auth & Secure Storage** | Sends `Authorization: Bearer <session_token>` on all protected calls; stores tokens per `instanceId` in `FlutterSecureStorage` (Keychain / Android Keystore / Windows Credential Manager / Secret Service). Supports active session list & revocation. | `lib/core/storage/secure_token_store.dart`, `lib/features/settings/settings_screen.dart` |
| **Slash-Preserving `{scope_id:path}`** | `encodeScopeIdPath("personal/u_123")` encodes each path segment individually and preserves `/` so FastAPI `{scope_id:path}` matches Web `encodeURI`. | `lib/core/config/scope_path.dart` |
| **RFC 7807 Error Parsing** | Parses `application/problem+json` (`status`, `code`, `title`, `detail`, `instance`, `request_id`, `meta`) and maps `VERSION_CONFLICT`, `HARD_LOCK_CONFLICT`, `ATTACHMENT_TOO_LARGE`, `LLM_NOT_CONFIGURED`, `EMAIL_NOT_VERIFIED`, `IDEMPOTENCY_CONFLICT` to clear UI feedback. | `lib/core/network/api_problem.dart` |
| **Optimistic Concurrency & Idempotency** | Sends `If-Match: "v{version}"` on `PATCH /tasks/{id}`, `POST /tasks/{id}/actions`, and `PATCH /facts/{id}`; supports auto-generated UUID v4 `Idempotency-Key` headers on mutating requests. | `lib/core/network/oncue_http_client.dart` |
| **Real-Time SSE Sync** | Subscribes to `GET /api/v1/me/events` with `Authorization: Bearer`, `Last-Event-ID` + `?after_event_id=`, ignores 15s `: ping` keepalive comments, parses arbitrary event types dynamically, reconnects with exponential backoff (`800ms` -> `12s`). | `lib/core/network/sse_client.dart`, `lib/features/workspace/workspace_providers.dart` |
| **S3-Redirect-Safe Attachment Download** | Resolves relative `download_url` against active `baseUrl`; intercepts 301/302/303/307/308 redirects and fetches presigned URLs using a separate bare Dio instance **without** `Authorization` header. Inline preview uses `?inline=true` only for raster images (`png`/`jpeg`/`webp`/`gif`). | `lib/core/network/oncue_http_client.dart`, `lib/features/task_detail/task_detail_screen.dart` |
| **Zero-Mock Policy** | Production `lib/` contains zero mock data, offline fake APIs, or stubbed AI results. All test doubles live strictly under `test/`. | `lib/` vs `test/` |

---

## 4. Drift SQLite Offline Read-Only Cache & Local Reminders

- **Instance Isolation**: Every Drift table (`cached_capabilities`, `cached_scopes`, `cached_scope_members`, `cached_tasks`, `cached_facts`, `cached_inbox`, `cached_notifications`) keys rows by `instance_id` so switching or signing out of one server never leaks data into another.
- **Read-Only Fallback**: Schedule, Inbox, Facts, Notifications, and Task Detail wrap responses in `CachedData<T>(data, isFromOfflineCache, cachedAt)`. When live network calls fail due to transport/server unreachability, cached snapshots are served with an explicit `"离线只读缓存"` banner while write actions are cleanly disabled until connectivity returns.
- **Due Reminders**: Whenever schedule data syncs, `LocalReminderService` computes deterministic 31-bit notification IDs for future `EXACT` non-completed/non-cancelled tasks using `dueAt - preferences.dueSoonMinutes`, schedules upcoming notifications, and cancels stale IDs.

---

## 5. Visual Design Tokens (Aligned with `oncue-core` Web `index.css`)

- **Light Palette**: Canvas `#F8FAFC`, Sidebar `#F1F5F9`, Surface `#FFFFFF`, Subtle `#F4F7FA`, Hairline `#E2E8F0`, Ink `#0F172A` / `#475569` / `#64748B`, Brand `#0E7490`, Confirm `#3B5BDB`, Ready `#157347`, Warn `#B45309`, Personal `#7C3AED`, Danger `#BE123C`.
- **Dark Palette**: Canvas `#0B1120`, Sidebar `#0F172A`, Surface `#162033`, Subtle `#1E293B`, Hairline `#334155`, Brand `#22D3EE`.
- **Typography**: `FontFeature.tabularFigures()` applied to timestamps, durations, task counts, and visual-unit counters (`0–30`).

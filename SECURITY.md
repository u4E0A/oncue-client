# Security Policy

## Supported Versions

| Version | Supported |
| ------- | --------- |
| `0.4.x` (`main`) | Yes |

## Reporting a Vulnerability

Please **do not open public GitHub issues** for security vulnerabilities, token storage leaks, cross-instance cache leakage, or redirect/header exposure bugs.

Report all security issues privately through **GitHub Private Vulnerability Reporting**:

- [Open a Private Security Advisory](https://github.com/u4E0A/oncue-client/security/advisories/new) (`Security -> Advisories -> Report a vulnerability`)

Include:

- Affected platform (`Android`, `iOS`, `Windows`, `macOS`) and app version (e.g., `0.4.0+13`).
- Minimal reproduction steps or sanitized logs (redact all Bearer tokens and server credentials).
- Expected security behavior versus observed behavior.

We aim to acknowledge reports within **48 hours** and coordinate disclosure once a fix is verified.

---

## Client Security Summary

- **Per-Instance Credential Isolation**: Bearer session tokens (`FlutterSecureStorage`) are keyed per server `instance_id` using platform-native secure storage (Android Keystore with `android:allowBackup="false"`, Apple Keychain using `first_unlock_this_device` on iOS and legacy login Keychain on unsigned macOS community builds, Windows Credential Manager) and wiped immediately on sign-out or instance removal.
- **Per-Instance Offline Cache & Portable Isolation**: Every Drift SQLite table (`cached_capabilities`, `cached_scopes`, `cached_scope_members`, `cached_tasks`, `cached_facts`, `cached_inbox`, `cached_notifications`) is partitioned by `instance_id` and cleared immediately on `401` / revoked sessions, sign-out, or instance removal (while stopping active SSE streams). Windows Portable builds isolate runtime data inside `portable_data/` next to `OnCue.exe` without writing to `%APPDATA%` or startup registry keys.
- **Redirect-Safe Attachment Downloads**: Attachment downloads reject non-`http(s)` redirect schemes (`INVALID_REDIRECT`) and follow `301/302/303/307/308` redirects using a bare HTTP client **without** forwarding the `Authorization` Bearer header to object-storage endpoints.
- **Background Isolate Hygiene**: Android WorkManager and iOS `BGAppRefreshTask` workers (`onCueBackgroundCatchupMain`) read credentials directly from `FlutterSecureStorage` without persisting plaintext tokens in `SharedPreferences`.

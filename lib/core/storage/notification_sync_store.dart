import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uuid/uuid.dart';

const int _kMaxSeenNotificationsPerInstance = 400;
const int _kSqliteBusyCode = 5;
const int _kSqliteLockedCode = 6;

class SyncSessionSnapshot {
  const SyncSessionSnapshot({
    required this.sessionEpoch,
    required this.activeInstanceId,
    required this.initialized,
  });

  final int sessionEpoch;
  final String? activeInstanceId;
  final bool initialized;
}

class LocalDueReminderEntry {
  const LocalDueReminderEntry({
    required this.taskId,
    required this.dedupeKey,
    required this.dueAtMs,
    required this.fireAtMs,
  });

  final String taskId;
  final String dedupeKey;
  final int dueAtMs;
  final int fireAtMs;
}

enum DeliveryClaimStatus { claimed, alreadySeen, inFlight, invalidSession }

class DeliveryClaimResult {
  const DeliveryClaimResult({required this.status, this.claimToken});

  final DeliveryClaimStatus status;
  final String? claimToken;
}

/// Cross-engine persistent store synchronizing session epoch, auth-blocked
/// instances, seen notification IDs, scheduled local due-soon reminders, and
/// short-lived in-flight delivery claims across the foreground UI engine and
/// headless background engines (Android WorkManager / iOS `BGAppRefreshTask`).
abstract class NotificationSyncStore {
  /// Whether this store is durably shared across Flutter engines/isolates.
  bool get isSharedPersistent;

  void ensureInitialized({String? activeInstanceId});

  /// Reconciles persisted `sync_state.active_instance_id` with the foreground
  /// registry's resolved active instance on startup. When they diverge, updates
  /// the active instance and bumps `session_epoch` while clearing stale
  /// in-flight leases so pre-crash background requests cannot revive.
  int reconcileActiveInstance({String? activeInstanceId});

  SyncSessionSnapshot readSessionSnapshot();

  bool isInstanceBlocked(String instanceId);

  void setInstanceBlocked(String instanceId, {required bool blocked});

  bool isSessionValid({
    required String instanceId,
    required int expectedEpoch,
  });

  int bumpSession({
    String? activeInstanceId,
    bool updateActiveInstance = false,
    String? clearInstanceId,
    String? blockInstanceId,
    String? unblockInstanceId,
  });

  Set<String> loadSeenNotifIds(String instanceId);

  bool isKeySeen({required String instanceId, required String key});

  void replaceSeenNotifIds(String instanceId, Iterable<String> ids);

  void addSeenNotifIds(String instanceId, Iterable<String> ids);

  bool markSeenIfValid({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
  });

  bool recordLocalDueReminder({
    required String instanceId,
    required String taskId,
    required String dedupeKey,
    required int dueAtMs,
    required int fireAtMs,
    required int expectedEpoch,
  });

  LocalDueReminderEntry? getLocalDueReminder({
    required String instanceId,
    required String taskId,
  });

  void removeLocalDueReminder({
    required String instanceId,
    required String taskId,
    String? onlyIfDedupeKey,
    bool promoteIfFired = false,
  });

  void clearInstance(String instanceId, {bool clearAuthBlock = false});

  DeliveryClaimResult tryClaimDelivery({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
    Duration lease = const Duration(seconds: 30),
  });

  void completeClaim({
    required String instanceId,
    required String claimToken,
    required Iterable<String> keys,
    required int expectedEpoch,
    required bool succeeded,
  });

  void close();
}

List<String> _normalizeKeys(Iterable<String> keys) {
  final out = <String>[];
  final seen = <String>{};
  for (final raw in keys) {
    final clean = raw.trim();
    if (clean.isEmpty || !seen.add(clean)) continue;
    out.add(clean);
  }
  return out;
}

/// SQLite WAL-backed [NotificationSyncStore] providing atomic `BEGIN IMMEDIATE`
/// cross-engine coordination without relying on cached `SharedPreferences`.
class SqliteNotificationSyncStore implements NotificationSyncStore {
  SqliteNotificationSyncStore._(this._db, DateTime Function()? clock)
    : _clock = clock ?? DateTime.now;

  static const _uuid = Uuid();

  final Database _db;
  final DateTime Function() _clock;
  bool _closed = false;

  @override
  bool get isSharedPersistent => true;

  static SqliteNotificationSyncStore openFile(
    String filePath, {
    DateTime Function()? clock,
  }) {
    final file = File(filePath);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    final db = sqlite3.open(filePath);
    try {
      db.execute('PRAGMA busy_timeout = 5000;');
      db.execute('PRAGMA journal_mode = WAL;');
      db.execute('PRAGMA synchronous = NORMAL;');
      final store = SqliteNotificationSyncStore._(db, clock);
      store._createSchema();
      return store;
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  void _createSchema() {
    _inImmediateTx(() {
      _db.execute('''
        CREATE TABLE IF NOT EXISTS sync_state (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          session_epoch INTEGER NOT NULL DEFAULT 0,
          active_instance_id TEXT,
          initialized INTEGER NOT NULL DEFAULT 0,
          updated_at_ms INTEGER NOT NULL DEFAULT 0
        );
      ''');
      _db.execute('''
        CREATE TABLE IF NOT EXISTS blocked_instances (
          instance_id TEXT PRIMARY KEY,
          blocked_at_ms INTEGER NOT NULL
        );
      ''');
      _db.execute('''
        CREATE TABLE IF NOT EXISTS seen_notifications (
          instance_id TEXT NOT NULL,
          dedupe_key TEXT NOT NULL,
          seen_at_ms INTEGER NOT NULL,
          PRIMARY KEY (instance_id, dedupe_key)
        );
      ''');
      _db.execute('''
        CREATE INDEX IF NOT EXISTS idx_seen_notif_inst_time
          ON seen_notifications(instance_id, seen_at_ms DESC);
      ''');
      _db.execute('''
        CREATE TABLE IF NOT EXISTS local_due_reminders (
          instance_id TEXT NOT NULL,
          task_id TEXT NOT NULL,
          dedupe_key TEXT NOT NULL,
          due_at_ms INTEGER NOT NULL,
          fire_at_ms INTEGER NOT NULL,
          PRIMARY KEY (instance_id, task_id)
        );
      ''');
      _db.execute('''
        CREATE INDEX IF NOT EXISTS idx_local_due_inst_key
          ON local_due_reminders(instance_id, dedupe_key);
      ''');
      _db.execute('''
        CREATE TABLE IF NOT EXISTS inflight_notifications (
          instance_id TEXT NOT NULL,
          dedupe_key TEXT NOT NULL,
          claim_token TEXT NOT NULL,
          session_epoch INTEGER NOT NULL,
          expires_at_ms INTEGER NOT NULL,
          PRIMARY KEY (instance_id, dedupe_key)
        );
      ''');
      _db.execute('''
        CREATE INDEX IF NOT EXISTS idx_inflight_claim_token
          ON inflight_notifications(claim_token);
      ''');
    });
  }

  T _inImmediateTx<T>(T Function() body) {
    for (var attempt = 1; ; attempt++) {
      var began = false;
      try {
        _db.execute('BEGIN IMMEDIATE;');
        began = true;
        final result = body();
        _db.execute('COMMIT;');
        return result;
      } on SqliteException catch (e) {
        if (began) {
          try {
            _db.execute('ROLLBACK;');
          } catch (_) {}
        }
        final code = e.resultCode & 0xff;
        if (attempt < 8 &&
            (code == _kSqliteBusyCode || code == _kSqliteLockedCode)) {
          sleep(Duration(milliseconds: 5 * attempt));
          continue;
        }
        rethrow;
      } catch (_) {
        if (began) {
          try {
            _db.execute('ROLLBACK;');
          } catch (_) {}
        }
        rethrow;
      }
    }
  }

  SyncSessionSnapshot _readStateRow() {
    final rows = _db.select(
      'SELECT session_epoch, active_instance_id, initialized FROM sync_state WHERE id = 1;',
    );
    if (rows.isEmpty) {
      return const SyncSessionSnapshot(
        sessionEpoch: 0,
        activeInstanceId: null,
        initialized: false,
      );
    }
    final row = rows.first;
    final activeRaw = row['active_instance_id'];
    return SyncSessionSnapshot(
      sessionEpoch: (row['session_epoch'] as int?) ?? 0,
      activeInstanceId: activeRaw is String && activeRaw.isNotEmpty
          ? activeRaw
          : null,
      initialized: ((row['initialized'] as int?) ?? 0) == 1,
    );
  }

  bool _isBlockedLocked(String instanceId) {
    if (instanceId.isEmpty) return false;
    final rows = _db.select(
      'SELECT 1 FROM blocked_instances WHERE instance_id = ? LIMIT 1;',
      <Object?>[instanceId],
    );
    return rows.isNotEmpty;
  }

  bool _checkStateValid(
    SyncSessionSnapshot state, {
    required String instanceId,
    required int expectedEpoch,
  }) {
    if (instanceId.isEmpty) return false;
    if (state.sessionEpoch != expectedEpoch) return false;
    if (state.initialized && state.activeInstanceId != instanceId) {
      return false;
    }
    if (_isBlockedLocked(instanceId)) return false;
    return true;
  }

  void _pruneSeen(String instanceId) {
    _db.execute(
      '''
      DELETE FROM seen_notifications
      WHERE instance_id = ?
        AND dedupe_key IN (
          SELECT dedupe_key FROM seen_notifications
          WHERE instance_id = ?
          ORDER BY seen_at_ms DESC, dedupe_key DESC
          LIMIT -1 OFFSET ?
        );
      ''',
      <Object?>[instanceId, instanceId, _kMaxSeenNotificationsPerInstance],
    );
  }

  void _insertSeenKeys(String instanceId, List<String> keys, int nowMs) {
    if (keys.isEmpty) return;
    final stmt = _db.prepare(
      'INSERT OR IGNORE INTO seen_notifications (instance_id, dedupe_key, seen_at_ms) '
      'VALUES (?, ?, ?);',
    );
    try {
      for (final key in keys) {
        stmt.execute(<Object?>[instanceId, key, nowMs]);
      }
    } finally {
      stmt.close();
    }
    _pruneSeen(instanceId);
  }

  void _clearLocalDueForKeys(String instanceId, List<String> keys) {
    if (keys.isEmpty) return;
    final placeholders = List<String>.filled(keys.length, '?').join(',');
    _db.execute(
      'DELETE FROM local_due_reminders WHERE instance_id = ? AND dedupe_key IN ($placeholders);',
      <Object?>[instanceId, ...keys],
    );
  }

  void _promoteFiredLocalDue(String instanceId, int nowMs) {
    final firedRows = _db.select(
      'SELECT dedupe_key FROM local_due_reminders '
      'WHERE instance_id = ? AND fire_at_ms <= ?;',
      <Object?>[instanceId, nowMs],
    );
    final firedKeys = _normalizeKeys(<String>[
      for (final r in firedRows)
        if (r['dedupe_key'] is String) r['dedupe_key'] as String,
    ]);
    if (firedKeys.isNotEmpty) {
      _insertSeenKeys(instanceId, firedKeys, nowMs);
    }
  }

  @override
  void ensureInitialized({String? activeInstanceId}) {
    if (_closed) return;
    final cleanActive = (activeInstanceId != null && activeInstanceId.isNotEmpty)
        ? activeInstanceId
        : null;
    _inImmediateTx(() {
      final cur = _readStateRow();
      if (!cur.initialized) {
        _db.execute(
          '''
          INSERT INTO sync_state (id, session_epoch, active_instance_id, initialized, updated_at_ms)
          VALUES (1, ?, ?, 1, ?)
          ON CONFLICT(id) DO UPDATE SET
            active_instance_id = excluded.active_instance_id,
            initialized = 1,
            updated_at_ms = excluded.updated_at_ms;
          ''',
          <Object?>[cur.sessionEpoch, cleanActive, _nowMs()],
        );
      }
    });
  }

  @override
  int reconcileActiveInstance({String? activeInstanceId}) {
    if (_closed) return 0;
    final cleanActive = (activeInstanceId != null && activeInstanceId.isNotEmpty)
        ? activeInstanceId
        : null;
    return _inImmediateTx(() {
      final cur = _readStateRow();
      final nowMs = _nowMs();
      if (!cur.initialized) {
        _db.execute(
          '''
          INSERT INTO sync_state (id, session_epoch, active_instance_id, initialized, updated_at_ms)
          VALUES (1, ?, ?, 1, ?)
          ON CONFLICT(id) DO UPDATE SET
            active_instance_id = excluded.active_instance_id,
            initialized = 1,
            updated_at_ms = excluded.updated_at_ms;
          ''',
          <Object?>[cur.sessionEpoch, cleanActive, nowMs],
        );
        return cur.sessionEpoch;
      }
      if (cur.activeInstanceId != cleanActive) {
        final nextEpoch = cur.sessionEpoch + 1;
        _db.execute(
          '''
          UPDATE sync_state
          SET session_epoch = ?, active_instance_id = ?, updated_at_ms = ?
          WHERE id = 1;
          ''',
          <Object?>[nextEpoch, cleanActive, nowMs],
        );
        _db.execute('DELETE FROM inflight_notifications;');
        return nextEpoch;
      }
      return cur.sessionEpoch;
    });
  }

  @override
  SyncSessionSnapshot readSessionSnapshot() {
    if (_closed) {
      return const SyncSessionSnapshot(
        sessionEpoch: 0,
        activeInstanceId: null,
        initialized: false,
      );
    }
    return _readStateRow();
  }

  @override
  bool isInstanceBlocked(String instanceId) {
    if (_closed || instanceId.isEmpty) return false;
    return _isBlockedLocked(instanceId);
  }

  @override
  void setInstanceBlocked(String instanceId, {required bool blocked}) {
    if (_closed || instanceId.isEmpty) return;
    _inImmediateTx(() {
      if (blocked) {
        _db.execute(
          'INSERT OR REPLACE INTO blocked_instances (instance_id, blocked_at_ms) VALUES (?, ?);',
          <Object?>[instanceId, _nowMs()],
        );
      } else {
        _db.execute(
          'DELETE FROM blocked_instances WHERE instance_id = ?;',
          <Object?>[instanceId],
        );
      }
    });
  }

  @override
  bool isSessionValid({
    required String instanceId,
    required int expectedEpoch,
  }) {
    if (_closed) return false;
    return _checkStateValid(
      _readStateRow(),
      instanceId: instanceId,
      expectedEpoch: expectedEpoch,
    );
  }

  @override
  int bumpSession({
    String? activeInstanceId,
    bool updateActiveInstance = false,
    String? clearInstanceId,
    String? blockInstanceId,
    String? unblockInstanceId,
  }) {
    if (_closed) return 0;
    final cleanActive = (activeInstanceId != null && activeInstanceId.isNotEmpty)
        ? activeInstanceId
        : null;
    final cleanClear = (clearInstanceId != null && clearInstanceId.isNotEmpty)
        ? clearInstanceId
        : null;
    final cleanBlock = (blockInstanceId != null && blockInstanceId.isNotEmpty)
        ? blockInstanceId
        : null;
    final cleanUnblock =
        (unblockInstanceId != null && unblockInstanceId.isNotEmpty)
        ? unblockInstanceId
        : null;
    return _inImmediateTx(() {
      final cur = _readStateRow();
      final nextEpoch = cur.sessionEpoch + 1;
      final nextActive = updateActiveInstance
          ? cleanActive
          : cur.activeInstanceId;
      final nowMs = _nowMs();
      _db.execute(
        '''
        INSERT INTO sync_state (id, session_epoch, active_instance_id, initialized, updated_at_ms)
        VALUES (1, ?, ?, 1, ?)
        ON CONFLICT(id) DO UPDATE SET
          session_epoch = excluded.session_epoch,
          active_instance_id = excluded.active_instance_id,
          initialized = 1,
          updated_at_ms = excluded.updated_at_ms;
        ''',
        <Object?>[nextEpoch, nextActive, nowMs],
      );
      _db.execute(
        'DELETE FROM inflight_notifications WHERE expires_at_ms <= ?;',
        <Object?>[nowMs],
      );
      if (updateActiveInstance &&
          cur.activeInstanceId != null &&
          cur.activeInstanceId != cleanActive &&
          cur.activeInstanceId != cleanClear) {
        _promoteFiredLocalDue(cur.activeInstanceId!, nowMs);
        _db.execute(
          'DELETE FROM local_due_reminders WHERE instance_id = ?;',
          <Object?>[cur.activeInstanceId],
        );
      }
      if (cleanBlock != null) {
        _db.execute(
          'INSERT OR REPLACE INTO blocked_instances (instance_id, blocked_at_ms) VALUES (?, ?);',
          <Object?>[cleanBlock, nowMs],
        );
      }
      if (cleanUnblock != null) {
        _db.execute(
          'DELETE FROM blocked_instances WHERE instance_id = ?;',
          <Object?>[cleanUnblock],
        );
      }
      if (cleanClear != null) {
        _db.execute(
          'DELETE FROM seen_notifications WHERE instance_id = ?;',
          <Object?>[cleanClear],
        );
        _db.execute(
          'DELETE FROM inflight_notifications WHERE instance_id = ?;',
          <Object?>[cleanClear],
        );
        _db.execute(
          'DELETE FROM local_due_reminders WHERE instance_id = ?;',
          <Object?>[cleanClear],
        );
      }
      return nextEpoch;
    });
  }

  @override
  Set<String> loadSeenNotifIds(String instanceId) {
    if (_closed || instanceId.isEmpty) return <String>{};
    final rows = _db.select(
      'SELECT dedupe_key FROM seen_notifications '
      'WHERE instance_id = ? ORDER BY seen_at_ms ASC, dedupe_key ASC;',
      <Object?>[instanceId],
    );
    return <String>{
      for (final r in rows)
        if (r['dedupe_key'] is String && (r['dedupe_key'] as String).isNotEmpty)
          r['dedupe_key'] as String,
    };
  }

  @override
  bool isKeySeen({required String instanceId, required String key}) {
    final cleanKey = key.trim();
    if (_closed || instanceId.isEmpty || cleanKey.isEmpty) return false;
    final seenRows = _db.select(
      'SELECT 1 FROM seen_notifications WHERE instance_id = ? AND dedupe_key = ? LIMIT 1;',
      <Object?>[instanceId, cleanKey],
    );
    if (seenRows.isNotEmpty) return true;
    final firedRows = _db.select(
      'SELECT 1 FROM local_due_reminders '
      'WHERE instance_id = ? AND dedupe_key = ? AND fire_at_ms <= ? LIMIT 1;',
      <Object?>[instanceId, cleanKey, _nowMs()],
    );
    return firedRows.isNotEmpty;
  }

  @override
  void replaceSeenNotifIds(String instanceId, Iterable<String> ids) {
    if (_closed || instanceId.isEmpty) return;
    final cleanKeys = _normalizeKeys(ids);
    _inImmediateTx(() {
      _db.execute(
        'DELETE FROM seen_notifications WHERE instance_id = ?;',
        <Object?>[instanceId],
      );
      _insertSeenKeys(instanceId, cleanKeys, _nowMs());
      _clearLocalDueForKeys(instanceId, cleanKeys);
    });
  }

  @override
  void addSeenNotifIds(String instanceId, Iterable<String> ids) {
    if (_closed || instanceId.isEmpty) return;
    final cleanKeys = _normalizeKeys(ids);
    if (cleanKeys.isEmpty) return;
    _inImmediateTx(() {
      _insertSeenKeys(instanceId, cleanKeys, _nowMs());
      _clearLocalDueForKeys(instanceId, cleanKeys);
    });
  }

  @override
  bool markSeenIfValid({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
  }) {
    if (_closed || instanceId.isEmpty) return false;
    final cleanKeys = _normalizeKeys(keys);
    return _inImmediateTx(() {
      if (!_checkStateValid(
        _readStateRow(),
        instanceId: instanceId,
        expectedEpoch: expectedEpoch,
      )) {
        return false;
      }
      _insertSeenKeys(instanceId, cleanKeys, _nowMs());
      _clearLocalDueForKeys(instanceId, cleanKeys);
      return true;
    });
  }

  @override
  bool recordLocalDueReminder({
    required String instanceId,
    required String taskId,
    required String dedupeKey,
    required int dueAtMs,
    required int fireAtMs,
    required int expectedEpoch,
  }) {
    final cleanTask = taskId.trim();
    final cleanKey = dedupeKey.trim();
    if (_closed || instanceId.isEmpty || cleanTask.isEmpty || cleanKey.isEmpty) {
      return false;
    }
    return _inImmediateTx(() {
      if (!_checkStateValid(
        _readStateRow(),
        instanceId: instanceId,
        expectedEpoch: expectedEpoch,
      )) {
        return false;
      }
      final seenRows = _db.select(
        'SELECT 1 FROM seen_notifications WHERE instance_id = ? AND dedupe_key = ? LIMIT 1;',
        <Object?>[instanceId, cleanKey],
      );
      if (seenRows.isNotEmpty) return false;
      _db.execute(
        '''
        INSERT OR REPLACE INTO local_due_reminders
          (instance_id, task_id, dedupe_key, due_at_ms, fire_at_ms)
        VALUES (?, ?, ?, ?, ?);
        ''',
        <Object?>[instanceId, cleanTask, cleanKey, dueAtMs, fireAtMs],
      );
      return true;
    });
  }

  @override
  LocalDueReminderEntry? getLocalDueReminder({
    required String instanceId,
    required String taskId,
  }) {
    final cleanTask = taskId.trim();
    if (_closed || instanceId.isEmpty || cleanTask.isEmpty) return null;
    final rows = _db.select(
      'SELECT task_id, dedupe_key, due_at_ms, fire_at_ms FROM local_due_reminders '
      'WHERE instance_id = ? AND task_id = ? LIMIT 1;',
      <Object?>[instanceId, cleanTask],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return LocalDueReminderEntry(
      taskId: r['task_id'] as String,
      dedupeKey: r['dedupe_key'] as String,
      dueAtMs: r['due_at_ms'] as int,
      fireAtMs: r['fire_at_ms'] as int,
    );
  }

  @override
  void removeLocalDueReminder({
    required String instanceId,
    required String taskId,
    String? onlyIfDedupeKey,
    bool promoteIfFired = false,
  }) {
    final cleanTask = taskId.trim();
    final cleanOnly = onlyIfDedupeKey?.trim();
    if (_closed || instanceId.isEmpty || cleanTask.isEmpty) return;
    _inImmediateTx(() {
      final rows = (cleanOnly != null && cleanOnly.isNotEmpty)
          ? _db.select(
              'SELECT dedupe_key, fire_at_ms FROM local_due_reminders '
              'WHERE instance_id = ? AND task_id = ? AND dedupe_key = ? LIMIT 1;',
              <Object?>[instanceId, cleanTask, cleanOnly],
            )
          : _db.select(
              'SELECT dedupe_key, fire_at_ms FROM local_due_reminders '
              'WHERE instance_id = ? AND task_id = ? LIMIT 1;',
              <Object?>[instanceId, cleanTask],
            );
      if (rows.isEmpty) return;
      final nowMs = _nowMs();
      if (promoteIfFired && (rows.first['fire_at_ms'] as int) <= nowMs) {
        final key = rows.first['dedupe_key'] as String;
        _insertSeenKeys(instanceId, <String>[key], nowMs);
      }
      _db.execute(
        'DELETE FROM local_due_reminders WHERE instance_id = ? AND task_id = ?;',
        <Object?>[instanceId, cleanTask],
      );
    });
  }

  @override
  void clearInstance(String instanceId, {bool clearAuthBlock = false}) {
    if (_closed || instanceId.isEmpty) return;
    _inImmediateTx(() {
      _db.execute(
        'DELETE FROM seen_notifications WHERE instance_id = ?;',
        <Object?>[instanceId],
      );
      _db.execute(
        'DELETE FROM inflight_notifications WHERE instance_id = ?;',
        <Object?>[instanceId],
      );
      _db.execute(
        'DELETE FROM local_due_reminders WHERE instance_id = ?;',
        <Object?>[instanceId],
      );
      if (clearAuthBlock) {
        _db.execute(
          'DELETE FROM blocked_instances WHERE instance_id = ?;',
          <Object?>[instanceId],
        );
      }
    });
  }

  @override
  DeliveryClaimResult tryClaimDelivery({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
    Duration lease = const Duration(seconds: 30),
  }) {
    if (_closed || instanceId.isEmpty) {
      return const DeliveryClaimResult(
        status: DeliveryClaimStatus.invalidSession,
      );
    }
    final cleanKeys = _normalizeKeys(keys);
    if (cleanKeys.isEmpty) {
      return const DeliveryClaimResult(
        status: DeliveryClaimStatus.invalidSession,
      );
    }
    final placeholders = List<String>.filled(cleanKeys.length, '?').join(',');
    final nowMs = _nowMs();
    return _inImmediateTx(() {
      if (!_checkStateValid(
        _readStateRow(),
        instanceId: instanceId,
        expectedEpoch: expectedEpoch,
      )) {
        return const DeliveryClaimResult(
          status: DeliveryClaimStatus.invalidSession,
        );
      }

      _db.execute(
        'DELETE FROM inflight_notifications WHERE expires_at_ms <= ?;',
        <Object?>[nowMs],
      );

      final seenRows = _db.select(
        'SELECT dedupe_key FROM seen_notifications '
        'WHERE instance_id = ? AND dedupe_key IN ($placeholders) LIMIT 1;',
        <Object?>[instanceId, ...cleanKeys],
      );
      if (seenRows.isNotEmpty) {
        _insertSeenKeys(instanceId, cleanKeys, nowMs);
        _clearLocalDueForKeys(instanceId, cleanKeys);
        return const DeliveryClaimResult(
          status: DeliveryClaimStatus.alreadySeen,
        );
      }

      final firedRows = _db.select(
        'SELECT task_id, dedupe_key FROM local_due_reminders '
        'WHERE instance_id = ? AND dedupe_key IN ($placeholders) AND fire_at_ms <= ? LIMIT 1;',
        <Object?>[instanceId, ...cleanKeys, nowMs],
      );
      if (firedRows.isNotEmpty) {
        _insertSeenKeys(instanceId, cleanKeys, nowMs);
        _clearLocalDueForKeys(instanceId, cleanKeys);
        return const DeliveryClaimResult(
          status: DeliveryClaimStatus.alreadySeen,
        );
      }

      final inflightRows = _db.select(
        'SELECT claim_token, expires_at_ms FROM inflight_notifications '
        'WHERE instance_id = ? AND dedupe_key IN ($placeholders) LIMIT 1;',
        <Object?>[instanceId, ...cleanKeys],
      );
      if (inflightRows.isNotEmpty) {
        final existingToken = inflightRows.first['claim_token'] as String;
        final existingExp = inflightRows.first['expires_at_ms'] as int;
        final stmt = _db.prepare(
          'INSERT OR IGNORE INTO inflight_notifications '
          '(instance_id, dedupe_key, claim_token, session_epoch, expires_at_ms) '
          'VALUES (?, ?, ?, ?, ?);',
        );
        try {
          for (final key in cleanKeys) {
            stmt.execute(<Object?>[
              instanceId,
              key,
              existingToken,
              expectedEpoch,
              existingExp,
            ]);
          }
        } finally {
          stmt.close();
        }
        return DeliveryClaimResult(
          status: DeliveryClaimStatus.inFlight,
          claimToken: existingToken,
        );
      }

      final claimToken = _uuid.v4();
      final expMs = nowMs + lease.inMilliseconds;
      final stmt = _db.prepare(
        'INSERT INTO inflight_notifications '
        '(instance_id, dedupe_key, claim_token, session_epoch, expires_at_ms) '
        'VALUES (?, ?, ?, ?, ?);',
      );
      try {
        for (final key in cleanKeys) {
          stmt.execute(<Object?>[
            instanceId,
            key,
            claimToken,
            expectedEpoch,
            expMs,
          ]);
        }
      } finally {
        stmt.close();
      }
      return DeliveryClaimResult(
        status: DeliveryClaimStatus.claimed,
        claimToken: claimToken,
      );
    });
  }

  @override
  void completeClaim({
    required String instanceId,
    required String claimToken,
    required Iterable<String> keys,
    required int expectedEpoch,
    required bool succeeded,
  }) {
    if (_closed || instanceId.isEmpty) return;
    final cleanKeys = _normalizeKeys(keys);
    _inImmediateTx(() {
      final rows = _db.select(
        'SELECT dedupe_key FROM inflight_notifications WHERE claim_token = ?;',
        <Object?>[claimToken],
      );
      final allKeys = _normalizeKeys(<String>[
        ...cleanKeys,
        for (final r in rows)
          if (r['dedupe_key'] is String) r['dedupe_key'] as String,
      ]);
      _db.execute(
        'DELETE FROM inflight_notifications WHERE claim_token = ?;',
        <Object?>[claimToken],
      );
      if (succeeded &&
          _checkStateValid(
            _readStateRow(),
            instanceId: instanceId,
            expectedEpoch: expectedEpoch,
          )) {
        _insertSeenKeys(instanceId, allKeys, _nowMs());
        _clearLocalDueForKeys(instanceId, allKeys);
      }
    });
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _db.close();
  }
}

/// Pure-Dart in-memory [NotificationSyncStore] used on Web and in unit tests
/// when no shared SQLite file is supplied.
class MemoryNotificationSyncStore implements NotificationSyncStore {
  MemoryNotificationSyncStore({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const _uuid = Uuid();

  final DateTime Function() _clock;
  int _sessionEpoch = 0;
  String? _activeInstanceId;
  bool _initialized = false;
  final Set<String> _blockedInstances = <String>{};
  final Map<String, List<String>> _seen = <String, List<String>>{};
  final Map<String, Map<String, LocalDueReminderEntry>> _localDueReminders =
      <String, Map<String, LocalDueReminderEntry>>{};
  final Map<String, Map<String, ({String token, int expiresAtMs})>> _inFlight =
      <String, Map<String, ({String token, int expiresAtMs})>>{};

  @override
  bool get isSharedPersistent => false;

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  void _pruneExpired(int nowMs) {
    for (final instMap in _inFlight.values) {
      instMap.removeWhere((_, v) => v.expiresAtMs <= nowMs);
    }
  }

  bool _isValid(String instanceId, int expectedEpoch) {
    if (instanceId.isEmpty) return false;
    if (_sessionEpoch != expectedEpoch) return false;
    if (_initialized && _activeInstanceId != instanceId) return false;
    if (_blockedInstances.contains(instanceId)) return false;
    return true;
  }

  void _insertSeen(String instanceId, List<String> keys) {
    if (keys.isEmpty) return;
    final list = _seen.putIfAbsent(instanceId, () => <String>[]);
    final existing = list.toSet();
    for (final k in keys) {
      if (existing.add(k)) {
        list.add(k);
      }
    }
    if (list.length > _kMaxSeenNotificationsPerInstance) {
      list.removeRange(0, list.length - _kMaxSeenNotificationsPerInstance);
    }
  }

  void _clearLocalDueForKeys(String instanceId, List<String> keys) {
    if (keys.isEmpty) return;
    final map = _localDueReminders[instanceId];
    if (map == null) return;
    final keySet = keys.toSet();
    map.removeWhere((_, v) => keySet.contains(v.dedupeKey));
  }

  void _promoteFiredLocalDue(String instanceId, int nowMs) {
    final map = _localDueReminders[instanceId];
    if (map == null) return;
    final fired = <String>[
      for (final entry in map.values)
        if (entry.fireAtMs <= nowMs) entry.dedupeKey,
    ];
    if (fired.isNotEmpty) {
      _insertSeen(instanceId, _normalizeKeys(fired));
    }
  }

  @override
  void ensureInitialized({String? activeInstanceId}) {
    if (!_initialized) {
      _activeInstanceId = (activeInstanceId != null && activeInstanceId.isNotEmpty)
          ? activeInstanceId
          : null;
      _initialized = true;
    }
  }

  @override
  int reconcileActiveInstance({String? activeInstanceId}) {
    final cleanActive = (activeInstanceId != null && activeInstanceId.isNotEmpty)
        ? activeInstanceId
        : null;
    if (!_initialized) {
      _activeInstanceId = cleanActive;
      _initialized = true;
      return _sessionEpoch;
    }
    if (_activeInstanceId != cleanActive) {
      _activeInstanceId = cleanActive;
      _sessionEpoch++;
      _inFlight.clear();
    }
    return _sessionEpoch;
  }

  @override
  SyncSessionSnapshot readSessionSnapshot() => SyncSessionSnapshot(
    sessionEpoch: _sessionEpoch,
    activeInstanceId: _activeInstanceId,
    initialized: _initialized,
  );

  @override
  bool isInstanceBlocked(String instanceId) =>
      instanceId.isNotEmpty && _blockedInstances.contains(instanceId);

  @override
  void setInstanceBlocked(String instanceId, {required bool blocked}) {
    if (instanceId.isEmpty) return;
    if (blocked) {
      _blockedInstances.add(instanceId);
    } else {
      _blockedInstances.remove(instanceId);
    }
  }

  @override
  bool isSessionValid({
    required String instanceId,
    required int expectedEpoch,
  }) => _isValid(instanceId, expectedEpoch);

  @override
  int bumpSession({
    String? activeInstanceId,
    bool updateActiveInstance = false,
    String? clearInstanceId,
    String? blockInstanceId,
    String? unblockInstanceId,
  }) {
    final cleanActive = (activeInstanceId != null && activeInstanceId.isNotEmpty)
        ? activeInstanceId
        : null;
    final cleanClear = (clearInstanceId != null && clearInstanceId.isNotEmpty)
        ? clearInstanceId
        : null;
    final prevActive = _activeInstanceId;
    final nowMs = _nowMs();
    _sessionEpoch++;
    _initialized = true;
    if (updateActiveInstance) {
      _activeInstanceId = cleanActive;
    }
    _pruneExpired(nowMs);
    if (updateActiveInstance &&
        prevActive != null &&
        prevActive != cleanActive &&
        prevActive != cleanClear) {
      _promoteFiredLocalDue(prevActive, nowMs);
      _localDueReminders.remove(prevActive);
    }
    if (blockInstanceId != null && blockInstanceId.isNotEmpty) {
      _blockedInstances.add(blockInstanceId);
    }
    if (unblockInstanceId != null && unblockInstanceId.isNotEmpty) {
      _blockedInstances.remove(unblockInstanceId);
    }
    if (cleanClear != null) {
      _seen.remove(cleanClear);
      _inFlight.remove(cleanClear);
      _localDueReminders.remove(cleanClear);
    }
    return _sessionEpoch;
  }

  @override
  Set<String> loadSeenNotifIds(String instanceId) =>
      Set<String>.from(_seen[instanceId] ?? const <String>[]);

  @override
  bool isKeySeen({required String instanceId, required String key}) {
    final cleanKey = key.trim();
    if (instanceId.isEmpty || cleanKey.isEmpty) return false;
    if ((_seen[instanceId] ?? const <String>[]).contains(cleanKey)) {
      return true;
    }
    final nowMs = _nowMs();
    final map = _localDueReminders[instanceId];
    if (map == null) return false;
    return map.values.any((e) => e.dedupeKey == cleanKey && e.fireAtMs <= nowMs);
  }

  @override
  void replaceSeenNotifIds(String instanceId, Iterable<String> ids) {
    final clean = _normalizeKeys(ids);
    _seen[instanceId] = <String>[];
    _insertSeen(instanceId, clean);
    _clearLocalDueForKeys(instanceId, clean);
  }

  @override
  void addSeenNotifIds(String instanceId, Iterable<String> ids) {
    final clean = _normalizeKeys(ids);
    _insertSeen(instanceId, clean);
    _clearLocalDueForKeys(instanceId, clean);
  }

  @override
  bool markSeenIfValid({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
  }) {
    if (!_isValid(instanceId, expectedEpoch)) return false;
    final clean = _normalizeKeys(keys);
    _insertSeen(instanceId, clean);
    _clearLocalDueForKeys(instanceId, clean);
    return true;
  }

  @override
  bool recordLocalDueReminder({
    required String instanceId,
    required String taskId,
    required String dedupeKey,
    required int dueAtMs,
    required int fireAtMs,
    required int expectedEpoch,
  }) {
    final cleanTask = taskId.trim();
    final cleanKey = dedupeKey.trim();
    if (instanceId.isEmpty || cleanTask.isEmpty || cleanKey.isEmpty) {
      return false;
    }
    if (!_isValid(instanceId, expectedEpoch)) return false;
    if ((_seen[instanceId] ?? const <String>[]).contains(cleanKey)) {
      return false;
    }
    _localDueReminders.putIfAbsent(
      instanceId,
      () => <String, LocalDueReminderEntry>{},
    )[cleanTask] = LocalDueReminderEntry(
      taskId: cleanTask,
      dedupeKey: cleanKey,
      dueAtMs: dueAtMs,
      fireAtMs: fireAtMs,
    );
    return true;
  }

  @override
  LocalDueReminderEntry? getLocalDueReminder({
    required String instanceId,
    required String taskId,
  }) => _localDueReminders[instanceId]?[taskId.trim()];

  @override
  void removeLocalDueReminder({
    required String instanceId,
    required String taskId,
    String? onlyIfDedupeKey,
    bool promoteIfFired = false,
  }) {
    final map = _localDueReminders[instanceId];
    if (map == null) return;
    final cleanTask = taskId.trim();
    final entry = map[cleanTask];
    if (entry == null) return;
    final cleanOnly = onlyIfDedupeKey?.trim();
    if (cleanOnly != null && cleanOnly.isNotEmpty && entry.dedupeKey != cleanOnly) {
      return;
    }
    if (promoteIfFired && entry.fireAtMs <= _nowMs()) {
      _insertSeen(instanceId, <String>[entry.dedupeKey]);
    }
    map.remove(cleanTask);
  }

  @override
  void clearInstance(String instanceId, {bool clearAuthBlock = false}) {
    _seen.remove(instanceId);
    _inFlight.remove(instanceId);
    _localDueReminders.remove(instanceId);
    if (clearAuthBlock) {
      _blockedInstances.remove(instanceId);
    }
  }

  @override
  DeliveryClaimResult tryClaimDelivery({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
    Duration lease = const Duration(seconds: 30),
  }) {
    final cleanKeys = _normalizeKeys(keys);
    if (cleanKeys.isEmpty || !_isValid(instanceId, expectedEpoch)) {
      return const DeliveryClaimResult(
        status: DeliveryClaimStatus.invalidSession,
      );
    }
    final nowMs = _nowMs();
    _pruneExpired(nowMs);
    final seenSet = (_seen[instanceId] ?? const <String>[]).toSet();
    if (cleanKeys.any(seenSet.contains)) {
      _insertSeen(instanceId, cleanKeys);
      _clearLocalDueForKeys(instanceId, cleanKeys);
      return const DeliveryClaimResult(status: DeliveryClaimStatus.alreadySeen);
    }
    final localMap = _localDueReminders[instanceId];
    if (localMap != null &&
        localMap.values.any(
          (e) => cleanKeys.contains(e.dedupeKey) && e.fireAtMs <= nowMs,
        )) {
      _insertSeen(instanceId, cleanKeys);
      _clearLocalDueForKeys(instanceId, cleanKeys);
      return const DeliveryClaimResult(status: DeliveryClaimStatus.alreadySeen);
    }
    final instFlight = _inFlight.putIfAbsent(
      instanceId,
      () => <String, ({String token, int expiresAtMs})>{},
    );
    for (final key in cleanKeys) {
      final existing = instFlight[key];
      if (existing != null) {
        for (final alias in cleanKeys) {
          instFlight.putIfAbsent(alias, () => existing);
        }
        return DeliveryClaimResult(
          status: DeliveryClaimStatus.inFlight,
          claimToken: existing.token,
        );
      }
    }
    final token = _uuid.v4();
    final record = (token: token, expiresAtMs: nowMs + lease.inMilliseconds);
    for (final key in cleanKeys) {
      instFlight[key] = record;
    }
    return DeliveryClaimResult(
      status: DeliveryClaimStatus.claimed,
      claimToken: token,
    );
  }

  @override
  void completeClaim({
    required String instanceId,
    required String claimToken,
    required Iterable<String> keys,
    required int expectedEpoch,
    required bool succeeded,
  }) {
    final instFlight = _inFlight[instanceId];
    final aliasKeys = <String>[];
    if (instFlight != null) {
      instFlight.removeWhere((k, v) {
        if (v.token == claimToken) {
          aliasKeys.add(k);
          return true;
        }
        return false;
      });
    }
    final allKeys = _normalizeKeys(<String>[...keys, ...aliasKeys]);
    if (succeeded && _isValid(instanceId, expectedEpoch)) {
      _insertSeen(instanceId, allKeys);
      _clearLocalDueForKeys(instanceId, allKeys);
    }
  }

  @override
  void close() {}
}

/// Attempts to open the shared cross-engine SQLite WAL store under application
/// support storage (respecting Windows portable storage redirects). Returns
/// `null` on native platforms when the shared database cannot be opened so
/// headless background callers can fail closed instead of falling back to
/// per-engine memory storage.
Future<NotificationSyncStore?> tryOpenSharedNotificationSyncStore({
  DateTime Function()? clock,
  Future<String> Function()? pathResolver,
}) async {
  if (kIsWeb) {
    return MemoryNotificationSyncStore(clock: clock);
  }
  try {
    final filePath = pathResolver != null
        ? await pathResolver()
        : p.join(
            (await getApplicationSupportDirectory()).path,
            'oncue_notification_sync.sqlite',
          );
    return SqliteNotificationSyncStore.openFile(filePath, clock: clock);
  } catch (_) {
    return null;
  }
}

/// Opens the shared cross-engine SQLite WAL store for the foreground UI,
/// falling back to an in-memory store on failure while leaving legacy
/// `SharedPreferences` backups untouched until shared storage recovers.
Future<NotificationSyncStore> openDefaultNotificationSyncStore({
  DateTime Function()? clock,
}) async {
  return await tryOpenSharedNotificationSyncStore(clock: clock) ??
      MemoryNotificationSyncStore(clock: clock);
}

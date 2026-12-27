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

enum DeliveryClaimStatus { claimed, alreadySeen, inFlight, invalidSession }

class DeliveryClaimResult {
  const DeliveryClaimResult({required this.status, this.claimToken});

  final DeliveryClaimStatus status;
  final String? claimToken;
}

/// Cross-engine persistent store synchronizing session epoch, seen notification
/// IDs, and short-lived in-flight delivery claims across the foreground UI
/// engine and headless background engines (Android WorkManager / iOS
/// `BGAppRefreshTask`).
abstract class NotificationSyncStore {
  void ensureInitialized({String? activeInstanceId});

  SyncSessionSnapshot readSessionSnapshot();

  bool isSessionValid({
    required String instanceId,
    required int expectedEpoch,
  });

  int bumpSession({
    String? activeInstanceId,
    bool updateActiveInstance = false,
    String? clearInstanceId,
  });

  Set<String> loadSeenNotifIds(String instanceId);

  void replaceSeenNotifIds(String instanceId, Iterable<String> ids);

  void addSeenNotifIds(String instanceId, Iterable<String> ids);

  bool markSeenIfValid({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
  });

  void clearInstance(String instanceId);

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

  static SqliteNotificationSyncStore openFile(
    String filePath, {
    DateTime Function()? clock,
  }) {
    final file = File(filePath);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    final db = sqlite3.open(filePath);
    db.execute('PRAGMA busy_timeout = 5000;');
    db.execute('PRAGMA journal_mode = WAL;');
    db.execute('PRAGMA synchronous = NORMAL;');
    final store = SqliteNotificationSyncStore._(db, clock);
    store._createSchema();
    return store;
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

  bool _checkStateValid(
    SyncSessionSnapshot state, {
    required String instanceId,
    required int expectedEpoch,
  }) {
    if (state.sessionEpoch != expectedEpoch) return false;
    if (state.initialized && state.activeInstanceId != instanceId) {
      return false;
    }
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
  }) {
    if (_closed) return 0;
    final cleanActive = (activeInstanceId != null && activeInstanceId.isNotEmpty)
        ? activeInstanceId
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
      if (clearInstanceId != null && clearInstanceId.isNotEmpty) {
        _db.execute(
          'DELETE FROM seen_notifications WHERE instance_id = ?;',
          <Object?>[clearInstanceId],
        );
        _db.execute(
          'DELETE FROM inflight_notifications WHERE instance_id = ?;',
          <Object?>[clearInstanceId],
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
  void replaceSeenNotifIds(String instanceId, Iterable<String> ids) {
    if (_closed || instanceId.isEmpty) return;
    final cleanKeys = _normalizeKeys(ids);
    _inImmediateTx(() {
      _db.execute(
        'DELETE FROM seen_notifications WHERE instance_id = ?;',
        <Object?>[instanceId],
      );
      _insertSeenKeys(instanceId, cleanKeys, _nowMs());
    });
  }

  @override
  void addSeenNotifIds(String instanceId, Iterable<String> ids) {
    if (_closed || instanceId.isEmpty) return;
    final cleanKeys = _normalizeKeys(ids);
    if (cleanKeys.isEmpty) return;
    _inImmediateTx(() {
      _insertSeenKeys(instanceId, cleanKeys, _nowMs());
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
      return true;
    });
  }

  @override
  void clearInstance(String instanceId) {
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
  final Map<String, List<String>> _seen = <String, List<String>>{};
  final Map<String, Map<String, ({String token, int expiresAtMs})>> _inFlight =
      <String, Map<String, ({String token, int expiresAtMs})>>{};

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  bool _isValid(String instanceId, int expectedEpoch) {
    if (_sessionEpoch != expectedEpoch) return false;
    if (_initialized && _activeInstanceId != instanceId) return false;
    return true;
  }

  void _pruneExpired(int nowMs) {
    for (final entries in _inFlight.values) {
      entries.removeWhere((_, v) => v.expiresAtMs <= nowMs);
    }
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
      _seen[instanceId] = list.sublist(
        list.length - _kMaxSeenNotificationsPerInstance,
      );
    }
  }

  @override
  void ensureInitialized({String? activeInstanceId}) {
    if (!_initialized) {
      _initialized = true;
      _activeInstanceId =
          (activeInstanceId != null && activeInstanceId.isNotEmpty)
          ? activeInstanceId
          : null;
    }
  }

  @override
  SyncSessionSnapshot readSessionSnapshot() => SyncSessionSnapshot(
    sessionEpoch: _sessionEpoch,
    activeInstanceId: _activeInstanceId,
    initialized: _initialized,
  );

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
  }) {
    _sessionEpoch++;
    _initialized = true;
    if (updateActiveInstance) {
      _activeInstanceId =
          (activeInstanceId != null && activeInstanceId.isNotEmpty)
          ? activeInstanceId
          : null;
    }
    _pruneExpired(_nowMs());
    if (clearInstanceId != null && clearInstanceId.isNotEmpty) {
      _seen.remove(clearInstanceId);
      _inFlight.remove(clearInstanceId);
    }
    return _sessionEpoch;
  }

  @override
  Set<String> loadSeenNotifIds(String instanceId) =>
      (_seen[instanceId] ?? const <String>[]).toSet();

  @override
  void replaceSeenNotifIds(String instanceId, Iterable<String> ids) {
    _seen[instanceId] = _normalizeKeys(ids);
    if (_seen[instanceId]!.length > _kMaxSeenNotificationsPerInstance) {
      _seen[instanceId] = _seen[instanceId]!.sublist(
        _seen[instanceId]!.length - _kMaxSeenNotificationsPerInstance,
      );
    }
  }

  @override
  void addSeenNotifIds(String instanceId, Iterable<String> ids) {
    _insertSeen(instanceId, _normalizeKeys(ids));
  }

  @override
  bool markSeenIfValid({
    required String instanceId,
    required Iterable<String> keys,
    required int expectedEpoch,
  }) {
    if (!_isValid(instanceId, expectedEpoch)) return false;
    _insertSeen(instanceId, _normalizeKeys(keys));
    return true;
  }

  @override
  void clearInstance(String instanceId) {
    _seen.remove(instanceId);
    _inFlight.remove(instanceId);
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
    }
  }

  @override
  void close() {}
}

/// Opens the shared cross-engine SQLite WAL store under application support
/// storage (respecting Windows portable storage redirects via path_provider).
Future<NotificationSyncStore> openDefaultNotificationSyncStore({
  DateTime Function()? clock,
}) async {
  if (kIsWeb) {
    return MemoryNotificationSyncStore(clock: clock);
  }
  try {
    final dir = await getApplicationSupportDirectory();
    return SqliteNotificationSyncStore.openFile(
      p.join(dir.path, 'oncue_notification_sync.sqlite'),
      clock: clock,
    );
  } catch (_) {
    return MemoryNotificationSyncStore(clock: clock);
  }
}

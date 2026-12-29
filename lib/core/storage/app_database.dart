import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/models.dart';

part 'app_database.g.dart';

class CachedCapabilities extends Table {
  TextColumn get instanceId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId};
}

class CachedScopes extends Table {
  TextColumn get instanceId => text()();
  TextColumn get scopeId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId, scopeId};
}

class CachedScopeMembers extends Table {
  TextColumn get instanceId => text()();
  TextColumn get scopeId => text()();
  TextColumn get userId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId, scopeId, userId};
}

class CachedTasks extends Table {
  TextColumn get instanceId => text()();
  TextColumn get taskId => text()();
  TextColumn get scopeId => text()();
  TextColumn get state => text()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  TextColumn get timeMode => text()();
  BoolColumn get isFlex => boolean().withDefault(const Constant(false))();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId, taskId};
}

class CachedFacts extends Table {
  TextColumn get instanceId => text()();
  TextColumn get factId => text()();
  TextColumn get scopeId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId, factId};
}

class CachedInbox extends Table {
  TextColumn get instanceId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId};
}

class CachedNotifications extends Table {
  TextColumn get instanceId => text()();
  TextColumn get notifId => text()();
  TextColumn get category => text()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {instanceId, notifId};
}

class CachedSnapshot<T> {
  const CachedSnapshot({required this.data, required this.updatedAt});

  final T data;
  final DateTime updatedAt;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'oncue_offline_cache.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

/// Instance-scoped SQLite offline read-only cache powered by Drift.
@DriftDatabase(
  tables: [
    CachedCapabilities,
    CachedScopes,
    CachedScopeMembers,
    CachedTasks,
    CachedFacts,
    CachedInbox,
    CachedNotifications,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  T? _tryDecodeJson<T>(String raw, T Function(Map<String, dynamic>) fromJson) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return fromJson(decoded);
      }
      if (decoded is Map) {
        return fromJson(decoded.map((k, v) => MapEntry(k.toString(), v)));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCapabilities(String instanceId, Capabilities caps) async {
    final now = DateTime.now().toUtc();
    await into(cachedCapabilities).insertOnConflictUpdate(
      CachedCapabilitiesCompanion.insert(
        instanceId: instanceId,
        payloadJson: jsonEncode(caps.toJson()),
        updatedAt: now,
      ),
    );
  }

  Future<CachedSnapshot<Capabilities>?> readCapabilities(
    String instanceId,
  ) async {
    final row = await (select(
      cachedCapabilities,
    )..where((t) => t.instanceId.equals(instanceId))).getSingleOrNull();
    if (row == null) return null;
    final data = _tryDecodeJson(row.payloadJson, Capabilities.fromJson);
    if (data == null) return null;
    return CachedSnapshot(data: data, updatedAt: row.updatedAt);
  }

  Future<void> replaceScopes(String instanceId, List<Scope> scopes) async {
    final now = DateTime.now().toUtc();
    await transaction(() async {
      await (delete(
        cachedScopes,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      if (scopes.isEmpty) return;
      await batch((b) {
        b.insertAll(
          cachedScopes,
          scopes
              .map(
                (s) => CachedScopesCompanion.insert(
                  instanceId: instanceId,
                  scopeId: s.scopeId,
                  payloadJson: jsonEncode(s.toJson()),
                  updatedAt: now,
                ),
              )
              .toList(),
        );
      });
    });
  }

  Future<CachedSnapshot<List<Scope>>?> readScopes(String instanceId) async {
    final rows = await (select(
      cachedScopes,
    )..where((t) => t.instanceId.equals(instanceId))).get();
    if (rows.isEmpty) return null;
    final items = <Scope>[];
    for (final r in rows) {
      final item = _tryDecodeJson(r.payloadJson, Scope.fromJson);
      if (item != null) items.add(item);
    }
    if (items.isEmpty) return null;
    return CachedSnapshot(data: items, updatedAt: rows.first.updatedAt);
  }

  Future<void> replaceScopeMembers(
    String instanceId,
    Map<String, List<ScopeMember>> membersByScope,
  ) async {
    final now = DateTime.now().toUtc();
    await transaction(() async {
      await (delete(
        cachedScopeMembers,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      final entries = <CachedScopeMembersCompanion>[];
      for (final entry in membersByScope.entries) {
        for (final m in entry.value) {
          entries.add(
            CachedScopeMembersCompanion.insert(
              instanceId: instanceId,
              scopeId: entry.key,
              userId: m.userId,
              payloadJson: jsonEncode(m.toJson()),
              updatedAt: now,
            ),
          );
        }
      }
      if (entries.isNotEmpty) {
        await batch((b) => b.insertAll(cachedScopeMembers, entries));
      }
    });
  }

  Future<CachedSnapshot<Map<String, List<ScopeMember>>>?> readMembersByScope(
    String instanceId,
  ) async {
    final rows = await (select(
      cachedScopeMembers,
    )..where((t) => t.instanceId.equals(instanceId))).get();
    if (rows.isEmpty) return null;
    final out = <String, List<ScopeMember>>{};
    for (final r in rows) {
      final member = _tryDecodeJson(r.payloadJson, ScopeMember.fromJson);
      if (member != null) {
        (out[r.scopeId] ??= <ScopeMember>[]).add(member);
      }
    }
    if (out.isEmpty) return null;
    return CachedSnapshot(data: out, updatedAt: rows.first.updatedAt);
  }

  Future<void> replaceMySchedule(
    String instanceId,
    MyScheduleResponse schedule,
  ) async {
    final now = DateTime.now().toUtc();
    await transaction(() async {
      await (delete(
        cachedTasks,
      )..where((t) => t.instanceId.equals(instanceId))).go();

      final rows = <String, CachedTasksCompanion>{};
      void putTask(TaskCard task, {required bool isFlex}) {
        rows[task.taskId] = CachedTasksCompanion.insert(
          instanceId: instanceId,
          taskId: task.taskId,
          scopeId: task.scopeId,
          state: task.state.name,
          dueAt: Value(task.dueAt?.toUtc()),
          timeMode: task.timeMode.name,
          isFlex: Value(isFlex),
          payloadJson: jsonEncode(task.toJson()),
          updatedAt: now,
        );
      }

      for (final t in schedule.scheduledTasks) {
        putTask(t, isFlex: false);
      }
      for (final t in schedule.flexTasks) {
        putTask(t, isFlex: true);
      }
      if (rows.isNotEmpty) {
        await batch((b) => b.insertAll(cachedTasks, rows.values.toList()));
      }
    });
  }

  Future<CachedSnapshot<MyScheduleResponse>?> readMySchedule(
    String instanceId,
  ) async {
    final rows = await (select(
      cachedTasks,
    )..where((t) => t.instanceId.equals(instanceId))).get();
    if (rows.isEmpty) return null;
    final scheduled = <TaskCard>[];
    final flex = <TaskCard>[];
    var latest = rows.first.updatedAt;
    var validCount = 0;
    for (final r in rows) {
      if (r.updatedAt.isAfter(latest)) latest = r.updatedAt;
      final task = _tryDecodeJson(r.payloadJson, TaskCard.fromJson);
      if (task == null) continue;
      validCount++;
      if (r.isFlex) {
        flex.add(task);
      } else {
        scheduled.add(task);
      }
    }
    if (validCount == 0) return null;
    return CachedSnapshot(
      data: MyScheduleResponse(scheduledTasks: scheduled, flexTasks: flex),
      updatedAt: latest,
    );
  }

  Future<void> saveTask(String instanceId, TaskCard task) async {
    final now = DateTime.now().toUtc();
    await into(cachedTasks).insertOnConflictUpdate(
      CachedTasksCompanion.insert(
        instanceId: instanceId,
        taskId: task.taskId,
        scopeId: task.scopeId,
        state: task.state.name,
        dueAt: Value(task.dueAt?.toUtc()),
        timeMode: task.timeMode.name,
        isFlex: Value(task.timeMode == TimeMode.flexible),
        payloadJson: jsonEncode(task.toJson()),
        updatedAt: now,
      ),
    );
  }

  Future<void> updateCachedTaskIfPresent(
    String instanceId,
    TaskCard task,
  ) async {
    final existing =
        await (select(cachedTasks)..where(
              (t) =>
                  t.instanceId.equals(instanceId) &
                  t.taskId.equals(task.taskId),
            ))
            .getSingleOrNull();
    if (existing == null) return;
    final now = DateTime.now().toUtc();
    await (update(cachedTasks)..where(
          (t) =>
              t.instanceId.equals(instanceId) & t.taskId.equals(task.taskId),
        ))
        .write(
          CachedTasksCompanion(
            scopeId: Value(task.scopeId),
            state: Value(task.state.name),
            dueAt: Value(task.dueAt?.toUtc()),
            timeMode: Value(task.timeMode.name),
            isFlex: Value(task.timeMode == TimeMode.flexible),
            payloadJson: Value(jsonEncode(task.toJson())),
            updatedAt: Value(now),
          ),
        );
  }

  Future<CachedSnapshot<TaskCard>?> readTaskById(
    String instanceId,
    String taskId,
  ) async {
    final row =
        await (select(cachedTasks)..where(
              (t) => t.instanceId.equals(instanceId) & t.taskId.equals(taskId),
            ))
            .getSingleOrNull();
    if (row != null) {
      final task = _tryDecodeJson(row.payloadJson, TaskCard.fromJson);
      if (task != null) {
        return CachedSnapshot(data: task, updatedAt: row.updatedAt);
      }
    }
    final inbox = await readInbox(instanceId);
    if (inbox != null) {
      final all = <TaskCard>[
        ...inbox.data.cancelledNotices,
        ...inbox.data.conflicts,
        ...inbox.data.pendingConfirm,
        ...inbox.data.slotRequests,
      ];
      for (final task in all) {
        if (task.taskId == taskId) {
          return CachedSnapshot(data: task, updatedAt: inbox.updatedAt);
        }
      }
    }
    return null;
  }

  Future<void> saveInbox(String instanceId, MyInboxResponse inbox) async {
    final now = DateTime.now().toUtc();
    await into(cachedInbox).insertOnConflictUpdate(
      CachedInboxCompanion.insert(
        instanceId: instanceId,
        payloadJson: jsonEncode(inbox.toJson()),
        updatedAt: now,
      ),
    );
  }

  Future<CachedSnapshot<MyInboxResponse>?> readInbox(String instanceId) async {
    final row = await (select(
      cachedInbox,
    )..where((t) => t.instanceId.equals(instanceId))).getSingleOrNull();
    if (row == null) return null;
    final inbox = _tryDecodeJson(row.payloadJson, MyInboxResponse.fromJson);
    if (inbox == null) return null;
    return CachedSnapshot(data: inbox, updatedAt: row.updatedAt);
  }

  Future<void> replaceFacts(
    String instanceId,
    List<CanonicalFact> facts,
  ) async {
    final now = DateTime.now().toUtc();
    await transaction(() async {
      await (delete(
        cachedFacts,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      if (facts.isEmpty) return;
      await batch((b) {
        b.insertAll(
          cachedFacts,
          facts
              .map(
                (f) => CachedFactsCompanion.insert(
                  instanceId: instanceId,
                  factId: f.factId,
                  scopeId: f.scopeId,
                  payloadJson: jsonEncode(f.toJson()),
                  updatedAt: now,
                ),
              )
              .toList(),
        );
      });
    });
  }

  Future<CachedSnapshot<List<CanonicalFact>>?> readFacts(
    String instanceId,
  ) async {
    final rows = await (select(
      cachedFacts,
    )..where((t) => t.instanceId.equals(instanceId))).get();
    if (rows.isEmpty) return null;
    final items = <CanonicalFact>[];
    for (final r in rows) {
      final item = _tryDecodeJson(r.payloadJson, CanonicalFact.fromJson);
      if (item != null) items.add(item);
    }
    if (items.isEmpty) return null;
    return CachedSnapshot(data: items, updatedAt: rows.first.updatedAt);
  }

  Future<void> replaceNotifications(
    String instanceId,
    List<UserNotificationItem> items,
  ) async {
    final now = DateTime.now().toUtc();
    await transaction(() async {
      await (delete(
        cachedNotifications,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      if (items.isEmpty) return;
      await batch((b) {
        b.insertAll(
          cachedNotifications,
          items
              .map(
                (n) => CachedNotificationsCompanion.insert(
                  instanceId: instanceId,
                  notifId: n.notifId,
                  category: n.category.apiValue,
                  isRead: Value(n.read),
                  createdAt: Value(n.createdAt?.toUtc()),
                  payloadJson: jsonEncode(n.toJson()),
                  updatedAt: now,
                ),
              )
              .toList(),
        );
      });
    });
  }

  Future<CachedSnapshot<NotificationsResponse>?> readNotifications(
    String instanceId,
  ) async {
    final rows =
        await (select(cachedNotifications)
              ..where((t) => t.instanceId.equals(instanceId))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    if (rows.isEmpty) return null;
    final items = <UserNotificationItem>[];
    for (final r in rows) {
      final item = _tryDecodeJson(r.payloadJson, UserNotificationItem.fromJson);
      if (item != null) items.add(item);
    }
    if (items.isEmpty) return null;
    final unread = items.where((n) => !n.read).length;
    return CachedSnapshot(
      data: NotificationsResponse(
        items: items,
        unreadCount: unread,
        total: items.length,
      ),
      updatedAt: rows.first.updatedAt,
    );
  }

  Future<void> clearInstance(String instanceId) async {
    await transaction(() async {
      await (delete(
        cachedCapabilities,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      await (delete(
        cachedScopes,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      await (delete(
        cachedScopeMembers,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      await (delete(
        cachedTasks,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      await (delete(
        cachedFacts,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      await (delete(
        cachedInbox,
      )..where((t) => t.instanceId.equals(instanceId))).go();
      await (delete(
        cachedNotifications,
      )..where((t) => t.instanceId.equals(instanceId))).go();
    });
  }
}

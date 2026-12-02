import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/oncue_theme.dart';

const List<String> kIanaTimezoneOptions = [
  'Asia/Shanghai',
  'Asia/Hong_Kong',
  'Asia/Taipei',
  'Asia/Singapore',
  'Asia/Tokyo',
  'UTC',
  'Europe/London',
  'Europe/Berlin',
  'America/New_York',
  'America/Los_Angeles',
];

const List<String> _kWeekdayLabels = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];

String _weekdayLabel(DateTime dt) => _kWeekdayLabels[dt.weekday % 7];

class WeekDayInfo {
  const WeekDayInfo({
    required this.isoDate,
    required this.shortLabel,
    required this.dateLabel,
    required this.fullLabel,
    required this.isToday,
    required this.dateObj,
  });

  final String isoDate;
  final String shortLabel;
  final String dateLabel;
  final String fullLabel;
  final bool isToday;
  final DateTime dateObj;
}

String toLocalDateKey(DateTime dt) {
  final local = dt.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime getMondayOfWeek(DateTime ref, int weekOffset) {
  final local = ref.toLocal();
  final base = DateTime(local.year, local.month, local.day);
  final diffToMon = 1 - base.weekday;
  return base.add(Duration(days: diffToMon + weekOffset * 7));
}

List<WeekDayInfo> getWeekDays(int weekOffset, {DateTime? now}) {
  final current = (now ?? DateTime.now()).toLocal();
  final todayKey = toLocalDateKey(current);
  final monday = getMondayOfWeek(current, weekOffset);
  return List.generate(7, (i) {
    final d = monday.add(Duration(days: i));
    final isoDate = toLocalDateKey(d);
    final shortLabel = _weekdayLabel(d);
    final dateLabel =
        '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
    final fullLabel = '$shortLabel · ${d.month}月${d.day}日';
    return WeekDayInfo(
      isoDate: isoDate,
      shortLabel: shortLabel,
      dateLabel: dateLabel,
      fullLabel: fullLabel,
      isToday: isoDate == todayKey,
      dateObj: d,
    );
  });
}

class DayHeading {
  const DayHeading({required this.title, required this.isToday});

  final String title;
  final bool isToday;
}

DayHeading formatDayHeading(String isoDateKey, {DateTime? now}) {
  if (isoDateKey == 'TBD') {
    return const DayHeading(title: '待定时间', isToday: false);
  }
  final cur = (now ?? DateTime.now()).toLocal();
  final todayKey = toLocalDateKey(cur);
  final tomorrowKey = toLocalDateKey(
    DateTime(cur.year, cur.month, cur.day).add(const Duration(days: 1)),
  );
  final parts = isoDateKey.split('-').map(int.parse).toList();
  final dateObj = DateTime(parts[0], parts[1], parts[2]);
  final wd = _weekdayLabel(dateObj);
  if (isoDateKey == todayKey) {
    return DayHeading(
      title: '今天 · $wd · ${dateObj.month}月${dateObj.day}日',
      isToday: true,
    );
  }
  if (isoDateKey == tomorrowKey) {
    return DayHeading(
      title: '明天 · $wd · ${dateObj.month}月${dateObj.day}日',
      isToday: false,
    );
  }
  return DayHeading(
    title: '$wd · ${dateObj.month}月${dateObj.day}日',
    isToday: false,
  );
}

String formatTimeRange(DateTime? dueAt, int durationMin, TimeMode timeMode) {
  if (timeMode == TimeMode.flexible) return '本周弹性';
  if (dueAt == null || timeMode == TimeMode.tbd) return '待定';
  final start = dueAt.toLocal();
  final sh = start.hour.toString().padLeft(2, '0');
  final sm = start.minute.toString().padLeft(2, '0');
  if (durationMin <= 60) return '$sh:$sm';
  final end = start.add(Duration(minutes: durationMin));
  final eh = end.hour.toString().padLeft(2, '0');
  final em = end.minute.toString().padLeft(2, '0');
  return '$sh:$sm–$eh:$em';
}

String formatShortDateTime(DateTime? dt) {
  if (dt == null) return '待定';
  final d = dt.toLocal();
  final wd = _weekdayLabel(d);
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.month}/${d.day} $wd $hh:$mm';
}

class DayTaskGroup {
  const DayTaskGroup({required this.dayKey, required this.items});

  final String dayKey;
  final List<TaskCard> items;
}

List<DayTaskGroup> groupTasksByDay(List<TaskCard> tasks) {
  final sorted = [...tasks]
    ..sort((a, b) {
      final ta = a.dueAt?.millisecondsSinceEpoch ?? 0x7fffffffffffffff;
      final tb = b.dueAt?.millisecondsSinceEpoch ?? 0x7fffffffffffffff;
      return ta.compareTo(tb);
    });

  final groups = <String, List<TaskCard>>{};
  for (final t in sorted) {
    final key = (t.dueAt != null && t.timeMode != TimeMode.tbd)
        ? toLocalDateKey(t.dueAt!)
        : 'TBD';
    (groups[key] ??= []).add(t);
  }
  return groups.entries
      .map((e) => DayTaskGroup(dayKey: e.key, items: e.value))
      .toList();
}

class DayLaneInfo {
  const DayLaneInfo({required this.lane, required this.laneCount});

  final int lane;
  final int laneCount;
}

class _Interval {
  const _Interval(this.taskId, this.startMin, this.endMin);

  final String taskId;
  final int startMin;
  final int endMin;
}

Map<String, DayLaneInfo> computeDayLanes(List<TaskCard> dayTasks) {
  final result = <String, DayLaneInfo>{};
  final intervals = dayTasks
      .where((t) => t.dueAt != null)
      .map((t) {
        final dt = t.dueAt!.toLocal();
        final startMin = dt.hour * 60 + dt.minute;
        final endMin = max<int>(
          startMin + 15,
          startMin + max<int>(15, t.durationMinutes),
        );
        return _Interval(t.taskId, startMin, endMin);
      })
      .toList()
    ..sort((a, b) {
      final c1 = a.startMin.compareTo(b.startMin);
      if (c1 != 0) return c1;
      final c2 = b.endMin.compareTo(a.endMin);
      if (c2 != 0) return c2;
      return a.taskId.compareTo(b.taskId);
    });

  if (intervals.isEmpty) return result;

  final clusters = <List<_Interval>>[];
  var current = <_Interval>[intervals.first];
  var clusterEnd = intervals.first.endMin;

  for (var i = 1; i < intervals.length; i++) {
    final item = intervals[i];
    if (item.startMin < clusterEnd) {
      current.add(item);
      clusterEnd = max(clusterEnd, item.endMin);
    } else {
      clusters.add(current);
      current = [item];
      clusterEnd = item.endMin;
    }
  }
  clusters.add(current);

  for (final cluster in clusters) {
    final laneEnds = <int>[];
    final assigned = <({String taskId, int lane})>[];

    for (final item in cluster) {
      var laneIdx = laneEnds.indexWhere((end) => end <= item.startMin);
      if (laneIdx == -1) {
        laneIdx = laneEnds.length;
        laneEnds.add(item.endMin);
      } else {
        laneEnds[laneIdx] = item.endMin;
      }
      assigned.add((taskId: item.taskId, lane: laneIdx));
    }

    final laneCount = max(1, laneEnds.length);
    for (final a in assigned) {
      result[a.taskId] = DayLaneInfo(lane: a.lane, laneCount: laneCount);
    }
  }

  return result;
}

bool canAcceptTask(
  TaskCard task,
  String currentUserId,
  Map<String, ScopeMember> membersMap,
) {
  if (task.state != TaskState.pendingConfirm) return false;
  if (task.pendingHandoffTo != null) {
    return task.pendingHandoffTo == currentUserId;
  }
  return task.assigneeId == currentUserId ||
      task.assigneeId == 'UNASSIGNED' ||
      task.scopeId.startsWith('personal/') ||
      membersMap[task.assigneeId]?.status == MemberStatus.shadow;
}

bool canQuickRescheduleTask(
  TaskCard task,
  String currentUserId,
  Map<String, ScopeMember> membersMap,
) {
  if (task.state == TaskState.done ||
      task.state == TaskState.cancelledNotice) {
    return false;
  }
  return task.assigneeId == currentUserId ||
      task.scopeId.startsWith('personal/') ||
      membersMap[task.assigneeId]?.status == MemberStatus.shadow;
}

enum TaskTimingKind { inProgress, overdue, dueSoon }

class TaskTimingStatus {
  const TaskTimingStatus({required this.kind, required this.label});

  final TaskTimingKind kind;
  final String label;
}

TaskTimingStatus? getTaskTimingStatus(
  TaskCard task,
  DateTime now, {
  int dueSoonMinutes = 120,
}) {
  if (task.dueAt == null ||
      task.timeMode != TimeMode.exact ||
      task.state == TaskState.done ||
      task.state == TaskState.cancelledNotice) {
    return null;
  }
  final startMs = task.dueAt!.millisecondsSinceEpoch;
  final endMs = startMs + max(15, task.durationMinutes) * 60000;
  final nowMs = now.millisecondsSinceEpoch;
  if (nowMs >= endMs) {
    return const TaskTimingStatus(
      kind: TaskTimingKind.overdue,
      label: '已逾期',
    );
  }
  if (nowMs >= startMs) {
    return const TaskTimingStatus(
      kind: TaskTimingKind.inProgress,
      label: '进行中',
    );
  }
  if (dueSoonMinutes > 0 && startMs - nowMs <= dueSoonMinutes * 60000) {
    return const TaskTimingStatus(
      kind: TaskTimingKind.dueSoon,
      label: '即将开始',
    );
  }
  return null;
}

class TaskStateMeta {
  const TaskStateMeta({
    required this.label,
    required this.color,
    required this.badgeBackground,
  });

  final String label;
  final Color color;
  final Color badgeBackground;

  static TaskStateMeta of(TaskState state, OnCueColors c) {
    switch (state) {
      case TaskState.pendingConfirm:
        return TaskStateMeta(
          label: '待确认',
          color: c.confirm,
          badgeBackground: c.confirmSoft,
        );
      case TaskState.waiting:
        return TaskStateMeta(
          label: '等待前置',
          color: c.inkMuted,
          badgeBackground: c.surfaceSubtle,
        );
      case TaskState.ready:
        return TaskStateMeta(
          label: '可执行',
          color: c.ready,
          badgeBackground: c.readySoft,
        );
      case TaskState.conflict:
        return TaskStateMeta(
          label: '排期冲突',
          color: c.warn,
          badgeBackground: c.warnSoft,
        );
      case TaskState.done:
        return TaskStateMeta(
          label: '已完成',
          color: c.inkFaint,
          badgeBackground: c.surfaceSubtle,
        );
      case TaskState.cancelledNotice:
        return TaskStateMeta(
          label: '已取消',
          color: c.danger,
          badgeBackground: c.dangerSoft,
        );
    }
  }
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

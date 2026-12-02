import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/utils/date_utils.dart';
import 'package:oncue_client/core/utils/text_width.dart';

void main() {
  group('visualWidth', () {
    test('counts CJK characters as 2 units and ASCII as 1 unit', () {
      expect(visualWidth('Check API logs'), 14);
      expect(visualWidth('测场地投影仪'), 12);
      expect(visualWidth('准备 Q4 复盘会议PPT'), 19);
      expect(visualWidth('一二三四五六七八九十十一十二十三十四'), 36);
    });
  });

  group('date_utils', () {
    test('groups tasks by local date and TBD bucket', () {
      final t1 = TaskCard(
        taskId: 't_1',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Morning',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 3, 9, 30),
      );
      const t2 = TaskCard(
        taskId: 't_2',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Unscheduled',
        timeMode: TimeMode.tbd,
      );
      final groups = groupTasksByDay([t2, t1]);
      expect(groups.length, 2);
      expect(groups[0].dayKey, '2026-12-03');
      expect(groups[1].dayKey, 'TBD');
    });

    test('computes side-by-side lanes for overlapping tasks', () {
      final a = TaskCard(
        taskId: 't_a',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'A',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 3, 10, 0),
        durationMinutes: 60,
      );
      final b = TaskCard(
        taskId: 't_b',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'B',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 3, 10, 30),
        durationMinutes: 60,
      );
      final c = TaskCard(
        taskId: 't_c',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'C',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 3, 14, 0),
        durationMinutes: 30,
      );
      final lanes = computeDayLanes([a, b, c]);
      expect(lanes['t_a']!.laneCount, 2);
      expect(lanes['t_b']!.laneCount, 2);
      expect(lanes['t_a']!.lane, isNot(lanes['t_b']!.lane));
      expect(lanes['t_c']!.laneCount, 1);
      expect(lanes['t_c']!.lane, 0);
    });

    test('evaluates task timing status accurately', () {
      final now = DateTime(2026, 12, 3, 10, 15);
      final overdue = TaskCard(
        taskId: 't_over',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Overdue',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 3, 8, 0),
        durationMinutes: 60,
      );
      final inProgress = overdue.copyWith(
        taskId: 't_now',
        dueAt: DateTime(2026, 12, 3, 10, 0),
      );
      final dueSoon = overdue.copyWith(
        taskId: 't_soon',
        dueAt: DateTime(2026, 12, 3, 11, 0),
      );
      expect(getTaskTimingStatus(overdue, now)?.kind, TaskTimingKind.overdue);
      expect(
        getTaskTimingStatus(inProgress, now)?.kind,
        TaskTimingKind.inProgress,
      );
      expect(getTaskTimingStatus(dueSoon, now)?.kind, TaskTimingKind.dueSoon);
    });
  });
}

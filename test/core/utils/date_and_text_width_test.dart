import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/utils/date_utils.dart';
import 'package:oncue_client/core/utils/formatters.dart';
import 'package:oncue_client/core/utils/task_rules.dart';
import 'package:oncue_client/core/utils/text_width.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  setUpAll(ensureTestDateFormatting);
  const zhLocale = Locale('zh', 'CN');
  final zh = lookupAppL10n(zhLocale);
  group('visualWidth', () {
    test('counts CJK characters as 2 units and ASCII as 1 unit', () {
      expect(visualWidth('Check API logs'), 14);
      expect(visualWidth('测场地投影仪'), 12);
      expect(visualWidth('准备 Q4 复盘会议PPT'), 19);
      expect(visualWidth('一二三四五六七八九十十一十二十三十四'), 36);
    });
  });

  group('date_utils', () {
    test('short ranges are optional on same day and always shown across midnight', () {
      final sameDay = DateTime(2026, 12, 25, 10, 15);
      expect(formatTimeRange(sameDay, 30, TimeMode.exact), '10:15');
      expect(
        formatTimeRange(sameDay, 30, TimeMode.exact, showShortRanges: true),
        '10:15–10:45',
      );
      expect(
        formatTimeRange(sameDay, 60, TimeMode.exact, showShortRanges: true),
        '10:15',
      );

      final midnightEnd = DateTime(2026, 12, 25, 22, 0);
      expect(formatTimeRange(midnightEnd, 120, TimeMode.exact), '22:00–24:00');

      final start = DateTime(2026, 12, 25, 23, 45);
      expect(formatTimeRange(start, 30, TimeMode.exact), '23:45–+1d 00:15');
      expect(
        formatTimeRange(start, 30, TimeMode.exact, locale: zhLocale, l10n: zh),
        '23:45–次日 00:15',
      );
      expect(
        formatTimeRange(start, 60, TimeMode.exact, showShortRanges: true),
        '23:45–+1d 00:45',
      );
      expect(
        formatClockRangeFromMinutes(23 * 60, 180, locale: zhLocale, l10n: zh),
        '23:00–次日 02:00',
      );
    });

    test('projects overnight tasks across local midnight and week boundaries without zero-length tail', () {
      final exactMidnight = TaskCard(
        taskId: 't_mid',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Until midnight',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 28, 22, 0),
        durationMinutes: 120,
      );
      final midSegs = projectTaskToDaySegments(exactMidnight);
      expect(midSegs.length, 1);
      expect(midSegs.first.startMin, 22 * 60);
      expect(midSegs.first.endMin, 1440);
      expect(midSegs.first.continuesAfter, isFalse);

      final night = TaskCard(
        taskId: 't_night',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Night cutover',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 28, 23, 0),
        durationMinutes: 180,
      );
      final early = TaskCard(
        taskId: 't_early',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Check alerts',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 29, 1, 0),
        durationMinutes: 60,
      );
      final day2 = projectTasksToWeekSegments(
        [night, early],
        {'2026-12-29'},
      )['2026-12-29']!;
      expect(day2.length, 2);
      final lanes = computeSegmentLanes(day2);
      expect(lanes['t_night@2026-12-29']!.laneCount, 2);
      expect(lanes['t_early@2026-12-29']!.laneCount, 2);
      expect(
        lanes['t_night@2026-12-29']!.lane,
        isNot(lanes['t_early@2026-12-29']!.lane),
      );

      final sunNight = TaskCard(
        taskId: 't_sun',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'Sunday night',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 27, 23, 0),
        durationMinutes: 180,
      );
      final nextWeek = projectTasksToWeekSegments(
        [sunNight],
        {'2026-12-28'},
      )['2026-12-28']!;
      expect(nextWeek.length, 1);
      expect(nextWeek.first.continuesBefore, isTrue);
      expect(nextWeek.first.endMin, 120);
    });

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

    test('formats diff labels, values, bytes, minutes and today stamp consistently with Web', () {
      expect(formatDiffFieldLabel('due_at', l10n: zh), '交付时间');
      expect(formatDiffFieldLabel('duration_minutes', l10n: zh), '预计耗时');
      expect(formatDiffFieldLabel('rigidity', l10n: zh), '日程锁定');
      expect(formatDiffFieldLabel('assignee_id', l10n: zh), '负责人');
      expect(
        formatDiffFieldLabel('custom_unknown', l10n: zh),
        'custom_unknown',
      );

      expect(
        formatDiffValue('time_mode', 'EXACT', l10n: zh, locale: zhLocale),
        '指定时间',
      );
      expect(
        formatDiffValue('time_mode', 'FLEXIBLE', l10n: zh, locale: zhLocale),
        '本周弹性',
      );
      expect(
        formatDiffValue('rigidity', 'HARD_LOCK', l10n: zh, locale: zhLocale),
        '已锁定',
      );
      expect(
        formatDiffValue('rigidity', 'NEGOTIABLE', l10n: zh, locale: zhLocale),
        '可协商',
      );
      expect(
        formatDiffValue('duration_minutes', 45, l10n: zh, locale: zhLocale),
        '45 分钟',
      );
      expect(
        formatDiffValue('deliverable', '', l10n: zh, locale: zhLocale),
        '无',
      );
      expect(
        formatDiffValue('deliverable', null, l10n: zh, locale: zhLocale),
        '无',
      );
      expect(
        formatDiffValue(
          'due_at',
          DateTime(2026, 12, 3, 9, 5).toIso8601String(),
          l10n: zh,
          locale: zhLocale,
        ),
        formatShortDateTime(DateTime(2026, 12, 3, 9, 5), locale: zhLocale),
      );
      expect(
        formatDiffValue(
          'assignee_id',
          'UNASSIGNED',
          l10n: zh,
          locale: zhLocale,
        ),
        '待指派',
      );
      expect(
        formatDiffValue(
          'assignee_id',
          'u_1',
          membersMap: const {
            'u_1': ScopeMember(
              scopeId: 'team',
              userId: 'u_1',
              displayName: 'Alice',
            ),
          },
          l10n: zh,
          locale: zhLocale,
        ),
        'Alice',
      );
      expect(
        formatDiffValue('assignee_id', 'u_missing', l10n: zh, locale: zhLocale),
        '协作者',
      );
      expect(
        formatDiffValue(
          'depends_on',
          ['t_1', 't_missing'],
          tasksMap: const {
            't_1': TaskCard(
              taskId: 't_1',
              scopeId: 'team',
              creatorId: 'u_1',
              assigneeId: 'u_1',
              state: TaskState.ready,
              title: '设计评审',
            ),
          },
          l10n: zh,
          locale: zhLocale,
        ),
        '设计评审、前置任务',
      );
      expect(
        formatDiffValue(
          'checklist',
          [' A ', '', 'B'],
          l10n: zh,
          locale: zhLocale,
        ),
        'A、B',
      );
      expect(
        formatDiffValue('depends_on', <String>[], l10n: zh, locale: zhLocale),
        '无',
      );

      expect(formatBytes(512), '512 B');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(2 * 1024 * 1024), '2.0 MB');
      expect(formatBytes(2 * 1024 * 1024, trimExactMb: true), '2 MB');
      expect(formatMinutesOfDay(545), '09:05');
      expect(
        formatTodayStamp(
          now: DateTime(2026, 12, 22, 10, 0),
          locale: zhLocale,
          l10n: zh,
        ),
        '12/22 周二',
      );
    });
  });
}

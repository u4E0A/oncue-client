import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';

class _FakeNotificationDriver implements NotificationDriver {
  final List<PlannedReminder> scheduled = [];
  final List<({int id, String title, String body, String? payload})> instant =
      [];
  final List<int> cancelled = [];
  bool clearedAll = false;
  bool exactAllowed = true;
  int instantFailuresRemaining = 0;

  @override
  void updateLocale(Locale locale) {}

  @override
  Future<void> initialize({void Function(String? payload)? onSelect}) async {}

  @override
  Future<void> schedule(PlannedReminder item) async {
    scheduled.add(item);
  }

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (instantFailuresRemaining > 0) {
      instantFailuresRemaining--;
      throw StateError('transient notification error');
    }
    instant.add((id: id, title: title, body: body, payload: payload));
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
  }

  @override
  Future<void> cancelAll() async {
    clearedAll = true;
    scheduled.clear();
  }

  @override
  Future<bool> canScheduleExactAlarms() async => exactAllowed;

  @override
  Future<void> requestExactAlarmPermission() async {
    exactAllowed = true;
  }
}

void main() {
  test('account notification actions open account settings', () {
    for (final action in ['settings_account', 'open_settings_account']) {
      expect(resolveNotificationRoute(actionType: action), '/settings');
    }
  });

  group('computeReminderSchedule', () {
    final now = DateTime(2026, 12, 3, 9, 0);

    test('schedules only future non-done exact tasks with lead time', () {
      final tasks = [
        TaskCard(
          taskId: 't_future',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'Future Task',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 14, 0),
        ),
        TaskCard(
          taskId: 't_done',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.done,
          title: 'Done Task',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 15, 0),
        ),
        const TaskCard(
          taskId: 't_tbd',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'TBD Task',
          timeMode: TimeMode.tbd,
        ),
        TaskCard(
          taskId: 't_past',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'Past Task',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 8, 30),
        ),
      ];

      final plans = computeReminderSchedule(
        tasks,
        now: now,
        dueSoonMinutes: 60,
      );
      expect(plans.length, 1);
      expect(plans.single.taskId, 't_future');
      expect(plans.single.fireAt, DateTime(2026, 12, 3, 13, 0));
    });

    test('returns empty list when dueSoonMinutes is 0 (disabled)', () {
      final tasks = [
        TaskCard(
          taskId: 't_future',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'Future Task',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 14, 0),
        ),
      ];
      expect(
        computeReminderSchedule(tasks, now: now, dueSoonMinutes: 0),
        isEmpty,
      );
    });
  });

  group('LocalReminderService', () {
    test('cancels stale reminders and schedules updated set', () async {
      final driver = _FakeNotificationDriver();
      final service = LocalReminderService(
        driver: driver,
        clock: () => DateTime(2026, 12, 3, 9, 0),
      );
      await service.initialize();

      final t1 = TaskCard(
        taskId: 't_1',
        scopeId: 'default',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: 'First',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 3, 12, 0),
      );
      final t2 = t1.copyWith(taskId: 't_2', title: 'Second');

      await service.syncDueReminders([t1], dueSoonMinutes: 30);
      expect(driver.scheduled.map((e) => e.taskId), ['t_1']);

      await service.syncDueReminders([t2], dueSoonMinutes: 30);
      expect(driver.cancelled, [stableReminderId('t_1')]);
      expect(driver.scheduled.last.taskId, 't_2');
    });

    test('sendTestNotification triggers an instant OS notification', () async {
      final driver = _FakeNotificationDriver();
      final service = LocalReminderService(
        driver: driver,
        clock: () => DateTime(2026, 12, 12, 0, 30),
        locale: const Locale('zh', 'CN'),
      );
      await service.initialize();

      final ok = await service.sendTestNotification();
      expect(ok, isTrue);
      expect(driver.instant, hasLength(1));
      expect(driver.instant.single.title, 'OnCue 通知测试');
      expect(driver.instant.single.payload, '/notifications');
    });

    test(
      'showInstantNotification retries when initial driver send fails',
      () async {
        final driver = _FakeNotificationDriver()..instantFailuresRemaining = 1;
        final service = LocalReminderService(
          driver: driver,
          clock: () => DateTime(2026, 12, 12, 0, 30),
        );
        await service.initialize();

        await service.showInstantNotification(
          dedupeKey: 'evt_retry_1',
          title: 'Retry Title',
          body: 'Retry Body',
          routePayload: '/notifications',
        );
        expect(driver.instant, isEmpty);

        await service.showInstantNotification(
          dedupeKey: 'evt_retry_1',
          title: 'Retry Title',
          body: 'Retry Body',
          routePayload: '/notifications',
        );
        expect(driver.instant, hasLength(1));
        expect(driver.instant.single.title, 'Retry Title');

        // Duplicate calls after success remain deduplicated.
        final okAfter = await service.showInstantNotification(
          dedupeKey: 'evt_retry_1',
          title: 'Retry Title',
          body: 'Retry Body',
          routePayload: '/notifications',
        );
        expect(okAfter, isTrue);
        expect(driver.instant, hasLength(1));
      },
    );

    test(
      'computeReminderSchedule restricts scope to EXACT + READY/PENDING_CONFIRM and honors quiet hours',
      () {
        final now = DateTime(2026, 12, 3, 9, 0);
        final dueSoon = DateTime(2026, 12, 3, 10, 0);
        final tasks = [
          TaskCard(
            taskId: 't_ready',
            scopeId: 's',
            creatorId: 'u',
            assigneeId: 'u',
            state: TaskState.ready,
            title: 'Ready Exact',
            timeMode: TimeMode.exact,
            dueAt: dueSoon,
          ),
          TaskCard(
            taskId: 't_pc',
            scopeId: 's',
            creatorId: 'u',
            assigneeId: 'u',
            state: TaskState.pendingConfirm,
            title: 'Pending Exact',
            timeMode: TimeMode.exact,
            dueAt: dueSoon,
          ),
          TaskCard(
            taskId: 't_wait',
            scopeId: 's',
            creatorId: 'u',
            assigneeId: 'u',
            state: TaskState.waiting,
            title: 'Waiting Exact',
            timeMode: TimeMode.exact,
            dueAt: dueSoon,
          ),
          TaskCard(
            taskId: 't_conf',
            scopeId: 's',
            creatorId: 'u',
            assigneeId: 'u',
            state: TaskState.conflict,
            title: 'Conflict Exact',
            timeMode: TimeMode.exact,
            dueAt: dueSoon,
          ),
          TaskCard(
            taskId: 't_canc',
            scopeId: 's',
            creatorId: 'u',
            assigneeId: 'u',
            state: TaskState.cancelledNotice,
            title: 'Cancelled Exact',
            timeMode: TimeMode.exact,
            dueAt: dueSoon,
          ),
          TaskCard(
            taskId: 't_flex',
            scopeId: 's',
            creatorId: 'u',
            assigneeId: 'u',
            state: TaskState.ready,
            title: 'Flex Task',
            timeMode: TimeMode.flexible,
            dueAt: dueSoon,
          ),
        ];

        final plans = computeReminderSchedule(
          tasks,
          now: now,
          dueSoonMinutes: 60,
        );
        expect(plans.map((p) => p.taskId).toSet(), {'t_ready', 't_pc'});

        // Quiet hours 22:00-09:00 defers 23:00 reminder past deadline 23:30 -> skipped.
        final nightTask = TaskCard(
          taskId: 't_night',
          scopeId: 's',
          creatorId: 'u',
          assigneeId: 'u',
          state: TaskState.ready,
          title: 'Night',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 23, 30),
        );
        expect(
          computeReminderSchedule(
            [nightTask],
            now: DateTime(2026, 12, 3, 22, 0),
            dueSoonMinutes: 60,
            quietStartMin: 22 * 60,
            quietEndMin: 9 * 60,
            workStartMin: 9 * 60,
          ),
          isEmpty,
        );
      },
    );

    test(
      'syncDueReminders does not re-schedule inside due-soon window and re-arms on reschedule',
      () async {
        var now = DateTime(2026, 12, 3, 10, 0);
        final driver = _FakeNotificationDriver();
        final service = LocalReminderService(
          driver: driver,
          clock: () => now,
        );
        await service.initialize();

        final task = TaskCard(
          taskId: 't_win',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'Noon Meeting',
          timeMode: TimeMode.exact,
          dueAt: DateTime(2026, 12, 3, 12, 0),
        );

        await service.syncDueReminders([task], dueSoonMinutes: 60);
        expect(driver.scheduled, hasLength(1));
        expect(driver.scheduled.single.fireAt, DateTime(2026, 12, 3, 11, 0));

        // Refreshes inside the window (11:10, 11:20) must NOT schedule now+5s repeats.
        now = DateTime(2026, 12, 3, 11, 10);
        await service.syncDueReminders([task], dueSoonMinutes: 60);
        now = DateTime(2026, 12, 3, 11, 20);
        await service.syncDueReminders([task], dueSoonMinutes: 60);
        expect(driver.scheduled, hasLength(1));

        // Rescheduling task to 12:30 re-arms a fresh reminder.
        final moved = task.copyWith(dueAt: DateTime(2026, 12, 3, 12, 30));
        await service.syncDueReminders([moved], dueSoonMinutes: 60);
        expect(driver.scheduled, hasLength(2));
        expect(driver.scheduled.last.fireAt, DateTime(2026, 12, 3, 11, 30));
      },
    );
  });
}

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
        await service.showInstantNotification(
          dedupeKey: 'evt_retry_1',
          title: 'Retry Title',
          body: 'Retry Body',
          routePayload: '/notifications',
        );
        expect(driver.instant, hasLength(1));
      },
    );
  });
}

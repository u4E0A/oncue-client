import 'dart:async';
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
  Completer<void>? instantGate;
  int instantCalls = 0;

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
    instantCalls++;
    if (instantGate != null) {
      await instantGate!.future;
    }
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

    test(
      'quiet-hours change reschedules pending reminder, cancels past-due, and skips already-triggered',
      () async {
        var now = DateTime.utc(2026, 12, 28, 8, 0);
        final driver = _FakeNotificationDriver();
        final service = LocalReminderService(
          driver: driver,
          clock: () => now,
        );
        await service.initialize();

        final task = TaskCard(
          taskId: 't_dnd_resched',
          scopeId: 'default',
          creatorId: 'u_1',
          assigneeId: 'u_1',
          state: TaskState.ready,
          title: 'DND Task',
          timeMode: TimeMode.exact,
          dueAt: DateTime.utc(2026, 12, 28, 10, 0),
        );

        await service.syncDueReminders(
          [task],
          dueSoonMinutes: 120,
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        expect(driver.scheduled, hasLength(1));
        expect(
          driver.scheduled.last.fireAt.toUtc(),
          DateTime.utc(2026, 12, 28, 9, 0),
        );

        // At 08:57 UTC, extend quiet end to 09:30 UTC -> reschedules to 09:30 UTC.
        now = DateTime.utc(2026, 12, 28, 8, 57);
        await service.syncDueReminders(
          [task],
          dueSoonMinutes: 120,
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60 + 30,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        expect(driver.scheduled, hasLength(2));
        expect(
          driver.scheduled.last.fireAt.toUtc(),
          DateTime.utc(2026, 12, 28, 9, 30),
        );

        // At 09:31 UTC (after 09:30 already fired), changing quiet end does NOT duplicate.
        now = DateTime.utc(2026, 12, 28, 9, 31);
        await service.syncDueReminders(
          [task],
          dueSoonMinutes: 120,
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60 + 40,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        expect(driver.scheduled, hasLength(2));

        // Fresh task: disabling quiet hours moves pending deferred alert to now+5s.
        now = DateTime.utc(2026, 12, 28, 8, 0);
        final task2 = task.copyWith(taskId: 't_dnd_relax');
        await service.syncDueReminders(
          [task2],
          dueSoonMinutes: 120,
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        now = DateTime.utc(2026, 12, 28, 8, 57);
        await service.syncDueReminders(
          [task2],
          dueSoonMinutes: 120,
          quietStartMin: null,
          quietEndMin: null,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        expect(
          driver.scheduled.last.fireAt.toUtc(),
          DateTime.utc(2026, 12, 28, 8, 57, 5),
        );

        // Extending quiet end past due_at (10:30 >= 10:00) cancels pending alarm cleanly.
        await service.syncDueReminders(
          [task2],
          dueSoonMinutes: 120,
          quietStartMin: 22 * 60,
          quietEndMin: 10 * 60 + 30,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        expect(driver.cancelled, contains(stableReminderId('t_dnd_relax')));
      },
    );

    test(
      'computeReminderSchedule uses account IANA timezone across UTC, DST, and DEV_10_20',
      () {
        // Account timezone UTC with quiet 22:00-09:00, due 10:00 UTC, lead 120m -> 09:00 UTC.
        final utcTask = TaskCard(
          taskId: 't_tz_utc',
          scopeId: 's',
          creatorId: 'u',
          assigneeId: 'u',
          state: TaskState.ready,
          title: 'UTC Task',
          timeMode: TimeMode.exact,
          dueAt: DateTime.utc(2026, 12, 28, 10, 0),
        );
        final utcPlans = computeReminderSchedule(
          [utcTask],
          now: DateTime.utc(2026, 12, 28, 7, 0),
          dueSoonMinutes: 120,
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60,
          workStartMin: 8 * 60,
          timezone: 'UTC',
        );
        expect(utcPlans, hasLength(1));
        expect(utcPlans.single.fireAt.toUtc(), DateTime.utc(2026, 12, 28, 9, 0));

        // DST spring-forward: 2026-03-08 America/New_York (EST UTC-5 -> EDT UTC-4 at 02:00).
        // 23:00 EST on Mar 7 = 04:00 UTC Mar 8; wake 09:00 EDT on Mar 8 = 13:00 UTC Mar 8.
        final springTask = TaskCard(
          taskId: 't_dst_spring',
          scopeId: 's',
          creatorId: 'u',
          assigneeId: 'u',
          state: TaskState.ready,
          title: 'Spring DST',
          timeMode: TimeMode.exact,
          dueAt: DateTime.utc(2026, 3, 8, 15, 0),
        );
        final springPlans = computeReminderSchedule(
          [springTask],
          now: DateTime.utc(2026, 3, 8, 3, 0),
          dueSoonMinutes: 660, // candidate = 04:00 UTC (23:00 EST Mar 7)
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60,
          workStartMin: 8 * 60,
          timezone: 'America/New_York',
        );
        expect(springPlans, hasLength(1));
        expect(
          springPlans.single.fireAt.toUtc(),
          DateTime.utc(2026, 3, 8, 13, 0),
        );

        // DST fall-back: 2026-11-01 America/New_York (EDT UTC-4 -> EST UTC-5 at 02:00).
        // 23:00 EDT on Oct 31 = 03:00 UTC Nov 1; wake 09:00 EST on Nov 1 = 14:00 UTC Nov 1.
        final fallTask = TaskCard(
          taskId: 't_dst_fall',
          scopeId: 's',
          creatorId: 'u',
          assigneeId: 'u',
          state: TaskState.ready,
          title: 'Fall DST',
          timeMode: TimeMode.exact,
          dueAt: DateTime.utc(2026, 11, 1, 16, 0),
        );
        final fallPlans = computeReminderSchedule(
          [fallTask],
          now: DateTime.utc(2026, 11, 1, 2, 0),
          dueSoonMinutes: 780, // candidate = 03:00 UTC (23:00 EDT Oct 31)
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60,
          workStartMin: 8 * 60,
          timezone: 'America/New_York',
        );
        expect(fallPlans, hasLength(1));
        expect(
          fallPlans.single.fireAt.toUtc(),
          DateTime.utc(2026, 11, 1, 14, 0),
        );

        // DEV_10_20 preset wakes at 10:00 in user timezone when quiet ends at 09:00.
        final devPlans = computeReminderSchedule(
          [utcTask.copyWith(dueAt: DateTime.utc(2026, 12, 28, 11, 0))],
          now: DateTime.utc(2026, 12, 28, 7, 0),
          dueSoonMinutes: 180,
          quietStartMin: 22 * 60,
          quietEndMin: 9 * 60,
          workPreset: 'DEV_10_20',
          workStartMin: 540,
          workEndMin: 1080,
          timezone: 'UTC',
        );
        expect(devPlans, hasLength(1));
        expect(devPlans.single.fireAt.toUtc(), DateTime.utc(2026, 12, 28, 10, 0));
      },
    );

    test(
      'showInstantNotification coalesces concurrent calls by shared key/alias and retries after failure',
      () async {
        final gate = Completer<void>();
        final driver = _FakeNotificationDriver()
          ..instantGate = gate
          ..instantFailuresRemaining = 1;
        final service = LocalReminderService(
          driver: driver,
          clock: () => DateTime.utc(2026, 12, 28, 9, 0),
        );
        await service.initialize();

        final f1 = service.showInstantNotification(
          dedupeKey: 'unot_c1',
          dedupeKeys: const <String>['unot_c1', 'ntf_c1'],
          title: 'Concurrent',
          body: 'Body',
          routePayload: '/notifications',
        );
        final f2 = service.showInstantNotification(
          dedupeKey: 'ntf_c1',
          dedupeKeys: const <String>['ntf_c1'],
          title: 'Concurrent',
          body: 'Body',
          routePayload: '/notifications',
        );

        gate.complete();
        final results = await Future.wait(<Future<bool>>[f1, f2]);
        expect(results, <bool>[false, false]);
        expect(driver.instantCalls, 1);
        expect(driver.instant, isEmpty);

        // Retry after concurrent failure succeeds once across both keys.
        final retryGate = Completer<void>();
        driver.instantGate = retryGate;
        final r1 = service.showInstantNotification(
          dedupeKey: 'unot_c1',
          dedupeKeys: const <String>['unot_c1', 'ntf_c1'],
          title: 'Concurrent',
          body: 'Body',
          routePayload: '/notifications',
        );
        final r2 = service.showInstantNotification(
          dedupeKey: 'ntf_c1',
          dedupeKeys: const <String>['ntf_c1'],
          title: 'Concurrent',
          body: 'Body',
          routePayload: '/notifications',
        );
        retryGate.complete();
        final retryResults = await Future.wait(<Future<bool>>[r1, r2]);
        expect(retryResults, <bool>[true, true]);
        expect(driver.instantCalls, 2);
        expect(driver.instant, hasLength(1));
      },
    );
  });
}

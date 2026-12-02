import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/storage/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('isolates schedule, inbox, facts, and notifications per instanceId', () async {
    final taskA = TaskCard(
      taskId: 't_1',
      scopeId: 'default',
      creatorId: 'u_1',
      assigneeId: 'u_1',
      state: TaskState.ready,
      title: 'Instance A Task',
      timeMode: TimeMode.exact,
      dueAt: DateTime.utc(2026, 12, 3, 10),
    );
    final taskB = taskA.copyWith(taskId: 't_2', title: 'Instance B Task');

    await db.replaceMySchedule(
      'inst_a',
      MyScheduleResponse(scheduledTasks: [taskA]),
    );
    await db.replaceMySchedule(
      'inst_b',
      MyScheduleResponse(scheduledTasks: [taskB]),
    );

    final snapA = await db.readMySchedule('inst_a');
    final snapB = await db.readMySchedule('inst_b');

    expect(snapA?.data.scheduledTasks.single.title, 'Instance A Task');
    expect(snapB?.data.scheduledTasks.single.title, 'Instance B Task');

    await db.clearInstance('inst_a');
    expect(await db.readMySchedule('inst_a'), isNull);
    expect(await db.readMySchedule('inst_b'), isNotNull);
  });

  test('roundtrips capabilities, scopes, facts, inbox, and notifications', () async {
    const caps = Capabilities(
      serverVersion: '0.2.0',
      site: SiteConfig(siteName: 'Studio OnCue'),
    );
    const scope = Scope(
      scopeId: 'default',
      name: '默认团队',
      liaisonUserId: 'u_1',
    );
    const fact = CanonicalFact(
      factId: 'f_1',
      scopeId: 'default',
      label: '场地',
      definition: '活动大厅',
      value: '3F 路演厅',
      referenceCount: 2,
    );
    const inbox = MyInboxResponse(
      pendingConfirm: [
        TaskCard(
          taskId: 't_pending',
          scopeId: 'default',
          creatorId: 'u_2',
          assigneeId: 'u_1',
          state: TaskState.pendingConfirm,
          title: '待确认测试',
        ),
      ],
    );
    final notif = UserNotificationItem(
      notifId: 'n_1',
      category: NotificationCategory.schedule,
      kind: 'TASK_ASSIGNED',
      title: '新任务指派',
      body: '请查看',
      createdAt: DateTime.utc(2026, 12, 2, 12),
    );

    await db.saveCapabilities('inst_1', caps);
    await db.replaceScopes('inst_1', [scope]);
    await db.replaceFacts('inst_1', [fact]);
    await db.saveInbox('inst_1', inbox);
    await db.replaceNotifications('inst_1', [notif]);

    expect((await db.readCapabilities('inst_1'))?.data.site?.siteName, 'Studio OnCue');
    expect((await db.readScopes('inst_1'))?.data.single.name, '默认团队');
    expect((await db.readFacts('inst_1'))?.data.single.value, '3F 路演厅');
    expect((await db.readInbox('inst_1'))?.data.pendingConfirm.single.taskId, 't_pending');
    expect((await db.readNotifications('inst_1'))?.data.unreadCount, 1);
  });
}

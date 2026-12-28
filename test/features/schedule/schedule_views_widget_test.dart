import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/app/app_router.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/core/widgets/widgets.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/schedule/quick_create_task_sheet.dart';
import 'package:oncue_client/features/schedule/schedule_screen.dart';
import 'package:oncue_client/features/schedule/status_board_view.dart';
import 'package:oncue_client/features/schedule/timeline_task_card.dart';
import 'package:oncue_client/features/schedule/week_grid_view.dart';
import 'package:oncue_client/features/schedule/week_task_block.dart';
import 'package:oncue_client/features/shell/desktop_sidebar.dart';
import 'package:oncue_client/features/shell/shell_header_bar.dart';
import 'package:oncue_client/features/task_detail/task_detail_screen.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok';

  @override
  Future<void> writeToken(String instanceId, String token) async {}
}

class _NoopReminderService implements ReminderService {
  @override
  int get sessionEpoch => 0;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> cancelForTask(String taskId) async {}

  @override
  Future<void> cancelForTaskIfDueAt(
    String taskId, {
    DateTime? dueAt,
    String? instanceId,
  }) async {}

  @override
  void updateLocale(Locale locale) {}

  @override
  Future<void> initialize({
    void Function(String taskId)? onTapTask,
    void Function(String routePath)? onTapRoute,
  }) async {}

  @override
  Future<void> requestExactAlarmPermission() async {}

  @override
  Future<bool> showInstantNotification({
    required String dedupeKey,
    Iterable<String> dedupeKeys = const <String>[],
    required String title,
    required String body,
    required String routePayload,
  }) async => true;

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
    int? quietStartMin,
    int? quietEndMin,
    int workStartMin = 540,
    String timezone = 'Asia/Shanghai',
    String workPreset = 'STANDARD_9_18',
    int workEndMin = 1080,
    String? instanceId,
  }) async {}
}

class _StubAuthController extends AuthController {
  _StubAuthController(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

User _sampleUser() {
  return const User(
    userId: 'u_1',
    username: 'alice',
    displayName: 'Alice',
    personalScopeId: 'personal/u_1',
    preferences: UserPreferences(dueSoonMinutes: 60),
  );
}

List<Scope> _sampleScopes() {
  return const [
    Scope(
      scopeId: 'core-team',
      name: '核心组',
      liaisonUserId: 'u_1',
      accentColor: '#0E7490',
    ),
    Scope(
      scopeId: 'personal/u_1',
      name: 'Personal',
      liaisonUserId: 'u_1',
      effectiveTier: 'PERSONAL',
      accentColor: '#7C3AED',
    ),
  ];
}

MyScheduleResponse _sampleSchedule() {
  final now = DateTime.now();
  final dueToday = DateTime(now.year, now.month, now.day, 14, 0);
  return MyScheduleResponse(
    scheduledTasks: [
      TaskCard(
        taskId: 't_sched_1',
        scopeId: 'core-team',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: '架构评审会',
        timeMode: TimeMode.exact,
        dueAt: dueToday,
        durationMinutes: 60,
        deliverable: '输出端到端评审纪要',
      ),
    ],
    flexTasks: [
      const TaskCard(
        taskId: 't_flex_1',
        scopeId: 'personal/u_1',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: '整理技术债',
        timeMode: TimeMode.flexible,
        durationMinutes: 45,
      ),
    ],
  );
}

Future<void> _pumpScheduleScreen(
  WidgetTester tester, {
  required Size viewportSize,
  required bool isFromOfflineCache,
  Locale locale = const Locale('zh', 'CN'),
  List<Scope> extraScopes = const [],
}) async {
  tester.view.physicalSize = viewportSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);

  final user = _sampleUser();
  final scopes = [..._sampleScopes(), ...extraScopes];
  final schedule = _sampleSchedule();
  final cachedAt = isFromOfflineCache ? DateTime(2026, 12, 3, 9, 30) : null;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
        reminderServiceProvider.overrideWithValue(_NoopReminderService()),
        authControllerProvider.overrideWith(
          () => _StubAuthController(
            AuthState(
              status: AuthStatus.authenticated,
              user: user,
              capabilities: const Capabilities(),
              isOfflineSession: isFromOfflineCache,
            ),
          ),
        ),
        scopesProvider.overrideWith(
          (ref) async => CachedData(
            data: scopes,
            isFromOfflineCache: isFromOfflineCache,
            cachedAt: cachedAt,
          ),
        ),
        membersByScopeProvider.overrideWith(
          (ref) async => const CachedData(
            data: <String, List<ScopeMember>>{
              'core-team': [
                ScopeMember(
                  scopeId: 'core-team',
                  userId: 'u_2',
                  displayName: 'Bob',
                ),
                ScopeMember(
                  scopeId: 'core-team',
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                ),
              ],
            },
            isFromOfflineCache: false,
          ),
        ),
        teamScheduleProvider.overrideWith((ref, scopeId) async {
          final shared = schedule.scheduledTasks.first.copyWith(
            taskId: 'u2-task',
            title: '其他成员的任务',
            assigneeId: 'u_2',
          );
          return CachedData(
            isFromOfflineCache: false,
            data: MyScheduleResponse(
              scheduledTasks: [
                shared,
                shared.copyWith(
                  taskId: 'conflict',
                  state: TaskState.conflict,
                  title: '需要重新安排',
                  assigneeId: 'u_1',
                ),
                shared.copyWith(
                  taskId: 'done',
                  state: TaskState.done,
                  title: '已完成事项',
                ),
                shared.copyWith(
                  taskId: 'pending',
                  state: TaskState.pendingConfirm,
                  title: '待接受事项',
                ),
              ],
              flexTasks: [
                shared.copyWith(
                  taskId: 'flex',
                  title: '团队弹性事项',
                  timeMode: TimeMode.flexible,
                  dueAt: null,
                ),
              ],
            ),
          );
        }),
        myScheduleProvider.overrideWith(
          (ref) async => CachedData(
            data: schedule,
            isFromOfflineCache: isFromOfflineCache,
            cachedAt: cachedAt,
          ),
        ),
      ],
      child: buildLocalizedTestApp(
        locale: locale,
        theme: OnCueTheme.light(),
        home: const ScheduleScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(ensureTestDateFormatting);
  const desktopPlatforms = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.macOS,
  });

  testWidgets(
    'The selected workspace stays visible after overflow selection and resizing',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(1280, 900),
        isFromOfflineCache: true,
        locale: const Locale('en'),
        extraScopes: [
          for (var i = 1; i <= 7; i++)
            Scope(
              scopeId: 'other-$i',
              name: 'Workspace $i',
              liaisonUserId: 'u_1',
            ),
        ],
      );
      expect(find.text('Workspace 7'), findsNothing);
      await tester.tap(find.byTooltip('More workspaces'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Workspace 7'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Workspace 7'), findsOneWidget);
      expect(find.byKey(const ValueKey('quick-create-fab')), findsNothing);
      tester.view.physicalSize = const Size(560, 900);
      await tester.pumpAndSettle();
      expect(find.text('Workspace 7'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: desktopPlatforms,
  );

  testWidgets(
    'Desktop filters distinguish personal workspace tasks from team workload',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(1280, 900),
        isFromOfflineCache: false,
      );
      expect(find.byTooltip('全部工作区'), findsOneWidget);
      await tester.tap(find.byTooltip('个人空间'));
      await tester.pumpAndSettle();
      expect(find.text('整理技术债'), findsOneWidget);
      expect(find.text('架构评审会'), findsNothing);
      await tester.tap(find.byTooltip('全部工作区'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('schedule-draft-scope')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('个人空间').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-create-fab')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<QuickCreateTaskSheet>(find.byType(QuickCreateTaskSheet))
            .initialScopeId,
        'personal/u_1',
      );
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      expect(find.text('架构评审会'), findsOneWidget);

      await tester.tap(find.text('团队排期'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('核心组').last);
      await tester.pumpAndSettle();
      expect(find.text('Bob (3)'), findsOneWidget);
      expect(find.text('Alice (1)'), findsOneWidget);
      await tester.tap(find.text('Bob (3)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('看板'));
      await tester.pumpAndSettle();
      expect(find.text('需要重新安排'), findsNothing);
      expect(find.text('团队弹性事项'), findsOneWidget);
      expect(find.textContaining('等待对方确认'), findsOneWidget);
      expect(find.textContaining('交付：输出端到端评审纪要'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
    variant: desktopPlatforms,
  );

  testWidgets(
    'Desktop timeline shows handoff, dependency owners, requested fields and fact previews',
    (tester) async {
      final task = _sampleSchedule().scheduledTasks.first.copyWith(
        dueAt: DateTime(2026, 12, 25, 14),
        durationMinutes: 15,
        pendingHandoffTo: 'bob',
        assigneeId: 'shadow',
        state: TaskState.waiting,
        dependsOn: ['previous'],
        missingSlots: const [
          MissingSlot(slotId: 'url', label: '文档地址', requested: true),
        ],
        linkedFacts: const [
          LinkedFactSnapshot(
            factId: 'version',
            label: '版本',
            value: '2.1',
            definition: '发布版本',
          ),
        ],
      );
      final previous = task.copyWith(
        taskId: 'previous',
        title: '提交需求',
        state: TaskState.ready,
        assigneeId: 'bob',
        pendingHandoffTo: null,
      );
      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.dark(),
          home: Scaffold(
            body: TimelineTaskCard(
              task: task,
              scope: _sampleScopes().first,
              allTasksById: {'previous': previous},
              membersMap: const {
                'bob': ScopeMember(
                  scopeId: 'core-team',
                  userId: 'bob',
                  displayName: 'Bob',
                ),
                'shadow': ScopeMember(
                  scopeId: 'core-team',
                  userId: 'shadow',
                  displayName: '小王',
                  status: MemberStatus.shadow,
                ),
              },
              currentUserId: 'u_1',
              isReadOnly: true,
              dueSoonMinutes: 60,
              now: DateTime(2026, 12, 25, 10),
              onTap: () {},
              onAction: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('14:00–14:15'), findsOneWidget);
      expect(find.textContaining('小王 · 待认领 · 待 Bob 接手'), findsOneWidget);
      expect(find.text('等待 Bob (0/1)'), findsOneWidget);
      expect(find.byTooltip('提交需求 · Bob · 可执行'), findsOneWidget);
      expect(find.byTooltip('版本 · v1\n2.1\n发布版本'), findsOneWidget);
      expect(find.text('文档地址 · 已请求'), findsOneWidget);
      expect(find.text('接受'), findsNothing);
      expect(find.text('完成'), findsNothing);
    },
    variant: desktopPlatforms,
  );

  testWidgets(
    'Desktop week shows context when space permits and full details on hover',
    (tester) async {
      final task = _sampleSchedule().scheduledTasks.first.copyWith(
        dueAt: DateTime(2026, 12, 25, 14),
        durationMinutes: 30,
      );
      for (final width in [160.0, 60.0]) {
        await tester.pumpWidget(
          buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: Stack(
                children: [
                  WeekTaskBlock(
                    task: task,
                    scope: _sampleScopes().first,
                    owner: 'Alice',
                    top: 0,
                    left: 0,
                    width: width,
                    height: 44,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        expect(find.text('核心组 · Alice'), findsOneWidget);
        expect(
          find.text(width > 100 ? '14:00–14:30' : '14:00'),
          findsOneWidget,
        );
        expect(find.text('可执行'), width > 100 ? findsOneWidget : findsNothing);
        expect(
          find.byTooltip(
            RegExp('架构评审会.*核心组 · Alice.*14:00–14:30 · 可执行', dotAll: true),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
    variant: desktopPlatforms,
  );

  testWidgets(
    'Sidebar layout, task drawer and adjacent short week cards stay usable after resizing',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 820);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final sample = TaskCard(
        taskId: 'a',
        scopeId: 'team_red',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        title: '产品评审会',
        state: TaskState.ready,
        timeMode: TimeMode.exact,
        dueAt: DateTime(now.year, now.month, now.day, 14),
        durationMinutes: 15,
      );
      final response = MyScheduleResponse(
        scheduledTasks: [
          sample,
          sample.copyWith(
            taskId: 'b',
            title: '回访客户',
            dueAt: DateTime(now.year, now.month, now.day, 14, 15),
          ),
          sample.copyWith(
            taskId: 'c',
            title: '等待材料',
            state: TaskState.waiting,
            dueAt: DateTime(now.year, now.month, now.day, 16),
          ),
          sample.copyWith(
            taskId: 'd',
            title: '确认需求',
            state: TaskState.pendingConfirm,
            dueAt: DateTime(now.year, now.month, now.day, 17),
          ),
          sample.copyWith(taskId: 'e', title: '已完成事项', state: TaskState.done),
        ],
        flexTasks: [
          sample.copyWith(
            taskId: 'f',
            title: '整理技术债',
            timeMode: TimeMode.flexible,
            dueAt: null,
          ),
        ],
      );
      const scopes = [
        Scope(
          scopeId: 'personal/u_1',
          name: 'Personal',
          liaisonUserId: 'u_1',
          effectiveTier: 'PERSONAL',
        ),
        Scope(
          scopeId: 'team_red',
          name: '设计组',
          liaisonUserId: 'u_1',
          effectiveTier: 'SHARED',
        ),
      ];
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(_NoopReminderService()),
          authControllerProvider.overrideWith(
            () => _StubAuthController(
              AuthState(
                status: AuthStatus.authenticated,
                user: _sampleUser(),
                capabilities: const Capabilities(),
              ),
            ),
          ),
          scopesProvider.overrideWith(
            (_) async =>
                const CachedData(data: scopes, isFromOfflineCache: false),
          ),
          membersByScopeProvider.overrideWith(
            (_) async => const CachedData(
              data: <String, List<ScopeMember>>{},
              isFromOfflineCache: false,
            ),
          ),
          taskDetailProvider.overrideWith(
            (ref, id) async =>
                CachedData(data: sample, isFromOfflineCache: false),
          ),
          myScheduleProvider.overrideWith(
            (_) async => CachedData(data: response, isFromOfflineCache: false),
          ),
          myInboxProvider.overrideWith(
            (_) async => const CachedData(
              data: MyInboxResponse(),
              isFromOfflineCache: false,
            ),
          ),
          myFactsProvider.overrideWith(
            (_) async => const CachedData(
              data: <CanonicalFact>[],
              isFromOfflineCache: false,
            ),
          ),
          notificationsProvider.overrideWith(
            (_) async => const CachedData(
              data: NotificationsResponse(),
              isFromOfflineCache: false,
            ),
          ),
          sseConnectionStateProvider.overrideWith(
            (_) => Stream.value(SseConnectionState.connected),
          ),
          sseStatusNoticeProvider.overrideWith((_) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);
      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://example.com', name: 'OnCue');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: container.read(appRouterProvider),
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final width in [720, 820, 900, 980, 1280]) {
        tester.view.physicalSize = Size(width.toDouble(), 820);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final title = find.descendant(
          of: find.byType(DesktopShellHeader),
          matching: find.text('我的排期'),
        );
        expect(tester.getSize(title).width, greaterThan(50));
        expect(
          tester
              .widget<DesktopSidebar>(find.byType(DesktopSidebar))
              .scheduleCount,
          4,
        );
      }
      final draft = find.byKey(const ValueKey('schedule-draft-title'));
      await tester.enterText(draft, '输入框中的新任务');
      await tester.tap(find.byKey(const ValueKey('quick-create-fab')));
      await tester.pumpAndSettle();
      final sheetTitle = find
          .descendant(
            of: find.byType(QuickCreateTaskSheet),
            matching: find.byType(TextField),
          )
          .first;
      expect(tester.widget<TextField>(sheetTitle).controller!.text, '输入框中的新任务');
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(draft).controller!.text, '输入框中的新任务');
      await tester.tap(find.text('产品评审会'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(TaskDetailScreen)).width, 540);
      await tester.tapAt(const Offset(150, 380));
      await tester.pumpAndSettle();
      expect(find.byType(TaskDetailScreen), findsNothing);
      await tester.tap(find.text('周视图'));
      await tester.pumpAndSettle();
      final blocks = tester.widgetList<WeekTaskBlock>(
        find.byType(WeekTaskBlock),
      );
      final first = blocks.firstWhere((b) => b.task.taskId == 'a');
      final second = blocks.firstWhere((b) => b.task.taskId == 'b');
      expect(first.left + first.width, lessThanOrEqualTo(second.left));
    },
  );

  testWidgets(
    'Team board uses team tasks, including flex and conflict, and filters by owner and state',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(1280, 900),
        isFromOfflineCache: false,
      );
      await tester.tap(find.text('团队排期'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('核心组').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('看板'));
      await tester.pumpAndSettle();
      Iterable<String> ids() => tester
          .widget<StatusBoardView>(find.byType(StatusBoardView))
          .tasks
          .map((e) => e.taskId);
      expect(
        ids(),
        unorderedEquals(['u2-task', 'conflict', 'done', 'pending', 'flex']),
      );
      expect(find.text('需要重新安排'), findsOneWidget);
      expect(find.text('已完成事项'), findsNothing);
      await tester.tap(find.text('显示已完成'));
      await tester.pumpAndSettle();
      expect(find.text('已完成事项'), findsOneWidget);
      await tester.tap(find.text('全部负责人'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Bob ('));
      await tester.pumpAndSettle();
      expect(ids(), isNot(contains('conflict')));
      await tester.tap(find.text('仅看可执行'));
      await tester.pumpAndSettle();
      expect(ids(), unorderedEquals(['u2-task', 'flex']));
      await tester.tap(find.byTooltip('返回我的排期'));
      await tester.pumpAndSettle();
      expect(ids(), unorderedEquals(['t_sched_1', 't_flex_1']));
    },
  );
  testWidgets('long names quick create', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ProviderScope(
        child: buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: const Scaffold(
            body: QuickCreateTaskSheet(
              scopes: [
                Scope(
                  scopeId: 'team_red',
                  name: '移动端产品体验设计与研发组',
                  liaisonUserId: 'u_1',
                  effectiveTier: 'SHARED',
                ),
              ],
              membersByScope: {
                'team_red': [
                  ScopeMember(
                    scopeId: 'team_red',
                    userId: 'u_1',
                    displayName: '移动端产品体验设计与研发组负责人',
                    username: 'alice',
                  ),
                ],
              },
              currentUserId: 'u_1',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  for (final days in [-31, 380]) {
    testWidgets('Quick create accepts a date $days days from today', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: QuickCreateTaskSheet(
                initialDueLocal: DateTime.now().add(Duration(days: days)),
                scopes: const [],
                membersByScope: const {},
                currentUserId: 'u_1',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.event_outlined));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'ScheduleScreen switches Timeline, 7-Day Week, and Status Board on mobile 390x844 without overflow',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(390, 844),
        isFromOfflineCache: false,
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('quick-create-fab')), findsOneWidget);
      expect(find.text('架构评审会'), findsOneWidget);
      expect(find.textContaining('整理技术债'), findsOneWidget);

      // Switch to Week view and verify Option A navigation semantics.
      await tester.tap(find.text('周视图'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final thisWeekBtn = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, '本周'),
      );
      expect(thisWeekBtn.onPressed, isNull);
      expect(find.textContaining('下周 ·'), findsNothing);
      expect(find.textContaining('架构评审会'), findsWidgets);

      await tester.tap(find.byTooltip('下一周'));
      await tester.pumpAndSettle();
      final backBtn = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, '回到本周'),
      );
      expect(backBtn.onPressed, isNotNull);
      expect(find.textContaining('下周 ·'), findsOneWidget);

      await tester.tap(find.byTooltip('下一周'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 周后 ·'), findsOneWidget);

      await tester.tap(find.widgetWithText(OutlinedButton, '回到本周'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, '本周'))
            .onPressed,
        isNull,
      );
      expect(find.textContaining('架构评审会'), findsWidgets);

      // Switch to Status Board view.
      await tester.tap(find.text('看板'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('待确认'), findsOneWidget);
      expect(find.text('可执行'), findsOneWidget);
      final board = tester.widget<StatusBoardView>(
        find.byType(StatusBoardView),
      );
      expect(
        board.tasks.map((t) => t.taskId),
        unorderedEquals(['t_sched_1', 't_flex_1']),
      );
      expect(find.text('架构评审会'), findsOneWidget);
    },
  );

  testWidgets(
    'ScheduleScreen renders OfflineCacheBanner, hides FAB, and shows all views cleanly on desktop 1280x800',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(1280, 800),
        isFromOfflineCache: true,
      );

      expect(tester.takeException(), isNull);
      expect(find.textContaining('离线只读缓存'), findsOneWidget);
      expect(find.byKey(const ValueKey('quick-create-fab')), findsNothing);
      expect(find.text('架构评审会'), findsOneWidget);

      await tester.tap(find.text('看板'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('待确认'), findsOneWidget);
      expect(find.text('等待前置'), findsOneWidget);
      expect(find.text('可执行'), findsOneWidget);
    },
  );

  testWidgets(
    'WeekGridView expands early/late hours dynamically, adapts mobile day span, and supports empty-slot quick creation',
    (tester) async {
      final now = DateTime.now();
      final monday = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      final earlyTask = TaskCard(
        taskId: 't_early',
        scopeId: 'personal_u1',
        title: '晨间同步',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        timeMode: TimeMode.exact,
        dueAt: DateTime(monday.year, monday.month, monday.day, 6, 0).toUtc(),
        durationMinutes: 45,
        state: TaskState.ready,
      );
      final lateTask = TaskCard(
        taskId: 't_late',
        scopeId: 'personal_u1',
        title: '深夜发布检查',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        timeMode: TimeMode.exact,
        dueAt: DateTime(monday.year, monday.month, monday.day, 23, 0).toUtc(),
        durationMinutes: 30,
        state: TaskState.ready,
      );

      // Wide layout with early & late tasks expands hours to cover 06:00 and 23:00.
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: WeekGridView(
              tasks: [earlyTask, lateTask],
              scopesById: const <String, Scope>{},
              onOpenTask: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('06:00'), findsWidgets);
      expect(find.text('23:00'), findsWidgets);

      // Mobile viewport shows 1日/3日/7日 span switcher cleanly without overflow.
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('week-mobile-span-switcher')),
        findsOneWidget,
      );
      await tester.tap(find.text('1日'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Empty-slot tap fires onCreateAtSlot when editable, and ignores when read-only.
      tester.view.physicalSize = const Size(1280, 900);
      DateTime? tappedSlot;
      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: WeekGridView(
              tasks: const <TaskCard>[],
              scopesById: const <String, Scope>{},
              onOpenTask: (_) {},
              onCreateAtSlot: (slot) => tappedSlot = slot,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final slotCells = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints?.minHeight == 56.0 &&
            w.constraints?.maxHeight == 56.0,
      );
      // Reproduce UTC evening auto-scroll locally by scrolling down before tapping a visible slot.
      final vertScroll = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      await tester.drag(vertScroll.first, const Offset(0, -240));
      await tester.pumpAndSettle();
      await tester.tap(slotCells.hitTestable().first);
      await tester.pumpAndSettle();
      expect(tappedSlot, isNotNull);

      tappedSlot = null;
      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: WeekGridView(
              tasks: const <TaskCard>[],
              scopesById: const <String, Scope>{},
              onOpenTask: (_) {},
              isReadOnly: true,
              onCreateAtSlot: (slot) => tappedSlot = slot,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(slotCells.hitTestable().first);
      await tester.pumpAndSettle();
      expect(tappedSlot, isNull);
    },
  );

  testWidgets(
    'TimelineTaskCard renders waiting dependency badge, updated fact badge, and HardLockStripeOverlay',
    (tester) async {
      final now = DateTime.now();
      const depTask = TaskCard(
        taskId: 't_dep',
        scopeId: 'core-team',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: '前置文档',
      );
      final lockedWaitingTask = TaskCard(
        taskId: 't_main',
        scopeId: 'core-team',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.waiting,
        title: '发布线上版本',
        rigidity: Rigidity.hardLock,
        timeMode: TimeMode.exact,
        dueAt: DateTime(now.year, now.month, now.day, 15, 0),
        durationMinutes: 60,
        dependsOn: const ['t_dep'],
        linkedFacts: const [
          LinkedFactSnapshot(
            factId: 'f_1',
            label: '发布日期',
            definition: '正式对外发布日',
            value: '2026-12-25',
            recentlyUpdated: true,
          ),
        ],
      );

      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: TimelineTaskCard(
              task: lockedWaitingTask,
              scope: const Scope(
                scopeId: 'core-team',
                name: '核心组',
                liaisonUserId: 'u_1',
              ),
              allTasksById: const {'t_dep': depTask},
              membersMap: const <String, ScopeMember>{},
              currentUserId: 'u_1',
              isReadOnly: false,
              dueSoonMinutes: 60,
              now: now,
              onTap: () {},
              onAction: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('等待 前置文档 (0/1)'), findsOneWidget);
      expect(find.text('发布日期 · 已更新'), findsOneWidget);
      expect(find.byType(HardLockStripeOverlay), findsOneWidget);
    },
  );

  testWidgets(
    'QuickCreateTaskSheet switches cleanly between workspaces with disjoint members',
    (tester) async {
      const scopes = [
        Scope(scopeId: 'team_a', name: '团队A', liaisonUserId: 'u_a1'),
        Scope(scopeId: 'team_b', name: '团队B', liaisonUserId: 'u_b1'),
      ];
      const membersByScope = {
        'team_a': [
          ScopeMember(scopeId: 'team_a', userId: 'u_a1', displayName: '成员甲'),
          ScopeMember(scopeId: 'team_a', userId: 'u_a2', displayName: '成员乙'),
        ],
        'team_b': [
          ScopeMember(scopeId: 'team_b', userId: 'u_b1', displayName: '成员丙'),
        ],
      };

      await tester.pumpWidget(
        ProviderScope(
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const Scaffold(
              body: QuickCreateTaskSheet(
                scopes: scopes,
                membersByScope: membersByScope,
                currentUserId: 'u_a1',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('quick-scope-team_a')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('团队B').last);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('成员丙'), findsOneWidget);
    },
  );

  testWidgets(
    'Desktop composer aligns card toolbar heights and supports slash and @ autocomplete',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(1280, 800),
        isFromOfflineCache: false,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('schedule-composer-card')),
        findsOneWidget,
      );
      final scopeHeight = tester
          .getSize(find.byKey(const ValueKey('schedule-draft-scope')))
          .height;
      final importHeight = tester
          .getSize(find.byKey(const ValueKey('composer-import-file')))
          .height;
      final quickHeight = tester
          .getSize(find.byKey(const ValueKey('quick-create-fab')))
          .height;
      final aiHeight = tester
          .getSize(find.byKey(const ValueKey('ingest-open')))
          .height;

      expect(find.byKey(const ValueKey('composer-slash-menu')), findsNothing);
      expect(find.text('/ 命令 · @ 成员'), findsOneWidget);
      expect(scopeHeight, 32.0);
      expect(importHeight, 32.0);
      expect(quickHeight, 32.0);
      expect(aiHeight, 32.0);

      final scopeY = tester
          .getCenter(find.byKey(const ValueKey('schedule-draft-scope')))
          .dy;
      for (final f in <Finder>[
        find.byKey(const ValueKey('composer-import-file')),
        find.text('/ 命令 · @ 成员'),
        find.byKey(const ValueKey('quick-create-fab')),
        find.byKey(const ValueKey('ingest-open')),
      ]) {
        expect((tester.getCenter(f).dy - scopeY).abs(), lessThan(2.0));
      }
      expect(
        tester.getCenter(find.byKey(const ValueKey('quick-create-fab'))).dx,
        greaterThan(tester.getCenter(find.text('/ 命令 · @ 成员')).dx),
      );

      // Typing `/` opens all 5 bilingual slash commands.
      final input = find.byKey(const ValueKey('schedule-draft-title'));
      await tester.enterText(input, '/');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('composer-autocomplete')),
        findsOneWidget,
      );
      expect(find.textContaining('/安排'), findsOneWidget);
      expect(find.textContaining('/私事'), findsOneWidget);
      expect(find.textContaining('/纪要'), findsOneWidget);
      expect(find.textContaining('/规划'), findsOneWidget);
      expect(find.textContaining('/批量'), findsOneWidget);

      // Selecting `/私事` switches target scope to Personal Space and shows active command badge.
      await tester.tap(find.textContaining('/私事'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<PopupMenuButton<String>>(
              find.byKey(const ValueKey('schedule-draft-scope')),
            )
            .initialValue,
        'personal/u_1',
      );
      expect(find.text('记录私事'), findsOneWidget);

      // Personal Space hides `@` member suggestions.
      await tester.enterText(input, '@');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('composer-autocomplete')), findsNothing);

      // Switching to a team workspace enables `@` member suggestions.
      await tester.tap(find.byKey(const ValueKey('schedule-draft-scope')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('核心组').last);
      await tester.pumpAndSettle();
      await tester.enterText(input, '请 @');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('composer-autocomplete')),
        findsOneWidget,
      );
      expect(find.textContaining('@Bob'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.windows}),
  );

  testWidgets(
    'Tablet uses Web-style inline card composer with 36px touch controls, slash menu, clear chip, and no @ button',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(820, 1180),
        isFromOfflineCache: false,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('schedule-composer-card')),
        findsOneWidget,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('schedule-draft-scope')))
            .height,
        36.0,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('composer-import-file')))
            .height,
        36.0,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('quick-create-fab'))).height,
        36.0,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('ingest-open'))).height,
        36.0,
      );

      // No `@` button exists; only `/` gets a clickable menu trigger.
      expect(find.byKey(const ValueKey('composer-at-menu')), findsNothing);
      final slashMenuSize = tester.getSize(
        find.byKey(const ValueKey('composer-slash-menu')),
      );
      expect(slashMenuSize.height, 36.0);
      expect(slashMenuSize.width, lessThan(120.0));

      final scopeY = tester
          .getCenter(find.byKey(const ValueKey('schedule-draft-scope')))
          .dy;
      for (final f in <Finder>[
        find.byKey(const ValueKey('composer-import-file')),
        find.byKey(const ValueKey('composer-slash-menu')),
        find.text('@ 成员'),
        find.byKey(const ValueKey('quick-create-fab')),
        find.byKey(const ValueKey('ingest-open')),
      ]) {
        expect((tester.getCenter(f).dy - scopeY).abs(), lessThan(2.0));
      }
      expect(
        tester.getCenter(find.byKey(const ValueKey('quick-create-fab'))).dx,
        greaterThan(
          tester
              .getCenter(find.byKey(const ValueKey('composer-slash-menu')))
              .dx,
        ),
      );

      final input = find.byKey(const ValueKey('schedule-draft-title'));
      await tester.enterText(input, '整理下周里程碑');
      await tester.pumpAndSettle();

      // Selecting `/规划` via menu prepends the command while preserving body text.
      await tester.tap(find.byKey(const ValueKey('composer-slash-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('composer-slash-item-plan')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(input).controller!.text,
        '/规划 整理下周里程碑',
      );
      expect(
        find.byKey(const ValueKey('composer-clear-slash')),
        findsOneWidget,
      );

      // Switching command to `/私事` replaces the leading command and selects Personal Space.
      await tester.tap(find.byKey(const ValueKey('composer-slash-menu')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('composer-slash-item-private')),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(input).controller!.text,
        '/私事 整理下周里程碑',
      );
      expect(
        tester
            .widget<PopupMenuButton<String>>(
              find.byKey(const ValueKey('schedule-draft-scope')),
            )
            .initialValue,
        'personal/u_1',
      );

      // One-tap clear chip removes the command while keeping the draft body.
      await tester.tap(find.byKey(const ValueKey('composer-clear-slash')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(input).controller!.text,
        '整理下周里程碑',
      );
      expect(find.byKey(const ValueKey('composer-clear-slash')), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'Narrowed Windows window preserves card composer with 32px controls and no overflow',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(560, 800),
        isFromOfflineCache: false,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('schedule-composer-card')),
        findsOneWidget,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('schedule-draft-scope')))
            .height,
        32.0,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('quick-create-fab'))).height,
        32.0,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('ingest-open'))).height,
        32.0,
      );
      expect(find.byKey(const ValueKey('composer-slash-menu')), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.windows}),
  );

  testWidgets(
    'Phone keeps compact 48px single-line bar with slash menu and autocomplete',
    (tester) async {
      await _pumpScheduleScreen(
        tester,
        viewportSize: const Size(390, 844),
        isFromOfflineCache: false,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('schedule-composer-card')),
        findsNothing,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('schedule-draft-title')))
            .height,
        48.0,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('ingest-open'))).height,
        48.0,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('quick-create-fab'))).height,
        48.0,
      );

      await tester.tap(find.byKey(const ValueKey('composer-slash-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('composer-slash-item-plan')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('schedule-draft-title')))
            .controller!
            .text,
        '/规划 ',
      );

      await tester.enterText(
        find.byKey(const ValueKey('schedule-draft-title')),
        '/',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('composer-autocomplete')),
        findsOneWidget,
      );
      expect(find.textContaining('/规划'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'WeekGridView splits overnight tasks across midnight and opens task from continuation block',
    (tester) async {
      final now = DateTime.now();
      final monday = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      final night = TaskCard(
        taskId: 't_overnight',
        scopeId: 'personal_u1',
        title: '夜间发布',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        timeMode: TimeMode.exact,
        dueAt: DateTime(monday.year, monday.month, monday.day, 23, 0).toUtc(),
        durationMinutes: 180,
        state: TaskState.ready,
      );
      final day2Early = TaskCard(
        taskId: 't_day2_early',
        scopeId: 'personal_u1',
        title: '巡检服务',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        timeMode: TimeMode.exact,
        dueAt: DateTime(monday.year, monday.month, monday.day + 1, 1, 0).toUtc(),
        durationMinutes: 60,
        state: TaskState.ready,
      );
      String? openedTaskId;
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: WeekGridView(
              tasks: [night, day2Early],
              scopesById: const <String, Scope>{},
              onOpenTask: (id) => openedTaskId = id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('00:00'), findsWidgets);
      expect(find.text('23:00'), findsWidgets);
      final contFinder = find.textContaining('接前日');
      expect(contFinder, findsOneWidget);

      await tester.ensureVisible(contFinder);
      await tester.pumpAndSettle();
      await tester.tap(contFinder);
      await tester.pumpAndSettle();
      expect(openedTaskId, 't_overnight');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'QuickCreateTaskSheet shows overnight badge for cross-midnight slot',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: QuickCreateTaskSheet(
                scopes: const [
                  Scope(
                    scopeId: 'personal/u_1',
                    name: '个人空间',
                    liaisonUserId: 'u_1',
                    effectiveTier: 'PERSONAL',
                  ),
                ],
                membersByScope: const {},
                currentUserId: 'u_1',
                initialDueLocal: DateTime(2026, 12, 28, 23, 0),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('qc-end-time-btn')), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3 小时').last);
      await tester.pumpAndSettle();
      expect(find.text('跨天 · 次日 02:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

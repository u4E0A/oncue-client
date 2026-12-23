import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/core/widgets/widgets.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/schedule/quick_create_task_sheet.dart';
import 'package:oncue_client/features/schedule/schedule_screen.dart';
import 'package:oncue_client/features/schedule/timeline_task_card.dart';
import 'package:oncue_client/features/schedule/week_grid_view.dart';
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
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> cancelForTask(String taskId) async {}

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
  Future<void> showInstantNotification({
    required String dedupeKey,
    required String title,
    required String body,
    required String routePayload,
  }) async {}

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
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
  final scopes = _sampleScopes();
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
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                ),
              ],
            },
            isFromOfflineCache: false,
          ),
        ),
        myScheduleProvider.overrideWith(
          (ref) async => CachedData(
            data: schedule,
            isFromOfflineCache: isFromOfflineCache,
            cachedAt: cachedAt,
          ),
        ),
      ],
      child: buildLocalizedTestApp(
        theme: OnCueTheme.light(),
        home: const ScheduleScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(ensureTestDateFormatting);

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

      // Switch to 7-Day Week view.
      await tester.tap(find.text('7日周视图'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('本周'), findsOneWidget);
      expect(find.textContaining('架构评审会'), findsWidgets);

      // Switch to Status Board view.
      await tester.tap(find.text('状态看板'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('待确认'), findsOneWidget);
      expect(find.text('可执行'), findsOneWidget);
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

      await tester.tap(find.text('状态看板'));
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
}

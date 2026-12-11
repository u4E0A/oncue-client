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
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/schedule/schedule_screen.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      child: MaterialApp(
        theme: OnCueTheme.light(),
        home: const ScheduleScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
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
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/billing/billing_providers.dart';
import 'package:oncue_client/features/facts/facts_screen.dart';
import 'package:oncue_client/features/schedule/quick_create_task_sheet.dart';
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

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, dynamic> data, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    status,
    headers: const <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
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
      scopeId: 'personal/u_1',
      name: 'Personal',
      liaisonUserId: 'u_1',
      effectiveTier: 'PERSONAL',
      accentColor: '#7C3AED',
    ),
    Scope(
      scopeId: 'core-team',
      name: '核心组',
      liaisonUserId: 'u_1',
      accentColor: '#0E7490',
    ),
  ];
}

void main() {
  setUpAll(ensureTestDateFormatting);

  testWidgets(
    'TaskDetailScreen displays effective attachment limit hints, disables upload at cap, and aligns terminology',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      var deleted = false;
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/attachments/att_1' &&
            opts.method == 'DELETE') {
          deleted = true;
          return _jsonBody({'deleted': true, 'attachment_id': 'att_1'});
        }
        if (opts.path == '/api/v1/tasks/t_1/attachments') {
          if (deleted) return _jsonBody({'items': <Object>[]});
          return _jsonBody(<String, dynamic>{
            'items': [
              {
                'attachment_id': 'att_1',
                'task_id': 't_1',
                'scope_id': 'personal/u_1',
                'uploader_id': 'u_1',
                'filename': 'spec.pdf',
                'content_type': 'application/pdf',
                'size_bytes': 1024 * 512,
                'sha256': 'abc',
                'storage_backend': 's3',
                'download_url': '/api/v1/attachments/att_1/download',
                'created_at': DateTime.utc(2026, 12, 4, 8, 0).toIso8601String(),
              },
            ],
          });
        }
        if (opts.path == '/api/v1/tasks/t_1/history') {
          return _jsonBody({
            'items': [
              if (deleted)
                {
                  'audit_id': 'audit_delete',
                  'action': 'attachment_removed',
                  'created_at': '2026-12-04T08:30:00Z',
                },
            ],
          });
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://pro.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      final task = TaskCard(
        taskId: 't_1',
        scopeId: 'personal/u_1',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: '整理月度需求文档',
        timeMode: TimeMode.exact,
        dueAt: DateTime.utc(2026, 12, 4, 15, 0),
        durationMinutes: 60,
        missingSlots: const [MissingSlot(slotId: 'slot_1', label: '确认发布日期')],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            apiClientProvider.overrideWithValue(api),
            authControllerProvider.overrideWith(
              () => _StubAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: const Capabilities(
                    maxAttachmentBytes: 20 * 1024 * 1024,
                    maxAttachmentsPerTask: 1,
                    commercial: CommercialInfo(
                      edition: 'commercial',
                      billingEnabled: true,
                    ),
                  ),
                ),
              ),
            ),
            billingSummaryProvider.overrideWith(
              (ref) async => const BillingUserSummary(
                settings: BillingUserSettings(),
                subscription: BillingSubscriptionSummary(),
                entitlement: BillingEntitlementSummary(
                  maxAttachmentBytes: 5 * 1024 * 1024,
                  maxStorageBytes: 50 * 1024 * 1024,
                  usedStorageBytes: 2 * 1024 * 1024,
                ),
              ),
            ),
            scopesProvider.overrideWith(
              (ref) async =>
                  CachedData(data: _sampleScopes(), isFromOfflineCache: false),
            ),
            membersByScopeProvider.overrideWith(
              (ref) async => const CachedData(
                data: <String, List<ScopeMember>>{},
                isFromOfflineCache: false,
              ),
            ),
            taskDetailProvider.overrideWith(
              (ref, taskId) async =>
                  CachedData(data: task, isFromOfflineCache: false),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const TaskDetailScreen(taskId: 't_1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('个人空间'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('待补充信息'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('待补充信息'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('时间与排期影响预览'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('时间与排期影响预览'), findsOneWidget);
      expect(find.textContaining('涟漪'), findsNothing);
      expect(find.textContaining('槽位'), findsNothing);

      final attHint = find.byKey(const ValueKey('task-attachment-limit-hint'));
      await tester.scrollUntilVisible(
        attHint,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('任务附件 (1/1)'), findsOneWidget);
      expect(find.text('单文件上限 5.0 MB · 已用 2.0 MB / 50.0 MB'), findsOneWidget);
      expect(find.textContaining('· s3'), findsNothing);

      final uploadBtn = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('task-upload-attachment-btn')),
      );
      expect(uploadBtn.onPressed, isNull);
      expect(find.text('已达附件上限'), findsOneWidget);

      final history = find.text('原始记录与操作日志');
      await tester.ensureVisible(history);
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(find.text('删除附件'), findsNothing);
      final remove = find.byTooltip('删除');
      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('确认删除附件？'), findsOneWidget);
      expect(deleted, isFalse);

      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(deleted, isFalse);

      await tester.ensureVisible(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除'));
      await tester.pumpAndSettle();
      expect(deleted, isTrue);
      expect(find.text('任务附件 (0/1)'), findsOneWidget);
      expect(find.text('删除附件'), findsOneWidget);
      final enabled = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('task-upload-attachment-btn')),
      );
      expect(enabled.onPressed, isNotNull);
    },
  );

  testWidgets(
    'QuickCreateTaskSheet validates checklist and deliverable bounds and uses aligned labels',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuickCreateTaskSheet(
                  scopes: _sampleScopes(),
                  membersByScope: const <String, List<ScopeMember>>{},
                  currentUserId: 'u_1',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('快速创建日程'), findsOneWidget);
      expect(find.text('个人空间'), findsOneWidget);
      expect(find.text('创建任务'), findsOneWidget);
      expect(find.textContaining('微卡片'), findsNothing);
      expect(find.textContaining('个人私事'), findsNothing);

      // Too many checklist lines triggers pre-submit validation.
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '团队排期会议');
      await tester.enterText(fields.at(1), '一\n二\n三\n四');
      await tester.ensureVisible(find.text('创建任务'));
      await tester.tap(find.text('创建任务'));
      await tester.pumpAndSettle();
      expect(find.text('执行步骤最多 3 项，每项不超过 25 字'), findsOneWidget);
    },
  );

  testWidgets(
    'FactsScreen uses clean Project Facts labels and validates form bounds',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            scopesProvider.overrideWith(
              (ref) async =>
                  CachedData(data: _sampleScopes(), isFromOfflineCache: false),
            ),
            myFactsProvider.overrideWith(
              (ref) async => const CachedData(
                data: <CanonicalFact>[],
                isFromOfflineCache: false,
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const FactsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('暂无项目资料'), findsOneWidget);
      expect(find.textContaining('CanonicalFact'), findsNothing);

      await tester.tap(find.text('新增资料'));
      await tester.pumpAndSettle();

      expect(find.text('新增项目资料'), findsOneWidget);
      expect(find.text('个人空间（仅自己）'), findsOneWidget);
      expect(find.textContaining('CanonicalFact'), findsNothing);

      await tester.tap(find.text('保存条目'));
      await tester.pumpAndSettle();
      expect(find.text('名称不能为空且不超过 40 字'), findsOneWidget);
    },
  );

  testWidgets(
    'Tablet Android FactsScreen shows top Add button without FAB and lays out cards in two columns',
    (tester) async {
      tester.view.physicalSize = const Size(820, 1180);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const facts = <CanonicalFact>[
        CanonicalFact(
          factId: 'f1',
          scopeId: 'personal/u_1',
          label: '发布日期',
          value: '2027-01-15',
          definition: '正式发布窗口',
          version: 1,
          semanticVersion: 1,
        ),
        CanonicalFact(
          factId: 'f2',
          scopeId: 'personal/u_1',
          label: '目标版本',
          value: 'v0.5.0',
          definition: '下一里程碑版本',
          version: 2,
          semanticVersion: 1,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            scopesProvider.overrideWith(
              (ref) async =>
                  CachedData(data: _sampleScopes(), isFromOfflineCache: false),
            ),
            myFactsProvider.overrideWith(
              (ref) async => const CachedData(
                data: facts,
                isFromOfflineCache: false,
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const FactsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.widgetWithText(FilledButton, '新增资料'), findsOneWidget);
      final top1 = tester.getTopLeft(find.text('发布日期')).dy;
      final top2 = tester.getTopLeft(find.text('目标版本')).dy;
      expect(top1, top2);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}

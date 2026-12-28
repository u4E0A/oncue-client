import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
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
import 'package:oncue_client/features/task_detail/task_detail_screen.dart';
import 'package:oncue_client/features/task_detail/task_information_sections.dart';
import 'package:oncue_client/features/task_detail/task_negotiate_dialog.dart';
import 'package:oncue_client/features/task_detail/task_negotiations_section.dart';
import 'package:oncue_client/features/task_detail/task_pending_diff_card.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok_ux';

  @override
  Future<void> writeToken(String instanceId, String token) async {}
}

class _StubReminderService implements ReminderService {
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
  Future<bool> sendTestNotification() async => true;

  @override
  Future<bool> showInstantNotification({
    required String dedupeKey,
    Iterable<String> dedupeKeys = const <String>[],
    required String title,
    required String body,
    required String routePayload,
  }) async => true;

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

class _StaticAuth extends AuthController {
  _StaticAuth(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: const <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

User _user() => const User(
  userId: 'u_1',
  username: 'alice',
  displayName: 'Alice',
  personalScopeId: 'personal/u_1',
  preferences: UserPreferences(),
);

void main() {
  setUpAll(ensureTestDateFormatting);

  void detailCase(String scenario, String description) {
    testWidgets(description, (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dueUtc = DateTime.now().toUtc().add(const Duration(hours: 3));
      Object? lastVersion;
      Map<String, dynamic>? lastPatchBody;
      final taskJson = <String, dynamic>{
        'task_id': 't_main',
        'scope_id': 'team_1',
        'creator_id': 'u_lead',
        'assignee_id': 'u_1',
        'state': 'READY',
        'title': '核心评审准备',
        'checklist': <String>['确认议程'],
        'due_at': dueUtc.toIso8601String(),
        'duration_minutes': 45,
        'time_mode': 'EXACT',
        'rigidity': 'NEGOTIABLE',
        'depends_on': <String>[],
        'version': 2,
      };
      if (scenario == 'done') taskJson['state'] = 'DONE';
      if (scenario == 'exact') {
        taskJson['time_mode'] = 'TBD';
        taskJson['due_at'] = null;
      }
      final depTaskJson = <String, dynamic>{
        'task_id': 't_dep_1',
        'scope_id': 'team_1',
        'creator_id': 'u_lead',
        'assignee_id': 'u_1',
        'state': 'READY',
        'title': '完成前置文档',
        'due_at': dueUtc.toIso8601String(),
        'duration_minutes': 30,
        'time_mode': 'EXACT',
        'rigidity': 'NEGOTIABLE',
        'version': 1,
      };

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/scopes') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'scope_id': 'team_1',
                'name': '核心研发组',
                'liaison_user_id': 'u_lead',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/scopes/team_1/members') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'scope_id': 'team_1',
                'user_id': 'u_lead',
                'display_name': 'Lead',
                'role': 'OWNER',
              },
              <String, dynamic>{
                'scope_id': 'team_1',
                'user_id': 'u_1',
                'display_name': 'Alice',
                'role': 'MEMBER',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/me/schedule') {
          return _json(<String, dynamic>{
            'scheduled_tasks': [taskJson, depTaskJson],
            'flex_tasks': <Object>[],
            'rebalance_requests': <Object>[],
          });
        }
        if (opts.path == '/api/v1/tasks/t_main' && opts.method == 'GET') {
          return _json(<String, dynamic>{'task': taskJson});
        }
        if (opts.path == '/api/v1/tasks/t_main' && opts.method == 'PATCH') {
          lastVersion = opts.headers['If-Match'];
          if (scenario == 'typing') {
            await Future<void>.delayed(const Duration(seconds: 2));
          }
          lastPatchBody = Map<String, dynamic>.from(
            opts.data as Map<String, dynamic>,
          );
          if (scenario == 'typing') {
            taskJson.addAll(lastPatchBody!);
            taskJson['version'] = 3;
          }
          final updated = Map<String, dynamic>.from(taskJson)
            ..addAll(lastPatchBody!)
            ..['version'] = 3;
          return _json(<String, dynamic>{'task': updated});
        }
        if (opts.path == '/api/v1/tasks/t_main/attachments') {
          return _json(<String, dynamic>{'items': <Object>[]});
        }
        if (opts.path == '/api/v1/tasks/t_main/history') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'audit_id': 'aud_1',
                'task_id': 't_main',
                'actor_id': 'u_lead',
                'action': 'unassign_member_removed',
                'created_at': DateTime.now().toUtc().toIso8601String(),
              },
            ],
          });
        }
        if (opts.path == '/api/v1/tasks/t_main/negotiations') {
          return _json(<String, dynamic>{'items': <Object>[]});
        }
        return _json(<String, dynamic>{}, status: 404);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'tok_ux',
          dioOverride: dio,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemTokenStore()),
          reminderServiceProvider.overrideWithValue(_StubReminderService()),
          apiClientProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(
            () => _StaticAuth(
              AuthState(status: AuthStatus.authenticated, user: _user()),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://example.com', name: 'Test');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const TaskDetailScreen(taskId: 't_main'),
                        ),
                      );
                    },
                    child: const Text('OPEN_TASK'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OPEN_TASK'));
      await tester.pumpAndSettle();

      final save = find.byKey(const ValueKey('task-save-btn'));
      final title = find.byType(TextField).first;
      if (scenario == 'done') {
        expect(tester.widget<TextField>(title).enabled, isFalse);
        expect(save, findsNothing);
        return;
      }
      if (scenario == 'remote' || scenario == 'typing') {
        await tester.enterText(title, '本地标题');
        await tester.pumpAndSettle();
      }
      if (scenario == 'typing') {
        await tester.tap(save);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.widget<TextField>(title).enabled, isFalse);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(lastVersion, '"v2"');
        expect(lastPatchBody, {'title': '本地标题'});
        expect(tester.widget<TextField>(title).enabled, isTrue);
        expect(tester.widget<TextField>(title).controller!.text, '本地标题');
        return;
      }
      if (scenario == 'exact' || scenario == 'remote') {
        if (scenario == 'exact') {
          await tester.ensureVisible(find.text('指定时间'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('指定时间'));
        } else {
          taskJson['version'] = 3;
          taskJson['checklist'] = ['远端新步骤'];
          container.invalidate(taskDetailProvider('t_main'));
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          expect(
            find.byKey(const ValueKey('task-external-update-banner')),
            findsOneWidget,
          );
          expect(tester.widget<TextField>(title).controller!.text, '本地标题');
        }
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        expect(lastVersion, isNull);
        return;
      }
      // Custom 45-minute duration stays preserved in dropdown.
      final detailScrollable = find
          .descendant(
            of: find.byType(TaskDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      expect(find.text('45 分钟'), findsOneWidget);

      // Dependencies card adds a candidate task and saves PATCH depends_on.
      final addDepBtn = find.byKey(const ValueKey('task-add-dep-btn'));
      await tester.scrollUntilVisible(
        addDepBtn,
        200,
        scrollable: detailScrollable,
      );
      await tester.drag(detailScrollable, const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(find.text('前置依赖（0）'), findsOneWidget);
      await tester.tap(addDepBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('完成前置文档'));
      await tester.pumpAndSettle();
      expect(find.text('前置依赖（1）'), findsOneWidget);

      // History maps unassign_member_removed cleanly.
      final historyTile = find.text('原始记录与操作日志');
      await tester.scrollUntilVisible(
        historyTile,
        200,
        scrollable: detailScrollable,
      );
      await tester.drag(detailScrollable, const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester.tap(historyTile);
      await tester.pumpAndSettle();
      expect(find.text('成员移除自动取消指派'), findsOneWidget);

      // Dirty PopScope guard warns when attempting to pop back.
      final navState = tester.state<NavigatorState>(find.byType(Navigator));
      navState.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('放弃未保存的修改？'), findsOneWidget);
      await tester.tap(find.text('继续编辑'));
      await tester.pumpAndSettle();
      expect(find.text('前置依赖（1）'), findsOneWidget);

      // Saving persists depends_on in PATCH payload and clears dirty guard.
      await tester.tap(find.byKey(const ValueKey('task-save-btn')));
      await tester.pumpAndSettle();
      expect(lastPatchBody, {
        'depends_on': <String>['t_dep_1'],
      });
    });
  }

  detailCase(
    'dependencies',
    'TaskDetailScreen preserves custom duration, manages dependencies and guards unsaved pop',
  );
  detailCase(
    'remote',
    'Remote changes block save and keyboard shortcuts without replacing the draft',
  );
  detailCase('done', 'Completed tasks are read only');
  detailCase(
    'exact',
    'Exact scheduling requires a date before save or keyboard shortcuts',
  );
  detailCase(
    'typing',
    'Saving locks fields and submits only the title with the original version',
  );

  testWidgets(
    'TaskNegotiateDialog loads presets & submits proposal, and TaskNegotiationsSection renders items',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      Map<String, dynamic>? submittedPayload;
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/tasks/t_1/negotiations/suggestions') {
          return _json(<String, dynamic>{
            'negotiation_presets': [
              <String, dynamic>{
                'suggestion_id': 'sug_1',
                'source': 'deterministic',
                'label': '顺延一天',
                'description': '整体后移 24 小时避开高峰',
                'stance': 'COUNTER_TERMS',
                'raw_message': '建议顺延一天执行',
                'summary_for_recipient': '建议顺延至明日执行',
                'proposed_changes': <String, dynamic>{},
                'impact_summary': <String, dynamic>{},
              },
            ],
            'decline_reasons': <String>[],
          });
        }
        if (opts.path == '/api/v1/tasks/t_1/negotiations' &&
            opts.method == 'POST') {
          submittedPayload = Map<String, dynamic>.from(
            opts.data as Map<String, dynamic>,
          );
          return _json(<String, dynamic>{
            'negotiation': <String, dynamic>{
              'negotiation_id': 'neg_new',
              'task_id': 't_1',
              'scope_id': 'team_1',
              'initiator_id': 'u_1',
              'recipient_id': 'u_lead',
              'kind': 'counter_proposal',
              'status': 'OPEN',
              'stance': 'COUNTER_TERMS',
            },
          });
        }
        if (opts.path == '/api/v1/tasks/t_1/negotiations' &&
            opts.method == 'GET') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'negotiation_id': 'neg_1',
                'task_id': 't_1',
                'scope_id': 'team_1',
                'initiator_id': 'u_1',
                'initiator_name': 'Alice',
                'recipient_id': 'u_lead',
                'kind': 'direct_decline',
                'status': 'OPEN',
                'stance': 'DIRECT_DECLINE',
                'raw_message': '本周已有高优先级排期冲突，暂无法承接',
                'summary_for_recipient': '本周已有高优先级排期冲突，暂无法承接',
              },
            ],
          });
        }
        return _json(<String, dynamic>{}, status: 404);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'tok_neg',
          dioOverride: dio,
        ),
      );
      const task = TaskCard(
        taskId: 't_1',
        scopeId: 'team_1',
        creatorId: 'u_lead',
        assigneeId: 'u_1',
        state: TaskState.pendingConfirm,
        title: '上线排期评审',
        permissions: TaskPermissions(canNegotiate: true),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemTokenStore()),
          reminderServiceProvider.overrideWithValue(_StubReminderService()),
          apiClientProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(
            () => _StaticAuth(
              AuthState(status: AuthStatus.authenticated, user: _user()),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    Builder(
                      builder: (ctx) => ElevatedButton(
                        onPressed: () => showTaskNegotiateDialog(
                          context: ctx,
                          task: task,
                          scopeMembers: const <ScopeMember>[],
                          currentUserId: 'u_1',
                        ),
                        child: const Text('OPEN_NEG'),
                      ),
                    ),
                    TaskNegotiationsSection(
                      task: task,
                      revision: (taskId: task.taskId, version: task.version),
                      scopeMembers: const <ScopeMember>[],
                      currentUserId: 'u_lead',
                      isReadOnly: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Section renders negotiation card from API.
      expect(
        find.byKey(const ValueKey('task-negotiations-card')),
        findsOneWidget,
      );
      expect(find.text('Alice · 直接拒绝'), findsOneWidget);
      expect(find.text('待处理'), findsOneWidget);

      // Open dialog, pick preset chip, submit.
      await tester.tap(find.text('OPEN_NEG'));
      await tester.pumpAndSettle();
      expect(find.text('顺延一天'), findsOneWidget);
      await tester.tap(find.text('顺延一天'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('negotiate-submit-btn')));
      await tester.pumpAndSettle();

      expect(submittedPayload?['stance'], 'COUNTER_TERMS');
      expect(submittedPayload?['raw_message'], '建议顺延一天执行');
    },
  );

  testWidgets(
    'TaskPendingDiffCard formats Web-aligned diff fields and MissingSlotsSection dialog disposes safely',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const Scaffold(
              body: Column(
                children: [
                  TaskPendingDiffCard(
                    pendingDiff: [
                      SubstantiveDiff(
                        fieldName: 'duration_minutes',
                        before: 30,
                        after: 45,
                      ),
                      SubstantiveDiff(
                        fieldName: 'rigidity',
                        before: 'NEGOTIABLE',
                        after: 'HARD_LOCK',
                      ),
                      SubstantiveDiff(
                        fieldName: 'assignee_id',
                        before: 'UNASSIGNED',
                        after: 'u_lead',
                      ),
                    ],
                    membersById: {
                      'u_lead': ScopeMember(
                        scopeId: 'team_1',
                        userId: 'u_lead',
                        displayName: 'Lead',
                      ),
                    },
                    tasksById: <String, TaskCard>{},
                  ),
                  MissingSlotsSection(
                    task: TaskCard(
                      taskId: 't_slot',
                      scopeId: 'team_1',
                      creatorId: 'u_lead',
                      assigneeId: 'u_1',
                      state: TaskState.pendingConfirm,
                      title: '对齐测试环境',
                      missingSlots: [
                        MissingSlot(slotId: 'slot_1', label: '测试环境域名'),
                      ],
                    ),
                    isReadOnly: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('预计耗时: 30 分钟 → 45 分钟'), findsOneWidget);
      expect(find.text('日程锁定: 可协商 → 已锁定'), findsOneWidget);
      expect(find.text('负责人: 待指派 → Lead'), findsOneWidget);

      await tester.tap(find.text('补全'));
      await tester.pumpAndSettle();
      expect(find.text('补全：测试环境域名'), findsOneWidget);

      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'performTaskActionWithFeedback Undo SnackBar works safely after invoking widget is disposed',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final actionCalls = <String>[];
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/tasks/t_undo/actions') {
          final body = opts.data as Map<String, dynamic>;
          final act = body['action']?.toString() ?? '';
          actionCalls.add(act);
          if (act == 'complete') {
            return _json(<String, dynamic>{
              'task': <String, dynamic>{
                'task_id': 't_undo',
                'scope_id': 'team_1',
                'creator_id': 'u_1',
                'assignee_id': 'u_1',
                'state': 'DONE',
                'title': '测试撤回任务',
                'version': 2,
              },
            });
          }
          if (act == 'undo_complete') {
            return _json(<String, dynamic>{
              'task': <String, dynamic>{
                'task_id': 't_undo',
                'scope_id': 'team_1',
                'creator_id': 'u_1',
                'assignee_id': 'u_1',
                'state': 'READY',
                'title': '测试撤回任务',
                'version': 3,
              },
            });
          }
        }
        return _json(<String, dynamic>{}, status: 200);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'tok_undo',
          dioOverride: dio,
        ),
      );
      const task = TaskCard(
        taskId: 't_undo',
        scopeId: 'team_1',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        state: TaskState.ready,
        title: '测试撤回任务',
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemTokenStore()),
          reminderServiceProvider.overrideWithValue(_StubReminderService()),
          apiClientProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(
            () => _StaticAuth(
              AuthState(status: AuthStatus.authenticated, user: _user()),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      var showChild = true;
      late void Function(VoidCallback) outerSetState;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (_, setState) {
                  outerSetState = setState;
                  if (!showChild) return const Text('DISPOSED_VIEW');
                  return Consumer(
                    builder: (ctx, childRef, _) => ElevatedButton(
                      onPressed: () => performTaskActionWithFeedback(
                        context: ctx,
                        ref: childRef,
                        task: task,
                        action: TaskAction.complete,
                      ),
                      child: const Text('COMPLETE_IT'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('COMPLETE_IT'));
      await tester.pumpAndSettle();
      expect(find.text('已完成「测试撤回任务」'), findsOneWidget);
      expect(find.text('撤销'), findsOneWidget);

      // Unmount the invoking Consumer widget before tapping Undo.
      outerSetState(() => showChild = false);
      await tester.pump();
      expect(find.text('DISPOSED_VIEW'), findsOneWidget);

      await tester.tap(find.text('撤销'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(actionCalls, contains('complete'));
      expect(actionCalls, contains('undo_complete'));
    },
  );
}

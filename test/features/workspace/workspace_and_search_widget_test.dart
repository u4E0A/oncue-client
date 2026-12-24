import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
import 'package:oncue_client/features/notifications/notifications_screen.dart';
import 'package:oncue_client/features/schedule/task_time_menu.dart';
import 'package:oncue_client/features/search/command_search_dialog.dart';
import 'package:oncue_client/features/settings/settings_screen.dart';
import 'package:oncue_client/features/settings/workspaces_screen.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok_ws';

  @override
  Future<void> writeToken(String instanceId, String token) async {}
}

class _StubReminderService implements ReminderService {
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
  Future<bool> sendTestNotification() async => true;

  @override
  Future<void> showInstantNotification({
    required String dedupeKey,
    required String title,
    required String body,
    required String routePayload,
  }) async {}

  @override
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
  }) async {}
}

class _StaticAuth extends AuthController {
  _StaticAuth(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;

  @override
  void updateUser(User user) {
    state = state.copyWith(user: user);
  }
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

User _sampleUser({String userId = 'u_1', String username = 'alice'}) => User(
  userId: userId,
  username: username,
  displayName: username == 'alice' ? 'Alice' : 'Member',
  email: 'alice@example.com',
  personalScopeId: 'personal/$userId',
  preferences: const UserPreferences(),
);

Capabilities _caps({required bool billingEnabled}) => Capabilities(
  apiVersion: 'v1',
  serverVersion: '0.2.0',
  initialized: true,
  commercial: CommercialInfo(
    edition: billingEnabled ? 'commercial' : 'community',
    billingEnabled: billingEnabled,
  ),
);

void main() {
  setUpAll(ensureTestDateFormatting);
  Widget themed(Widget home) =>
      buildLocalizedTestApp(home: home, theme: OnCueTheme.light());
  testWidgets(
    'Inline scheduling checks hard conflicts before applying a versioned time-only patch',
    (tester) async {
      const task = TaskCard(
        taskId: 't',
        scopeId: 'team',
        creatorId: 'u_1',
        assigneeId: 'u_1',
        title: '评审',
        state: TaskState.ready,
        timeMode: TimeMode.flexible,
        version: 3,
      );
      final dio = Dio();
      var blocked = true;
      Object? version;
      Map<String, dynamic>? patch;
      final requests = <String>[];
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        requests.add(opts.path);
        final body = opts.data as Map<String, dynamic>;
        if (opts.path.endsWith('/ripple-preview')) {
          return _json({
            'task_id': task.taskId,
            ...body,
            'has_hard_conflict': blocked,
          });
        }
        version = opts.headers['If-Match'];
        patch = body;
        return _json({'task': task.copyWith(version: 4).toJson()});
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'test',
          dioOverride: dio,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(api),
            authControllerProvider.overrideWith(
              () => _StaticAuth(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                ),
              ),
            ),
          ],
          child: themed(
            const Scaffold(
              body: TaskTimeMenu(task: task, busy: false, inline: true),
            ),
          ),
        ),
      );
      await tester.tap(find.text('明天 10:00'));
      await tester.pumpAndSettle();
      expect(requests, ['/api/v1/tasks/t/ripple-preview']);
      expect(patch, isNull);
      expect(find.textContaining('与已锁定日程冲突'), findsOneWidget);
      blocked = false;
      await tester.tap(find.text('明天 10:00'));
      await tester.pumpAndSettle();
      expect(requests.last, '/api/v1/tasks/t');
      expect(version, '"v3"');
      expect(patch!.keys, unorderedEquals(['time_mode', 'due_at']));
      expect(patch!['time_mode'], 'EXACT');
      expect(DateTime.parse(patch!['due_at'] as String).toLocal().hour, 10);
    },
  );
  testWidgets('Archive filter ignores a delayed result for the same query', (
    tester,
  ) async {
    final dio = Dio();
    dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
      final archive = opts.queryParameters['include_archive'] == true;
      if (!archive) await Future<void>.delayed(const Duration(seconds: 2));
      return _json({
        'tasks': [
          {
            'task_id': 't1',
            'scope_id': 's1',
            'creator_id': 'u_1',
            'assignee_id': 'u_1',
            'title': archive ? '报告含归档' : '报告旧结果',
            'state': 'READY',
          },
        ],
      });
    });
    final api = OnCueApiClient(
      OnCueHttpClient(
        baseUrl: 'https://example.com',
        tokenProvider: () async => 'test',
        dioOverride: dio,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(api),
          scopesProvider.overrideWith(
            (_) async =>
                const CachedData(data: <Scope>[], isFromOfflineCache: false),
          ),
        ],
        child: themed(
          Scaffold(
            body: CommandSearchDialog(
              onNavigateRoute: (_) {},
              onOpenQuickCreate: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('command-search-input')),
      '报告',
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byType(FilterChip));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(find.text('报告含归档'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.text('报告含归档'), findsOneWidget);
    expect(find.text('报告旧结果'), findsNothing);
  });
  testWidgets(
    'Unread filter fetches beyond page one and clears loaded rows after mark all read',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 820);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final dio = Dio();
      var allRead = false;
      const n = UserNotificationItem(
        notifId: '51',
        category: NotificationCategory.schedule,
        kind: 'task',
        title: '唯一未读项',
        body: '',
      );
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path.endsWith('/read-all')) {
          allRead = true;
          return _json({'unread_count': 0});
        }
        if (opts.queryParameters['unread_only'] == true) {
          return _json({
            'items': [if (!allRead) n.toJson()],
            'total': allRead ? 0 : 1,
            'unread_count': allRead ? 0 : 1,
          });
        }
        if (opts.queryParameters['offset'] != 50) {
          return _json({'items': [], 'total': 51, 'unread_count': 1});
        }
        return _json({
          'items': [n.toJson()],
          'total': 51,
          'unread_count': 1,
        });
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'test',
          dioOverride: dio,
        ),
      );
      final c = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => _StaticAuth(
              AuthState(
                status: AuthStatus.authenticated,
                user: _sampleUser(),
                capabilities: const Capabilities(),
              ),
            ),
          ),
          apiClientProvider.overrideWithValue(api),
          scopesProvider.overrideWith(
            (_) async =>
                const CachedData(data: <Scope>[], isFromOfflineCache: false),
          ),
          notificationsProvider.overrideWith(
            (_) async => CachedData(
              data: NotificationsResponse(
                unreadCount: allRead ? 0 : 1,
                total: 51,
                items: List.generate(
                  50,
                  (i) => n.copyWith(notifId: '$i', title: '已读项 $i', read: true),
                ),
              ),
              isFromOfflineCache: false,
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: themed(const Scaffold(body: NotificationsScreen())),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('未读'));
      await tester.pumpAndSettle();
      final more = find.byKey(const ValueKey('notif-load-more-btn'));
      expect(find.text('唯一未读项'), findsOneWidget);
      await tester.tap(find.text('全部'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('全部已读'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('全部已读'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('未读'));
      await tester.pumpAndSettle();
      expect(c.read(notificationsProvider).value!.data.unreadCount, 0);
      expect(find.text('唯一未读项'), findsNothing);
    },
  );

  testWidgets(
    'NotificationsScreen keeps clicked unread items visible in-session, supports pagination, and gates billing routes',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final readIds = <String>[];
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/scopes') {
          return _json(<String, dynamic>{'items': <Object>[]});
        }
        if (opts.path == '/api/v1/me/notifications' && opts.method == 'GET') {
          final offset = (opts.queryParameters['offset'] as num?)?.toInt() ?? 0;
          if (offset == 0) {
            return _json(<String, dynamic>{
              'items': [
                <String, dynamic>{
                  'notif_id': 'n_1',
                  'category': 'schedule',
                  'kind': 'task_assigned',
                  'title': '新协作通知',
                  'body': 'Alice 指派了任务给你',
                  'action_type': 'task',
                  'action_target_id': 'task_99',
                  'read': false,
                },
              ],
              'unread_count': 1,
              'total': 2,
            });
          }
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'notif_id': 'n_2',
                'category': 'platform',
                'kind': 'billing.updated',
                'title': '账单状态变更',
                'body': '订阅状态已同步',
                'action_type': 'billing',
                'read': true,
              },
            ],
            'unread_count': 0,
            'total': 2,
          });
        }
        if (opts.path == '/api/v1/me/notifications/n_1/read' &&
            opts.method == 'POST') {
          readIds.add('n_1');
          return _json(<String, dynamic>{'unread_count': 0});
        }
        return _json(<String, dynamic>{}, status: 404);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'tok_ws',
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
              AuthState(
                status: AuthStatus.authenticated,
                user: _sampleUser(),
                capabilities: _caps(billingEnabled: false),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://example.com', name: 'OSS');

      final pushedRoutes = <String>[];
      final router = GoRouter(
        initialLocation: '/notifications',
        routes: [
          GoRoute(
            path: '/notifications',
            builder: (_, _) => const Scaffold(body: NotificationsScreen()),
          ),
          GoRoute(
            path: '/tasks/:id',
            builder: (_, s) {
              pushedRoutes.add(s.uri.toString());
              return const Scaffold(body: Text('TASK_TARGET'));
            },
          ),
          GoRoute(
            path: '/billing',
            builder: (_, s) {
              pushedRoutes.add(s.uri.toString());
              return const Scaffold(body: Text('BILLING_TARGET'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to 未读 tab, tap unread notification -> stays visible cleanly in-session.
      await tester.tap(find.text('未读'));
      await tester.pumpAndSettle();
      expect(find.text('新协作通知'), findsOneWidget);

      await tester.tap(find.text('新协作通知'));
      await tester.pumpAndSettle();
      expect(readIds, contains('n_1'));
      expect(pushedRoutes, contains('/tasks/task_99'));

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('新协作通知'), findsOneWidget);

      // Switch to 全部 and tap load more -> page 2 loads billing notification.
      await tester.tap(find.text('全部'));
      await tester.pumpAndSettle();
      final loadMore = find.byKey(const ValueKey('notif-load-more-btn'));
      expect(loadMore, findsOneWidget);
      await tester.tap(loadMore);
      await tester.pumpAndSettle();
      expect(find.text('账单状态变更'), findsOneWidget);

      // Community server (billingEnabled: false): tapping billing notification must NOT navigate to /billing.
      pushedRoutes.clear();
      await tester.tap(find.text('账单状态变更'));
      await tester.pumpAndSettle();
      expect(pushedRoutes, isEmpty);
    },
  );

  testWidgets(
    'CommandSearchDialog queries /api/v1/me/search with include_archive toggle and renders results',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final queries = <Map<String, dynamic>>[];
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/scopes') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'scope_id': 'team_1',
                'name': '核心研发组',
                'liaison_user_id': 'u_1',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/scopes/team_1/members') {
          return _json(<String, dynamic>{'items': <Object>[]});
        }
        if (opts.path == '/api/v1/me/search') {
          queries.add(Map<String, dynamic>.from(opts.queryParameters));
          return _json(<String, dynamic>{
            'tasks': [
              <String, dynamic>{
                'task_id': 't_search_1',
                'scope_id': 'team_1',
                'creator_id': 'u_1',
                'assignee_id': 'u_1',
                'state': 'READY',
                'title': '方案评审最终稿',
              },
            ],
            'facts': [
              <String, dynamic>{
                'fact_id': 'f_search_1',
                'scope_id': 'team_1',
                'label': '评审规范',
                'definition': '架构评审准入标准',
                'value': '通过安全基线',
              },
            ],
            'members': [
              <String, dynamic>{
                'user_id': 'u_bob',
                'username': 'bob',
                'display_name': 'Bob 方案负责人',
                'scope_id': 'team_1',
              },
            ],
          });
        }
        return _json(<String, dynamic>{}, status: 404);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'tok_search',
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
              AuthState(status: AuthStatus.authenticated, user: _sampleUser()),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://example.com', name: 'OSS');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: CommandSearchDialog(
                onNavigateRoute: (_) {},
                onOpenQuickCreate: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('command-search-input')),
        '方案评审',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(queries.last['q'], '方案评审');
      expect(queries.last.containsKey('include_archive'), isFalse);
      expect(find.text('方案评审最终稿'), findsOneWidget);
      expect(find.textContaining('评审规范'), findsOneWidget);
      expect(find.textContaining('Bob 方案负责人'), findsOneWidget);

      await tester.tap(find.text('含归档'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(queries.last['include_archive'], isTrue);
    },
  );

  testWidgets(
    'WorkspacesSettingsScreen and SettingsScreen manage team scopes, invites, members, profile, and foreground popup preference',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      var scopeName = '核心研发组';
      final members = <Map<String, dynamic>>[
        <String, dynamic>{
          'scope_id': 'team_1',
          'user_id': 'u_1',
          'username': 'alice',
          'display_name': 'Alice',
          'role': 'OWNER',
        },
        <String, dynamic>{
          'scope_id': 'team_1',
          'user_id': 'u_bob',
          'username': 'bob',
          'display_name': 'Bob',
          'role': 'MEMBER',
        },
      ];
      String? updatedRole;
      final calls = <String>[];

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        calls.add('${opts.method} ${opts.path}');
        if (opts.path == '/api/v1/scopes' && opts.method == 'GET') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'scope_id': 'personal/u_1',
                'name': '个人空间',
                'liaison_user_id': 'u_1',
              },
              <String, dynamic>{
                'scope_id': 'team_1',
                'name': scopeName,
                'liaison_user_id': 'u_1',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/scopes/personal%2Fu_1/members') {
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'scope_id': 'personal/u_1',
                'user_id': 'u_1',
                'username': 'alice',
                'display_name': 'Alice',
                'role': 'OWNER',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/scopes/team_1/members' &&
            opts.method == 'GET') {
          return _json(<String, dynamic>{'items': members});
        }
        if (opts.path == '/api/v1/scopes/team_1' && opts.method == 'PATCH') {
          final body = opts.data as Map<String, dynamic>;
          scopeName = body['name'].toString();
          return _json(<String, dynamic>{
            'scope': <String, dynamic>{
              'scope_id': 'team_1',
              'name': scopeName,
              'liaison_user_id': 'u_1',
            },
          });
        }
        if (opts.path == '/api/v1/scopes/team_1/invites' &&
            opts.method == 'POST') {
          return _json(<String, dynamic>{
            'invite_code': 'INV_TEAM_9',
            'scope_id': 'team_1',
            'expires_at': DateTime.now()
                .toUtc()
                .add(const Duration(days: 7))
                .toIso8601String(),
          });
        }
        if (opts.path == '/api/v1/users/search') {
          final carolJoined = members.any((m) => m['username'] == 'carol');
          return _json(<String, dynamic>{
            'items': [
              <String, dynamic>{
                'username': 'carol',
                'display_name': 'Carol',
                'email_masked': 'c***@example.com',
                'already_in_scope': carolJoined,
              },
            ],
          });
        }
        if (opts.path == '/api/v1/scopes/team_1/members/add-user' &&
            opts.method == 'POST') {
          final newMember = <String, dynamic>{
            'scope_id': 'team_1',
            'user_id': 'u_carol',
            'username': 'carol',
            'display_name': 'Carol',
            'role': 'MEMBER',
          };
          members.add(newMember);
          return _json(<String, dynamic>{
            'member': newMember,
            'reclaimed_tasks': 0,
          });
        }
        if (opts.path == '/api/v1/scopes/team_1/members/u_bob/role' &&
            opts.method == 'PATCH') {
          updatedRole = (opts.data as Map<String, dynamic>)['role'].toString();
          members[1]['role'] = updatedRole;
          return _json(<String, dynamic>{'member': members[1]});
        }
        if (opts.path == '/api/v1/scopes/team_1/members/u_bob' &&
            opts.method == 'DELETE') {
          members.removeWhere((m) => m['user_id'] == 'u_bob');
          return _json(<String, dynamic>{
            'removed': true,
            'scope_id': 'team_1',
            'user_id': 'u_bob',
            'unassigned_tasks': 1,
          });
        }
        if (opts.path == '/api/v1/auth/sessions') {
          return _json(<String, dynamic>{'items': <Object>[]});
        }
        return _json(<String, dynamic>{}, status: 404);
      });

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://example.com',
          tokenProvider: () async => 'tok_admin',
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
              AuthState(
                status: AuthStatus.authenticated,
                user: _sampleUser(),
                capabilities: _caps(billingEnabled: false),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(baseUrl: 'https://example.com', name: 'OSS');

      // 1) WorkspacesSettingsScreen flows.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const WorkspacesSettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Personal space renders read-only info card first.
      expect(find.text('仅自己可见'), findsOneWidget);

      // Select team workspace, rename, generate invite, search & add Carol, promote Bob, remove Bob.
      await tester.tap(find.text('核心研发组'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('workspace-edit-btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('edit-workspace-name-input')),
        '新研发团队',
      );
      await tester.tap(find.byKey(const ValueKey('save-workspace-edit-btn')));
      await tester.pumpAndSettle();
      expect(scopeName, '新研发团队');

      await tester.tap(
        find.byKey(const ValueKey('workspace-create-invite-btn')),
      );
      await tester.pumpAndSettle();
      expect(find.text('INV_TEAM_9'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('workspace-user-search-input')),
        'carol',
      );
      await tester.tap(find.byKey(const ValueKey('workspace-user-search-btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-user-carol')));
      await tester.pumpAndSettle();
      expect(find.text('已在工作区'), findsOneWidget);
      expect(find.text('Carol'), findsWidgets);

      final wsScrollable = find
          .descendant(
            of: find.byType(WorkspacesSettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(wsScrollable, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('role-menu-u_bob')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('设为管理员'));
      await tester.pumpAndSettle();
      expect(updatedRole, 'ADMIN');

      await tester.tap(find.byKey(const ValueKey('remove-member-u_bob')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认移除'));
      await tester.pumpAndSettle();
      expect(find.text('Bob'), findsNothing);

      // 2) SettingsScreen embeds Workspaces entry, AccountSettingsCard, and foreground switch.
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            home: const Scaffold(body: SettingsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('settings-workspaces-entry')),
        findsOneWidget,
      );
      final fgSwitch = find.byKey(const ValueKey('suppress-fg-notif-switch'));
      expect(fgSwitch, findsOneWidget);
      await tester.tap(fgSwitch);
      await tester.pumpAndSettle();
      expect(
        container
            .read(instanceRegistryStoreProvider)
            .loadSuppressForegroundNotifications(),
        isFalse,
      );

      final accountCard = find.byKey(const ValueKey('account-settings'));
      expect(accountCard, findsOneWidget);
      expect(find.byKey(const ValueKey('save-profile-btn')), findsOneWidget);
    },
  );
}

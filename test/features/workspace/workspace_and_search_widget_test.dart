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
import 'package:oncue_client/features/facts/facts_screen.dart';
import 'package:oncue_client/features/inbox/inbox_screen.dart';
import 'package:oncue_client/features/notifications/notifications_screen.dart';
import 'package:oncue_client/features/schedule/task_time_menu.dart';
import 'package:oncue_client/features/search/command_search_dialog.dart';
import 'package:oncue_client/features/settings/settings_screen.dart';
import 'package:oncue_client/features/settings/workspaces_screen.dart';
import 'package:oncue_client/features/workspace/desktop_navigation.dart';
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
  serverVersion: '0.4.0',
  initialized: true,
  commercial: CommercialInfo(
    edition: billingEnabled ? 'commercial' : 'community',
    billingEnabled: billingEnabled,
    subscriptionManagement: billingEnabled,
    checkoutEnabled: billingEnabled,
    quotaEnforcementEnabled: billingEnabled,
  ),
);

void main() {
  setUpAll(ensureTestDateFormatting);
  Widget themed(Widget home) =>
      buildLocalizedTestApp(home: home, theme: OnCueTheme.light());
  const desktops = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.macOS,
  });

  test('model settings and workspace links use the server contract', () async {
    final requests = <RequestOptions>[];
    final dio = Dio()
      ..httpClientAdapter = _FakeHttpAdapter((opts) async {
        requests.add(opts);
        return _json({
          if (opts.method == 'GET')
            'items': [
              {
                'source_scope_id': 'design',
                'target_scope_id': 'dev',
                'tier': 'SCOPED',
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
    await api.saveModelConnection(
      url: 'https://example.com/v1',
      key: 'test',
      model: 'default',
      planning: 'planner',
      negotiation: '',
    );
    expect(requests.single.method, 'PUT');
    expect(requests.single.path, '/api/v1/me/llm-config');
    expect(requests.single.data, {
      'base_url': 'https://example.com/v1',
      'api_key': 'test',
      'model': 'default',
      'planning_model': 'planner',
    });
    await api.setScopeLink('design', 'dev', 'SCOPED');
    expect(requests.last.method, 'POST');
    expect(requests.last.path, '/api/v1/scopes/design/links');
    expect(requests.last.data, {'target_scope_id': 'dev', 'tier': 'SCOPED'});
    final links = await api.listScopeLinks('design');
    expect(requests.last.method, 'GET');
    expect(requests.last.path, '/api/v1/scopes/design/links');
    expect(links.single, (source: 'design', target: 'dev', tier: 'SCOPED'));
  });

  const team = Scope(
    scopeId: 'design',
    name: '设计组',
    liaisonUserId: 'u_1',
    governance: ScopeGovernancePolicy(),
  );
  const member = ScopeMember(
    scopeId: 'design',
    userId: 'u_2',
    displayName: '设计同事',
    uniqueAliases: ['设计甲'],
  );
  Future<ProviderContainer> desktopContainer(
    List<RequestOptions> requests, {
    bool offline = false,
    bool billing = false,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dio = Dio()
      ..httpClientAdapter = _FakeHttpAdapter((opts) async {
        requests.add(opts);
        if (opts.path.endsWith('/llm-config')) {
          return _json({
            'source': 'managed_official',
            'configured': true,
            'allow_user_byok': false,
            'ai_quota': {
              'daily_limit': 5,
              'used_today': 1,
              'remaining_today': 4,
            },
          });
        }
        if (opts.path.endsWith('/tokens')) {
          if (opts.method == 'POST') {
            return _json({'token': 'oc_bot_test_token'});
          }
          return _json({
            'items': [
              {
                'name': '集成令牌',
                'token_id': 't1',
                'token_type': 'pat',
                'token_prefix': 'prefix',
                'token': 'not-for-display',
                'permissions': ['tasks:read'],
              },
            ],
          });
        }
        if (opts.path.endsWith('/webhooks')) {
          return _json({
            'items': [
              {
                'webhook_id': 'w1',
                'url': 'https://example.com/hooks?signature=secret-query',
                'active': true,
                'events': ['task.completed'],
              },
            ],
          });
        }
        return _json({'items': [], 'unread_count': 0});
      });
    final api = OnCueApiClient(
      OnCueHttpClient(
        baseUrl: 'https://example.com',
        tokenProvider: () async => 'test',
        dioOverride: dio,
      ),
    );
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        tokenStoreProvider.overrideWithValue(_MemTokenStore()),
        reminderServiceProvider.overrideWithValue(_StubReminderService()),
        apiClientProvider.overrideWithValue(api),
        authControllerProvider.overrideWith(
          () => _StaticAuth(
            AuthState(
              status: AuthStatus.authenticated,
              user: _sampleUser(),
              isOfflineSession: offline,
              capabilities: _caps(billingEnabled: billing)
                  .copyWith(quotaEnforcementEnabled: true),
            ),
          ),
        ),
        scopesProvider.overrideWith(
          (_) async => const CachedData(
            data: [
              team,
              Scope(
                scopeId: 'personal/u_1',
                name: 'private',
                liaisonUserId: 'u_1',
                effectiveTier: 'PERSONAL',
              ),
            ],
            isFromOfflineCache: false,
          ),
        ),
        membersByScopeProvider.overrideWith(
          (_) async => const CachedData(
            data: {
              'design': [
                member,
                ScopeMember(
                  scopeId: 'design',
                  userId: 'u_1',
                  displayName: 'Alice',
                  role: ScopeRole.owner,
                ),
              ],
              'other': [
                ScopeMember(
                  scopeId: 'other',
                  userId: 'u_2',
                  displayName: '其他组名称',
                ),
              ],
            },
            isFromOfflineCache: false,
          ),
        ),
        myFactsProvider.overrideWith(
          (_) async => CachedData(
            data: List.generate(
              24,
              (i) => CanonicalFact(
                factId: 'f$i',
                scopeId: 'design',
                label: '项目资料 $i',
                definition: '版本说明',
                value: 'v$i',
                referenceCount: i,
              ),
            ),
            isFromOfflineCache: offline,
          ),
        ),
        myInboxProvider.overrideWith(
          (_) async => CachedData(
            data: const MyInboxResponse(
              pendingConfirm: [
                TaskCard(
                  taskId: 'task',
                  scopeId: 'design',
                  creatorId: 'u_2',
                  assigneeId: 'u_1',
                  state: TaskState.pendingConfirm,
                  title: '确认设计',
                  pendingDiff: [
                    SubstantiveDiff(
                      fieldName: 'duration_minutes',
                      before: 30,
                      after: 15,
                    ),
                  ],
                  permissions: TaskPermissions(canNegotiate: true),
                ),
              ],
            ),
            isFromOfflineCache: offline,
          ),
        ),
        notificationsProvider.overrideWith(
          (_) async => const CachedData(
            data: NotificationsResponse(
              total: 2,
              unreadCount: 2,
              items: [
                UserNotificationItem(
                  notifId: 'a',
                  title: '新指派',
                  body: '请确认',
                  category: NotificationCategory.schedule,
                  kind: 'task.assigned',
                  actionType: 'task',
                  actionTargetId: 't',
                  detail: {
                    'actor': '小林',
                    'label': {'unexpected': 'private-key'},
                    'secret': 'private-key',
                  },
                ),
                UserNotificationItem(
                  notifId: 'b',
                  title: '设备登录',
                  body: '已登录',
                  category: NotificationCategory.security,
                  kind: 'login',
                ),
              ],
            ),
            isFromOfflineCache: false,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(instanceRegistryProvider.notifier)
        .upsertAndActivate(baseUrl: 'https://example.com', name: 'OnCue');
    return container;
  }

  Future<void> pumpPage(
    WidgetTester tester,
    ProviderContainer container,
    Widget screen, {
    double width = 980,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 860);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: themed(Scaffold(body: screen)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Mobile settings open AI and integration pages without loading billing',
    (tester) async {
      final requests = <RequestOptions>[];
      final container = await desktopContainer(requests);
      await pumpPage(tester, container, const SettingsScreen(), width: 360);
      for (final tab in ['ai', 'developer']) {
        final entry = find.byKey(ValueKey('settings-$tab-entry'));
        await tester.ensureVisible(entry);
        await tester.tap(entry);
        await tester.pumpAndSettle();
        expect(
          find.textContaining(tab == 'ai' ? '站点托管' : '集成令牌'),
          findsOneWidget,
        );
        expect(find.textContaining('secret-query'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      expect(requests.where((r) => r.path.contains('billing')), isEmpty);
    },
  );
  testWidgets(
    'Desktop settings keep edits, load private tabs on demand and hide commercial data in community mode',
    (tester) async {
      final requests = <RequestOptions>[];
      final container = await desktopContainer(requests);
      await pumpPage(tester, container, const SettingsScreen());
      Future<void> open(String section) async {
        await tester.tap(find.byKey(ValueKey('settings-$section-entry')));
        await tester.pumpAndSettle();
      }

      expect(
        find.byKey(const ValueKey('settings-billing-entry')),
        findsNothing,
      );
      expect(
        requests.where(
          (r) => r.path.endsWith('/tokens') || r.path.endsWith('/llm-config'),
        ),
        isEmpty,
      );
      await tester.enterText(
        find.byKey(const ValueKey('profile-display-name-input')),
        '草稿名字',
      );
      await open('preferences');
      expect(
        find.byKey(const ValueKey('save-preferences-btn')),
        findsOneWidget,
      );
      await open('account');
      expect(find.text('草稿名字'), findsOneWidget);
      await open('ai');
      expect(find.textContaining('站点托管'), findsOneWidget);
      expect(find.textContaining('已用 1'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await open('developer');
      expect(find.text('集成令牌'), findsOneWidget);
      expect(find.textContaining('not-for-display'), findsNothing);
      expect(find.textContaining('secret-query'), findsNothing);
      expect(find.text('https://example.com/hooks'), findsOneWidget);
      await open('workspaces');
      await tester.tap(find.widgetWithText(ChoiceChip, '设计组'));
      await tester.pumpAndSettle();
      expect(find.text('成员权限设置'), findsOneWidget);
      expect(requests.where((r) => r.path.contains('billing')), isEmpty);
      expect(tester.takeException(), isNull);
    },
    variant: desktops,
  );

  testWidgets(
    'Desktop AI usage follows server capabilities and billing is lazy',
    (tester) async {
      final requests = <RequestOptions>[];
      final container = await desktopContainer(requests, billing: true);
      container.read(desktopSettingsTabProvider.notifier).state =
          DesktopSettingsTab.ai;
      await pumpPage(tester, container, const SettingsScreen(), width: 540);
      expect(
        find.byKey(const ValueKey('settings-billing-entry')),
        findsOneWidget,
      );
      expect(find.textContaining('已用 1 / 5'), findsOneWidget);
      expect(requests.where((r) => r.path.contains('billing')), isEmpty);
      expect(tester.takeException(), isNull);
    },
    variant: desktops,
  );

  testWidgets(
    'Desktop notifications expand safely and mark only the selected group',
    (tester) async {
      final requests = <RequestOptions>[];
      await pumpPage(
        tester,
        await desktopContainer(requests),
        const NotificationsScreen(),
      );
      expect(find.text('小林'), findsNothing);
      await tester.tap(find.text('新指派'));
      await tester.pumpAndSettle();
      expect(find.text('小林'), findsOneWidget);
      expect(find.textContaining('private-key'), findsNothing);
      expect(find.text('查看任务'), findsOneWidget);
      await tester.tap(find.text('系统通知'));
      await tester.pumpAndSettle();
      expect(find.text('设备登录'), findsOneWidget);
      expect(find.text('新指派'), findsNothing);
      await tester.tap(find.text('仅标本类已读'));
      await tester.pumpAndSettle();
      expect(
        requests
            .where((r) => r.path.endsWith('/read-all'))
            .map((r) => (r.data as Map)['category']),
        ['platform', 'security'],
      );
    },
    variant: desktops,
  );

  testWidgets(
    'Desktop fact cards reflow, clear stale search and scroll to the requested result',
    (tester) async {
      final container = await desktopContainer([]);
      await pumpPage(tester, container, const FactsScreen());
      Finder item(int id) => find.text('项目资料 $id');
      expect(tester.getTopLeft(item(0)).dy, tester.getTopLeft(item(1)).dy);
      expect(find.byType(FloatingActionButton), findsNothing);
      tester.view.physicalSize = const Size(540, 860);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(item(0)).dy,
        lessThan(tester.getTopLeft(item(1)).dy),
      );
      await tester.enterText(find.byType(TextField), 'missing');
      await tester.pumpAndSettle();
      expect(item(19), findsNothing);
      container.read(factFocusProvider.notifier).state = (
        factId: 'f19',
        request: Object(),
      );
      await tester.pumpAndSettle();
      expect(item(19).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: desktops,
  );

  testWidgets(
    'Desktop inbox shows the scoped assigner and changes even while offline',
    (tester) async {
      final requests = <RequestOptions>[];
      await pumpPage(
        tester,
        await desktopContainer(requests, offline: true),
        const InboxScreen(),
        width: 480,
      );
      expect(find.textContaining('由 设计同事 指派'), findsOneWidget);
      expect(find.textContaining('其他组名称'), findsNothing);
      expect(
        find.byKey(const ValueKey('task-pending-diff-card')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
      expect(requests, isEmpty);
    },
    variant: desktops,
  );

  test(
    'Workspace/org Bot requests reject invalid scopes while personal Bot allows personal scope',
    () async {
      final requests = <RequestOptions>[];
      final api = (await desktopContainer(requests)).read(apiClientProvider)!;
      for (final scope in [
        <String>[],
        ['personal/u_1'],
        ['design', 'personal/u_1'],
      ]) {
        await expectLater(
          api.issueToken(
            name: 'bot',
            bot: true,
            botKind: 'workspace',
            scopes: scope,
            permissions: ['tasks:read'],
          ),
          throwsArgumentError,
        );
      }
      expect(requests, isEmpty);
      await api.issueToken(
        name: 'personal-bot',
        bot: true,
        botKind: 'personal',
        scopes: ['personal/u_1'],
        permissions: ['tasks:read'],
        allowDirectWrite: false,
      );
      expect(requests, hasLength(1));
      expect(requests.single.data['bot_kind'], 'personal');
      expect(requests.single.data['allow_direct_write'], isFalse);
    },
  );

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
      await tester.tap(find.text('1 未读'));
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
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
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

      // 2) Mobile SettingsScreen embeds Workspaces entry, AccountSettingsCard, and foreground switch.
      tester.view.physicalSize = const Size(390, 1400);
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

  testWidgets(
    'Tablet Android SettingsScreen renders tabbed DesktopSettings layout',
    (tester) async {
      final requests = <RequestOptions>[];
      final container = await desktopContainer(requests);
      await pumpPage(tester, container, const SettingsScreen(), width: 820);
      expect(
        find.byKey(const ValueKey('settings-account-entry')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('settings-preferences-entry')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('settings-device-entry')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('settings-workspaces-entry')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}

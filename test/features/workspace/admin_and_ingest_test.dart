import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/admin_session.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/admin/admin_console.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/ingest/ingest_dialog.dart';
import 'package:oncue_client/features/ingest/review_panel.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';

import '../../helpers/localized_test_app.dart';

const _user = User(
  userId: 'u1',
  username: 'alice',
  displayName: '林晓',
  isInstanceAdmin: true,
  personalScopeId: 'personal/u1',
  preferences: UserPreferences(),
);
const _scope = Scope(scopeId: 'team', name: '设计组', liaisonUserId: 'u1');
const _member = ScopeMember(scopeId: 'team', userId: 'u2', displayName: '李明');

class _Auth extends AuthController {
  _Auth(this.initial);
  final AuthState initial;
  @override
  AuthState build() => initial;
  @override
  Future<void> refreshCapabilitiesOnly() async {}
}

Map<String, dynamic> _waiting(String kind) => {
  'run': {
    'run_id': 'r1',
    'scope_id': 'team',
    'status': 'WAITING_HUMAN',
    'stage': 'waiting_human',
    'interrupt_payload': {
      'kind': kind,
      'drafts': [
        {
          'draft_id': 'a',
          'title': '整理交付清单',
          'checklist': ['核对设计稿'],
          'deliverable': '交付清单',
          'assignee_id': 'u2',
          'time_mode': 'EXACT',
          'duration_minutes': 45,
          'exact_datetime': '2026-12-28T09:30:00+08:00',
          'source_span_id': 's1',
          'source_excerpt': '李明负责整理交付清单，周一上午九点半开始。',
          'fact_refs': ['f1'],
        },
        {
          'draft_id': 'b',
          'title': '组织评审会',
          'assignee_id': 'u1',
          'time_mode': 'FLEXIBLE',
          'duration_minutes': 30,
          'depends_on_draft_ids': ['a'],
          'source_excerpt': '林晓本周组织一次内部评审。',
        },
      ],
      'source_spans': [
        {'draft_id': 'a', 'span_id': 's1', 'excerpt': '李明负责整理交付清单，周一上午九点半开始。'},
        {'draft_id': 'b', 'span_id': 's2', 'excerpt': '林晓本周组织一次内部评审。'},
      ],
      'fact_candidates': [
        {'label': '评审会议室', 'value': '研发楼 3F', 'definition': '周会地点'},
        {'label': '交付版本', 'value': 'v1.2', 'definition': '本次交付使用的版本号'},
      ],
      'obsolete_notes': ['旧版会议室安排已取消。'],
    },
  },
};

class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool billing = false, expire = false, badPassword = false, uncertain = false;
  String kind = 'staging_inbox';
  int logouts = 0;
  late final http = OnCueHttpClient(
    baseUrl: 'https://example.com',
    tokenProvider: () async => 'ordinary',
    onUnauthorized: () {
      logouts++;
    },
    dioOverride: Dio()..httpClientAdapter = this,
  );
  ResponseBody json(Map<String, dynamic> body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(o);
    final p = o.path;
    if (p.endsWith('/step-up')) {
      return badPassword
          ? json({'code': 'BAD_PASSWORD'}, 401)
          : json({
              'admin': {'user_id': 'u1'},
              'admin_token': 'step-up',
              'expires_at': DateTime.now()
                  .add(const Duration(minutes: 10))
                  .toUtc()
                  .toIso8601String(),
            });
    }
    if (p.startsWith('/api/v1/admin/')) {
      if (expire) return json({'code': 'ADMIN_SESSION_REQUIRED'}, 401);
      if (p.endsWith('/billing/overview')) {
        return json({
          'stats': {'total_orders': 5, 'active_subscriptions': 3},
          'channels': [
            {
              'channel_id': 'one',
              'display_name': '渠道一',
              'environment': 'sandbox',
              'enabled': true,
              'schema': {
                'public_fields': [
                  {'key': 'alias', 'label': '商户名称', 'input_type': 'text'},
                ],
                'secret_fields': [
                  {'key': 'key', 'label': '渠道密钥', 'input_type': 'password'},
                ],
              },
              'secret_fields_set': {'key': true},
            },
          ],
          'settings': {
            'default_currency': 'CNY',
            'enabled_currencies': [
              {
                'code': 'CNY',
                'name': '人民币',
                'symbol': '¥',
                'minor_unit': 2,
                'enabled': true,
              },
            ],
          },
          'plans': [
            {
              'plan_id': 'team',
              'subject_type': 'user',
              'display_name': '团队版',
              'currency': 'CNY',
              'monthly_price_cents': 1234,
              'is_active': true,
            },
          ],
        });
      }
      if (p.endsWith('/overview')) {
        return json({
          'stats': {
            'total_users': 65,
            'active_users': 61,
            'disabled_users': 4,
            'verified_email_users': 52,
            'active_sessions': 38,
            'active_admin_sessions': 1,
            'admin_users': 2,
            'total_scopes': 12,
            'total_tasks': 326,
            'total_attachments': 25,
            'attachment_size_bytes': 32800000,
            'pending_notifications': 8,
            'db_size_bytes': 10876543,
          },
          'settings': {
            'site_name': 'OnCue',
            'smtp_configured': true,
            'registration_mode': 'invite_only',
            'llm_configured': true,
            'llm_source': 'admin_db',
            'llm_model': 'model-1',
            'has_llm_api_key': true,
            'default_locale': 'zh-CN',
            'smtp_port': 587,
            'default_timezone': 'Asia/Shanghai',
          },
          'commercial': {'billing_enabled': billing},
          'runtime': {
            'coordination_mode': 'memory',
            'redis_healthy': true,
            'node_id': 'node-test',
          },
          'storage_backend': 'sqlite',
          'blob_backend': 'local',
        });
      }
      if (p.endsWith('/audit-logs')) {
        return json({
          'items': [
            {
              'action': 'settings.updated',
              'summary': '更新站点设置',
              'actor_label': '林晓',
              'created_at': '2026-12-25T10:20:00Z',
            },
            {
              'action': 'admin.login',
              'summary': '管理员身份验证通过',
              'actor_label': '林晓',
              'created_at': '2026-12-25T09:23:00Z',
            },
          ],
          'total': 2,
        });
      }
      if (p.endsWith('/users')) {
        return json({
          'items': [
            {
              'user_id': 'u2',
              'display_name': '李明',
              'email': 'li@example.com',
              'username': 'ming',
              'email_verified': true,
            },
            {
              'user_id': 'u1',
              'username': 'alice',
              'display_name': '林晓',
              'is_instance_admin': true,
            },
          ],
          'total': 2,
        });
      }
      if (p.endsWith('/prompts')) {
        return json({
          'items': [
            {
              'prompt_key': 'p',
              'title': '任务提取',
              'active_version': 1,
              'active_content': '整理以下内容',
              'description': '提取草稿',
              'variables': ['input'],
              'versions': [],
            },
          ],
        });
      }
      return json({});
    }
    if (p.endsWith('/ingest')) return json(_waiting(kind));
    if (p.endsWith('/resume') && uncertain) {
      return json({'code': 'UNAVAILABLE'}, 503);
    }
    if (p.contains('/runs/')) {
      return json({
        'run': {
          'run_id': 'r1',
          'scope_id': 'team',
          'status': o.method == 'DELETE' ? 'CANCELLED' : 'COMPLETED',
          'result': {
            'committed_task_ids': ['t1'],
            'committed_fact_ids': ['f1'],
          },
        },
      });
    }
    return json({});
  }

  @override
  void close({bool force = false}) {}
}

AuthState _auth({bool billing = false}) => AuthState(
  status: AuthStatus.authenticated,
  user: _user,
  capabilities: Capabilities(
    apiVersion: 'v1',
    serverVersion: '0.4.0',
    adminEnabled: true,
    llmConfigured: true,
    commercial: CommercialInfo(
      edition: billing ? 'commercial' : 'community',
      billingEnabled: billing,
      subscriptionManagement: billing,
      checkoutEnabled: billing,
      quotaEnforcementEnabled: billing,
    ),
  ),
);

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  bool ingest = false,
  double width = 1280,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 840);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => _Auth(_auth(billing: server.billing)),
        ),
        httpClientProvider.overrideWithValue(server.http),
        sseClientProvider.overrideWithValue(null),
        membersByScopeProvider.overrideWith(
          (_) async => const CachedData(
            data: {
              'team': [_member],
            },
            isFromOfflineCache: false,
          ),
        ),
      ],
      child: buildLocalizedTestApp(
        theme: OnCueTheme.light(),
        home: ingest
            ? Scaffold(
                body: Builder(
                  builder: (ctx) => TextButton(
                    onPressed: () =>
                        showIngestDialog(ctx, [_scope], 'team', '会议纪要'),
                    child: const Text('打开'),
                  ),
                ),
              )
            : const AdminConsole(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (ingest) {
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
  }
}

Finder _key(String id) => find.byKey(ValueKey(id));
Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(_key(id));
  await tester.tap(_key(id));
  await tester.pumpAndSettle();
}

Future<void> _unlock(WidgetTester tester) async {
  await tester.enterText(_key('admin-password'), 'test');
  await _tap(tester, 'admin-unlock');
}

void main() {
  setUpAll(ensureTestDateFormatting);
  const desktops = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.macOS,
  });
  test('plan price fields round trip across currency precisions without floating point', () {
    expect(parseBillingAmount('12.34', 2), 1234);
    expect(parseBillingAmount('1.1', 0), isNull);
    expect(parseBillingAmount('.035', 3), 35);
    expect(parseBillingAmount('1.005', 2), isNull);
    expect(parseBillingAmount('-2', 0), isNull);
    expect(parseBillingAmount('9007199254740992', 0), isNull);
    for (final digits in [0, 1, 2, 3, 4]) {
      expect(
        parseBillingAmount(billingAmountText(9007199254740991, digits), digits),
        9007199254740991,
      );
    }
  });
  test('admin access requires all three guards', () {
    final a = _auth();
    expect(a.canAdminister, isTrue);
    expect(
      a.copyWith(user: _user.copyWith(isInstanceAdmin: false)).canAdminister,
      isFalse,
    );
    expect(
      a
          .copyWith(capabilities: a.capabilities!.copyWith(adminEnabled: false))
          .canAdminister,
      isFalse,
    );
    expect(a.copyWith(isOfflineSession: true).canAdminister, isFalse);
  });
  test('admin credentials stay per session and are never sent on ordinary requests', () async {
    final server = _Server();
    final session = AdminSession(server.http, userId: 'u1', onExpired: () {});
    addTearDown(session.close);
    await expectLater(session.request('/users'), throwsStateError);
    server.badPassword = true;
    await expectLater(
      session.unlock('test'),
      throwsA(isA<ApiProblemException>()),
    );
    expect(server.logouts, 0);
    server.badPassword = false;
    await session.unlock('test');
    expect(server.requests.last.headers.containsKey('X-Admin-Token'), isFalse);
    await session.request('/users');
    expect(server.requests.last.headers['X-Admin-Token'], 'step-up');
    expect(server.requests.last.headers['Authorization'], 'Bearer ordinary');
    expect(server.requests.last.followRedirects, isFalse);
    await server.http.getJson('/api/v1/me');
    expect(server.requests.last.headers.containsKey('X-Admin-Token'), isFalse);
    await session.close();
    expect(server.requests.last.path, endsWith('/auth/logout'));
    await expectLater(session.request('/users'), throwsStateError);
  });
  testWidgets(
    'admin sections, changed settings only, community isolation and reauthentication',
    (tester) async {
      final server = _Server();
      await _pump(tester, server);
      expect(server.requests, isEmpty);
      await _unlock(tester);
      expect(find.text('326'), findsOneWidget);
      expect(_key('admin-billing'), findsNothing);
      await _tap(tester, 'admin-users');
      await _tap(tester, 'user-u2');
      expect(find.text('重置密码'), findsWidgets);
      for (final tab in ['site', 'mail', 'auth', 'prompts', 'audit', 'ai']) {
        await _tap(tester, 'admin-$tab');
      }
      await tester.enterText(_key('admin-field-llm_model'), 'new-model');
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(server.requests.singleWhere((o) => o.method == 'PATCH').data, {
        'llm_model': 'new-model',
      });
      expect(server.requests.any((o) => o.path.contains('/billing/')), isFalse);
      await tester.enterText(_key('admin-field-llm_model'), 'still editing');
      server.expire = true;
      await tester.tap(find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      expect(_key('admin-password'), findsOneWidget);
      expect(server.logouts, 0);
      server.expire = false;
      await _unlock(tester);
      expect(find.text('still editing'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
    variant: desktops,
  );
  testWidgets(
    'commercial admin pages load lazily and use current channel schema',
    (tester) async {
      final server = _Server()..billing = true;
      await _pump(tester, server);
      await _unlock(tester);
      expect(server.requests.any((o) => o.path.contains('/billing/')), isFalse);
      await _tap(tester, 'admin-billing');
      await _tap(tester, 'billing-channels');
      expect(_key('admin-field-secret.key'), findsOneWidget);
      await _tap(tester, 'billing-plans');
      await tester.tap(find.textContaining('团队版').first);
      await tester.pumpAndSettle();
      expect(find.text('12.34'), findsOneWidget);
      final subjectField = tester.widget<DropdownButtonFormField<String>>(
        _key('admin-field-subject_type'),
      );
      expect(subjectField.onChanged, isNull);
      for (final tab in ['currencies', 'orders', 'subscriptions']) {
        await _tap(tester, 'billing-$tab');
      }
      expect(server.requests.last.path, endsWith('/billing/subscriptions'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
    variant: desktops,
  );

  test('ingest preserves personal paths and binds the addressee only for a sent message', () async {
    final server = _Server();
    final api = OnCueApiClient(server.http);
    await api.startIngest(
      scopeId: 'personal/u1',
      text: 'text',
      mode: 'batch',
      speakerId: 'u1',
      perspective: 'group_chat',
      addresseeId: 'u2',
    );
    expect(server.requests.last.path, '/api/v1/scopes/personal/u1/ingest');
    expect(
      server.requests.last.data['perspective_meta']['addressee_id'],
      isNull,
    );
    final run = await api.startIngest(
      scopeId: 'team',
      text: 'text',
      mode: 'batch',
      speakerId: 'u1',
      perspective: 'pasted_dm_from_me',
      addresseeId: 'u2',
    );
    expect(server.requests.last.data['perspective_meta']['addressee_id'], 'u2');
    final s = ReviewSelection(run);
    s.tasks.first['title'] = '不符合最大标题长度限制的测试用例，检查错误提示';
    expect(s.valid(const InstanceLimits()), isFalse);
    s.tasksSelected.clear();
    expect(s.valid(const InstanceLimits()), isTrue);
    s.factsSelected.clear();
    expect(s.valid(const InstanceLimits()), isFalse);
  });

  testWidgets(
    'batch review sends only checked, edited drafts and facts with source links',
    (tester) async {
      final server = _Server();
      await _pump(tester, server, ingest: true);
      await _tap(tester, 'ingest-generate');
      expect(server.requests.single.data['mode'], 'batch');
      expect(find.textContaining('批量录入审核'), findsOneWidget);
      await _tap(tester, 'select-b');
      await tester.tap(find.textContaining('交付版本'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('title-a'), '核对设计稿');
      await _tap(tester, 'ingest-commit');
      final payload = server.requests.last.data['resume'] as Map;
      expect(server.requests.last.path, '/api/v1/runs/r1/resume');
      expect(payload['approved_tasks'], hasLength(1));
      expect(payload['approved_tasks'][0]['title'], '核对设计稿');
      expect(payload['approved_tasks'][0]['source_span_id'], 's1');
      expect(payload['approved_tasks'][0]['fact_refs'], ['f1']);
      expect(payload['approved_facts'], hasLength(1));
      expect(find.text('打开'), findsOneWidget);
    },
    variant: desktops,
  );

  testWidgets('verify an uncertain write without repeating the import', (
    tester,
  ) async {
    final server = _Server()
      ..kind = 'review_mode'
      ..uncertain = true;
    await _pump(tester, server, ingest: true);
    await _tap(tester, 'ingest-generate');
    await _tap(tester, 'ingest-commit');
    expect(_key('ingest-commit'), findsNothing);
    await tester.tap(find.text('核对导入状态'));
    await tester.pumpAndSettle();
    expect(
      server.requests.where((o) => o.path.endsWith('/resume')),
      hasLength(1),
    );
    expect(server.requests.last.method, 'GET');
    expect(find.text('打开'), findsOneWidget);
  });

  testWidgets('small screen planner review cancels only after confirmation', (
    tester,
  ) async {
    final server = _Server()..kind = 'planner_dag';
    await _pump(tester, server, ingest: true, width: 390);
    await _tap(tester, 'ingest-generate');
    expect(find.textContaining('审核草稿'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(server.requests, hasLength(1));
    await tester.tap(find.text('确认'));
    await tester.pumpAndSettle();
    expect(server.requests.last.method, 'DELETE');
    expect(server.requests.last.path, '/api/v1/runs/r1');
  });

  testWidgets('IngestDialog parses slash commands typed directly inside dialog', (
    tester,
  ) async {
    final server = _Server()..kind = 'planner_dag';
    await _pump(tester, server, ingest: true);
    await tester.enterText(_key('ingest-input'), '/plan 准备发布会');
    await _tap(tester, 'ingest-generate');
    final ingestReq = server.requests.firstWhere(
      (r) => r.path == '/api/v1/scopes/team/ingest',
    );
    expect(ingestReq.data['mode'], 'plan');
    expect(ingestReq.data['raw_text'], '准备发布会');
  });

  testWidgets('IngestDialog autoStart submits immediately with slash command mode', (
    tester,
  ) async {
    final server = _Server()..kind = 'planner_dag';
    tester.view.physicalSize = const Size(1280, 840);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _Auth(_auth())),
          httpClientProvider.overrideWithValue(server.http),
          sseClientProvider.overrideWithValue(null),
          membersByScopeProvider.overrideWith(
            (_) async => const CachedData(
              data: {
                'team': [_member],
              },
              isFromOfflineCache: false,
            ),
          ),
        ],
        child: buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showIngestDialog(
                  ctx,
                  [_scope],
                  'team',
                  '/notes 周会纪要',
                  autoStart: true,
                ),
                child: const Text('打开自动'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('打开自动'));
    await tester.pumpAndSettle();
    final ingestReq = server.requests.firstWhere(
      (r) => r.path == '/api/v1/scopes/team/ingest',
    );
    expect(ingestReq.data['mode'], 'parse');
    expect(ingestReq.data['raw_text'], '周会纪要');
  });
}

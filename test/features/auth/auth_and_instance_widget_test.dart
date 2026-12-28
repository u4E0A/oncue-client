import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/config/app_build_flags.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/auth/auth_screen.dart';
import 'package:oncue_client/features/instances/instance_setup_screen.dart';
import 'package:oncue_client/features/instances/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemoryTokenStore implements TokenStore {
  final Map<String, String> tokens = <String, String>{};

  @override
  Future<void> deleteToken(String instanceId) async {
    tokens.remove(instanceId);
  }

  @override
  Future<String?> readToken(String instanceId) async => tokens[instanceId];

  @override
  Future<void> writeToken(String instanceId, String token) async {
    tokens[instanceId] = token;
  }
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
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Capabilities _sampleCapabilities({String siteName = 'Test OnCue'}) {
  return Capabilities(
    apiVersion: 'v1',
    serverVersion: '0.9.0',
    initialized: true,
    registrationOpen: true,
    registrationMode: 'open',
    llmConfigured: true,
    site: SiteConfig(
      siteName: siteName,
      siteSubtitle: '团队测试环境',
      defaultTimezone: 'Asia/Shanghai',
    ),
  );
}

void main() {
  testWidgets(
    'InstanceSetupScreen validates URL, displays capabilities card on probe, and surfaces probe errors',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStore = _MemoryTokenStore();

      var shouldFail = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(tokenStore),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            capabilitiesProberProvider.overrideWithValue((url) async {
              if (shouldFail) {
                throw const ApiProblemException(
                  status: 0,
                  code: 'NETWORK_UNREACHABLE',
                  title: 'Connection error',
                  detail: '无法连接到服务器，请确认地址与网络状态',
                  isNetworkError: true,
                );
              }
              return _sampleCapabilities();
            }),
          ],
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            home: const InstanceSetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Invalid URL scheme shows validation error without probing.
      await tester.enterText(
        find.byKey(const ValueKey('server-url-input')),
        'ftp://bad.example.com',
      );
      await tester.tap(find.byKey(const ValueKey('probe-server-btn')));
      await tester.pump();
      expect(
        find.text('服务器地址须以 http:// 或 https:// 开头并包含有效主机名'),
        findsOneWidget,
      );

      // Failed probe renders backend/network detail cleanly.
      shouldFail = true;
      await tester.enterText(
        find.byKey(const ValueKey('server-url-input')),
        'https://oncue.example.com/',
      );
      await tester.tap(find.byKey(const ValueKey('probe-server-btn')));
      await tester.pumpAndSettle();
      expect(find.text('无法连接到 OnCue 服务器，请确认服务是否启动以及地址可访问'), findsOneWidget);

      // Successful probe shows capabilities preview and prefills site name.
      shouldFail = false;
      await tester.tap(find.byKey(const ValueKey('probe-server-btn')));
      await tester.pumpAndSettle();

      expect(find.text('Test OnCue · v0.9.0'), findsOneWidget);
      expect(find.text('已初始化'), findsOneWidget);
      expect(find.text('开放注册'), findsOneWidget);
      expect(find.text('AI 模型已配置'), findsOneWidget);
      final nameField = tester.widget<TextField>(
        find.byKey(const ValueKey('server-name-input')),
      );
      expect(nameField.controller?.text, 'Test OnCue');
    },
  );

  testWidgets(
    'AuthScreen switches login/register modes, previews invite code, and navigates on login',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStore = _MemoryTokenStore();

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/capabilities') {
          return _jsonBody(_sampleCapabilities().toJson());
        }
        if (opts.path == '/api/v1/invites/INV12345') {
          return _jsonBody({
            'scope_id': 'core-dev',
            'scope_name': '核心研发组',
            'inviter_name': 'Alice',
            'shadow_user_id': 'shadow_1',
            'shadow_display_name': 'Bob',
            'shadow_task_count': 2,
            'expires_at': DateTime.utc(2026, 12, 31).toIso8601String(),
          });
        }
        if (opts.path == '/api/v1/auth/login') {
          final body = opts.data as Map<String, dynamic>;
          expect(body['username_or_email'], 'bob');
          expect(body['password'], 'secret123');
          expect(body.containsKey('invite_code'), isFalse);
          return _jsonBody({
            'session_token': 'sess_test_token',
            'user': {
              'user_id': 'u_bob',
              'username': 'bob',
              'display_name': 'Bob',
              'is_instance_admin': false,
              'email_verified': true,
              'personal_scope_id': 'personal/u_bob',
              'preferences': <String, dynamic>{},
            },
          });
        }
        return _jsonBody({
          'detail': 'unexpected route ${opts.path}',
        }, status: 404);
      });

      final httpClient = OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => null,
        dioOverride: dio,
      );
      final apiClient = OnCueApiClient(httpClient);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(tokenStore),
          reminderServiceProvider.overrideWithValue(_NoopReminderService()),
          httpClientProvider.overrideWithValue(httpClient),
          apiClientProvider.overrideWithValue(apiClient),
        ],
      );
      addTearDown(container.dispose);

      final inst = await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(
            baseUrl: 'https://oncue.example.com',
            name: 'Test Server',
          );

      final router = GoRouter(
        initialLocation: '/auth',
        routes: [
          GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
          GoRoute(
            path: '/schedule',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('SCHEDULE_HOME'))),
          ),
          GoRoute(
            path: '/instances',
            builder: (_, _) => const InstanceSetupScreen(),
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

      // Login tab must not expose invite code input.
      expect(find.byKey(const ValueKey('auth-invite-input')), findsNothing);

      // Switch to register mode via SegmentedButton.
      await tester.tap(find.text('注册'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('auth-displayname-input')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('auth-email-input')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-confirm-input')), findsOneWidget);

      // Enter invite code and verify debounce preview & shadow display name fill.
      await tester.enterText(
        find.byKey(const ValueKey('auth-invite-input')),
        'INV12345',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('收到「核心研发组」邀请（由 Alice 发起，含 2 条待认领任务），注册或登录后需明确确认加入'), findsOneWidget);
      final displayField = tester.widget<TextField>(
        find.byKey(const ValueKey('auth-displayname-input')),
      );
      expect(displayField.controller?.text, 'Bob');

      // Switch back to login mode, submit credentials, and verify navigation & token storage.
      await tester.tap(find.text('登录').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('auth-username-input')),
        'bob',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password-input')),
        'secret123',
      );
      await tester.tap(find.byKey(const ValueKey('auth-submit-btn')));
      await tester.pumpAndSettle();

      expect(await tokenStore.readToken(inst.id), 'sess_test_token');
      expect(
        container.read(authControllerProvider).status,
        AuthStatus.authenticated,
      );
      expect(find.text('SCHEDULE_HOME'), findsOneWidget);
    },
  );

  testWidgets(
    'WelcomeScreen handles default server probe failure fallback and successful connection cleanly',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStore = _MemoryTokenStore();
      var shouldFail = true;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(tokenStore),
          reminderServiceProvider.overrideWithValue(_NoopReminderService()),
          defaultServerConfigProvider.overrideWithValue(
            const DefaultServerConfig(
              url: 'https://cloud.oncue.example',
              name: 'OnCue Cloud',
            ),
          ),
          capabilitiesProberProvider.overrideWithValue((url) async {
            expect(url, 'https://cloud.oncue.example');
            if (shouldFail) {
              throw const ApiProblemException(
                status: 0,
                code: 'NETWORK_UNREACHABLE',
                title: 'Connection error',
                detail: '无法连接到示例默认服务器',
                isNetworkError: true,
              );
            }
            return _sampleCapabilities(siteName: 'OnCue Cloud');
          }),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/welcome',
        routes: [
          GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
          GoRoute(
            path: '/instances',
            builder: (_, _) => const InstanceSetupScreen(),
          ),
          GoRoute(
            path: '/auth',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('AUTH_ROUTE'))),
          ),
          GoRoute(
            path: '/schedule',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('SCHEDULE_HOME'))),
          ),
        ],
      );
      addTearDown(router.dispose);

      Future<void> pumpViewport(Size size) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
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
      }

      // Render on mobile viewport (390x844) without overflow.
      await pumpViewport(const Size(390, 844));
      expect(find.text('登录 / 注册 OnCue'), findsOneWidget);
      expect(find.text('连接自部署 / 团队服务器'), findsOneWidget);

      // Failed default probe surfaces error + fallback button without saving broken instance.
      await tester.tap(
        find.byKey(const ValueKey('welcome-connect-default-btn')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('welcome-error-banner')),
        findsOneWidget,
      );
      expect(find.text('暂时无法连接到默认服务（OnCue Cloud）'), findsOneWidget);
      expect(container.read(instanceRegistryProvider).instances, isEmpty);

      // Tapping fallback navigates to self-hosted setup, then returning to /welcome works cleanly.
      await tester.tap(
        find.byKey(const ValueKey('welcome-fallback-self-hosted-btn')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('server-url-input')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('instances-back-welcome-btn')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('instances-back-welcome-btn')),
      );
      await tester.pumpAndSettle();

      // Render on wide desktop viewport (1280x720) and verify successful connection -> /auth.
      await pumpViewport(const Size(1280, 720));
      shouldFail = false;
      await tester.tap(
        find.byKey(const ValueKey('welcome-connect-default-btn')),
      );
      await tester.pumpAndSettle();
      expect(
        container.read(instanceRegistryProvider).activeInstance?.baseUrl,
        'https://cloud.oncue.example',
      );
      expect(find.text('AUTH_ROUTE'), findsOneWidget);
    },
  );

  testWidgets(
    'WelcomeScreen without default server routes directly to self-hosted setup',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final router = GoRouter(
        initialLocation: '/welcome',
        routes: [
          GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
          GoRoute(
            path: '/instances',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('INSTANCES_ROUTE'))),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            defaultServerConfigProvider.overrideWithValue(null),
          ],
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

      expect(find.text('连接 OnCue 服务器'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('welcome-self-hosted-btn')));
      await tester.pumpAndSettle();
      expect(find.text('INSTANCES_ROUTE'), findsOneWidget);
    },
  );

  testWidgets(
    'AuthScreen supports forgot-password and reset-password flows cleanly',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final calls = <({String path, Object? data})>[];
      final dio = Dio();
      dio.httpClientAdapter = _AuthTestHttpAdapter((opts) async {
        calls.add((path: opts.path, data: opts.data));
        if (opts.path == '/api/v1/auth/forgot-password') {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'sent': true,
              'message': '若账号存在，已发送密码重置邮件。',
            }),
            200,
            headers: const <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }
        if (opts.path == '/api/v1/auth/reset-password') {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{'reset': true, 'username': 'alice'}),
            200,
            headers: const <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });
      final httpClient = OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => null,
        dioOverride: dio,
      );
      final api = OnCueApiClient(httpClient);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(_NoopReminderService()),
          httpClientProvider.overrideWithValue(httpClient),
          apiClientProvider.overrideWithValue(api),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(
            baseUrl: 'https://oncue.example.com',
            name: 'OnCue',
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            home: const AuthScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final forgotLink = find.byKey(const ValueKey('auth-forgot-password-btn'));
      await tester.ensureVisible(forgotLink);
      await tester.tap(forgotLink);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('forgot-ident-input')),
        'alice@example.com',
      );
      final forgotBtn = find.byKey(const ValueKey('forgot-submit-btn'));
      await tester.ensureVisible(forgotBtn);
      await tester.tap(forgotBtn);
      await tester.pumpAndSettle();

      expect(
        calls.any((c) => c.path == '/api/v1/auth/forgot-password'),
        isTrue,
      );
      expect(find.textContaining('已发送密码重置邮件'), findsOneWidget);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            home: const AuthScreen(initialResetToken: 'tok_reset_1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tokenField = tester.widget<TextField>(
        find.byKey(const ValueKey('reset-token-input')),
      );
      expect(tokenField.controller?.text, 'tok_reset_1');

      await tester.enterText(
        find.byKey(const ValueKey('reset-password-input')),
        'NewPass#2026',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reset-confirm-input')),
        'NewPass#2026',
      );
      final resetBtn = find.byKey(const ValueKey('reset-submit-btn'));
      await tester.ensureVisible(resetBtn);
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();

      final resetCall = calls.firstWhere(
        (c) => c.path == '/api/v1/auth/reset-password',
      );
      expect((resetCall.data as Map<String, dynamic>)['token'], 'tok_reset_1');
      expect(
        (resetCall.data as Map<String, dynamic>)['new_password'],
        'NewPass#2026',
      );
      expect(find.textContaining('密码已重置'), findsOneWidget);
    },
  );

  testWidgets(
    'InstanceSetupScreen requires confirmation before removing a saved server instance',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(_NoopReminderService()),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(
            baseUrl: 'https://team.oncue.example',
            name: 'Team Server',
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            home: const InstanceSetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final deleteBtn = find.byTooltip('移除服务器');
      await tester.ensureVisible(deleteBtn);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();
      expect(find.text('确认移除服务器？'), findsOneWidget);

      // Cancel preserves the instance.
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(container.read(instanceRegistryProvider).instances.length, 1);

      // Confirm removes it cleanly.
      await tester.ensureVisible(deleteBtn);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认移除'));
      await tester.pumpAndSettle();
      expect(container.read(instanceRegistryProvider).instances, isEmpty);
    },
  );
}

class _AuthTestHttpAdapter implements HttpClientAdapter {
  _AuthTestHttpAdapter(this.handler);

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

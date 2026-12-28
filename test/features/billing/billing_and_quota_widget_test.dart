import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/app/realtime_coordinator.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/api_problem.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/billing/billing_providers.dart';
import 'package:oncue_client/features/billing/billing_screen.dart';
import 'package:oncue_client/features/settings/settings_screen.dart';
import 'package:oncue_client/features/workspace/api_error_feedback.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok_billing_test';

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

class _FakeAndroidKeepAliveService extends AndroidKeepAliveService {
  @override
  bool get isSupported => true;

  @override
  Future<AndroidKeepAliveStatus> loadStatus() async =>
      const AndroidKeepAliveStatus();
}

class _MutableAuthController extends AuthController {
  _MutableAuthController(this._state);

  final AuthState _state;
  int refreshCalls = 0;

  @override
  AuthState build() => _state;

  @override
  Future<void> refresh() async {
    refreshCalls++;
  }
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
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

String _sampleQrSvgUri() {
  const svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 29 29" '
      'width="240" height="240" shape-rendering="crispEdges">'
      '<rect width="29" height="29" fill="#FFFFFF"/>'
      '<path d="M4 4h7v1h-7zM4 5h1v1h-1zM10 5h1v1h-1z" fill="#0F172A"/>'
      '</svg>';
  return 'data:image/svg+xml;base64,${base64Encode(utf8.encode(svg))}';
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

Capabilities _caps({
  required bool billingEnabled,
  bool? subscriptionManagement,
  bool? checkoutEnabled,
  bool? quotaEnforcementEnabled,
}) {
  return Capabilities(
    apiVersion: 'v1',
    serverVersion: '0.4.0',
    initialized: true,
    commercial: CommercialInfo(
      edition: billingEnabled ? 'commercial' : 'community',
      billingEnabled: billingEnabled,
      subscriptionManagement: subscriptionManagement ?? billingEnabled,
      checkoutEnabled: checkoutEnabled ?? billingEnabled,
      quotaEnforcementEnabled: quotaEnforcementEnabled ?? billingEnabled,
    ),
  );
}

void main() {
  testWidgets(
    'Open-source instance completely hides billing UI in Settings and quota dialogs',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      final adapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/auth/sessions') {
          return _jsonBody(<String, dynamic>{'items': <Object>[]});
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://oss.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      late BuildContext capturedCtx;
      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            apiClientProvider.overrideWithValue(api),
            inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
            authControllerProvider.overrideWith(
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(billingEnabled: false),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: Consumer(
                builder: (ctx, ref, _) {
                  capturedCtx = ctx;
                  capturedRef = ref;
                  return const SettingsScreen();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await capturedRef
          .read(activeCheckoutProvider.notifier)
          .checkOrderNow(manual: true, orderIdOverride: 'return-from-checkout');
      expect(
        adapter.requests.where((r) => r.path.contains('/billing/')),
        isEmpty,
      );
      expect(
        find.byKey(const ValueKey('settings-billing-entry')),
        findsNothing,
      );
      expect(find.text('套餐与账单'), findsNothing);
      expect(find.text('升级套餐'), findsNothing);
      expect(
        find.byKey(const ValueKey('settings-push-keepalive-card')),
        findsOneWidget,
      );

      unawaited(
        showApiErrorOrQuotaDialog(
          context: capturedCtx,
          ref: capturedRef,
          error: const ApiProblemException(
            status: 403,
            code: 'PLAN_LIMIT_EXCEEDED',
            title: 'Subscription plan limit exceeded',
            detail: '附件总空间已达上限',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('当前服务器额度已达上限'), findsOneWidget);
      expect(find.text('当前套餐额度已达上限'), findsNothing);
      expect(find.text('附件总空间已达上限'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('quota-open-billing-btn')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Commercial instance supports QR checkout with Idempotency-Key, countdown, 3s polling, SSE billing.updated refresh, and quota redirect',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      var orderStatus = 'pending';
      var meCalls = 0;

      final dio = Dio();
      final adapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/auth/sessions') {
          return _jsonBody(<String, dynamic>{'items': <Object>[]});
        }
        if (opts.path == '/api/v1/billing/me') {
          final orderPaid = orderStatus == 'paid';
          meCalls++;
          return _jsonBody(<String, dynamic>{
            'settings': {
              'default_currency': 'CNY',
              'enabled_currencies': [
                {'code': 'CNY', 'symbol': '¥', 'name': '人民币', 'minor_unit': 2},
                {'code': 'USD', 'symbol': '\$', 'name': '美元', 'minor_unit': 2},
              ],
              'enforcement_enabled': true,
              'grace_period_days': 3,
              'contact_email': 'billing@oncue.dev',
              'invoice_note': '',
            },
            'subscription': {
              'subscription_id': orderPaid ? 'sub_1' : null,
              'plan_id': orderPaid ? 'pro' : 'free',
              'plan_name': orderPaid ? 'Pro 团队版' : '免费版',
              'plan_tier': orderPaid ? 'pro' : 'free',
              'billing_cycle': 'monthly',
              'status': orderPaid ? 'active' : 'free',
              'channel_id': orderPaid ? 'wechat_pay' : '',
              'cancel_at_period_end': false,
            },
            'entitlement': {
              'plan_id': orderPaid ? 'pro' : 'free',
              'plan_name': orderPaid ? 'Pro 团队版' : '免费版',
              'plan_tier': orderPaid ? 'pro' : 'free',
              'subscription_status': orderPaid ? 'active' : 'free',
              'daily_ai_limit': orderPaid ? 200 : 20,
              'used_ai_today': 12,
              'remaining_ai_today': orderPaid ? 188 : 8,
              'max_team_members': orderPaid ? 50 : 5,
              'max_owned_scope_members': 3,
              'max_attachment_bytes': 10485760,
              'max_storage_bytes': 104857600,
              'used_storage_bytes': 1048576,
            },
            'orders': [
              {
                'order_id': 'ord_hist_1',
                'user_id': 'u_1',
                'plan_id': 'pro',
                'plan_name_snapshot': 'Pro 团队版',
                'billing_cycle': 'monthly',
                'channel_id': 'wechat_pay',
                'amount_cents': 4900,
                'currency': 'CNY',
                'status': 'paid',
                'checkout_mode': 'qrcode',
                'checkout_url': '',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/billing/plans') {
          return _jsonBody(<String, dynamic>{
            'default_currency': 'CNY',
            'enabled_currencies': [
              {'code': 'CNY', 'symbol': '¥', 'name': '人民币', 'minor_unit': 2},
              {'code': 'USD', 'symbol': '\$', 'name': '美元', 'minor_unit': 2},
            ],
            'enforcement_enabled': true,
            'plans': [
              {
                'plan_id': 'free',
                'tier': 'free',
                'display_name': '免费基础版',
                'currency': 'CNY',
                'monthly_price_cents': 0,
                'yearly_price_cents': 0,
                'features': ['每日 20 次 AI 编排'],
                'is_default_free': true,
              },
              {
                'plan_id': 'pro',
                'tier': 'pro',
                'display_name': 'Pro 团队版',
                'currency': 'CNY',
                'monthly_price_cents': 4900,
                'yearly_price_cents': 49000,
                'pricing_overrides': {
                  'USD': {
                    'monthly_price_cents': 700,
                    'yearly_price_cents': 7000,
                  },
                },
                'features': ['每日 200 次 AI 编排', '50 人工作区'],
              },
            ],
            'channels': [
              {
                'channel_id': 'wechat_pay',
                'display_name': '微信支付',
                'environment': 'production',
                'supported_currencies': ['CNY'],
                'checkout_mode': 'qrcode',
              },
              {
                'channel_id': 'stripe',
                'display_name': 'Stripe',
                'environment': 'sandbox',
                'supported_currencies': ['CNY', 'USD'],
                'checkout_mode': 'redirect',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/billing/quote') {
          return _jsonBody(<String, dynamic>{
            'quote': {
              'eligible': true,
              'subject_type': 'user',
              'subject_id': 'u_1',
              'plan_id': 'pro',
              'plan_name': 'Pro 团队版',
              'billing_cycle': 'monthly',
              'order_kind': 'new',
              'currency': 'CNY',
              'standard_price_cents': 4900,
              'credit_applied_cents': 0,
              'amount_cents': 4900,
              'quota_decreases': <Object>[],
              'requires_quota_decrease_ack': false,
              'quote_snapshot_hash': 'q_hash_live_1',
            },
          });
        }
        if (opts.path == '/api/v1/billing/checkout') {
          return _jsonBody(<String, dynamic>{
            'order_id': 'ord_live_1',
            'session_id': 'sess_live_1',
            'channel': 'wechat_pay',
            'checkout_mode': 'qrcode',
            'checkout_url': 'weixin://wxpay/bizpayurl?pr=live1',
            'qr_code_url': _sampleQrSvgUri(),
            'expires_at': DateTime.now()
                .toUtc()
                .add(const Duration(minutes: 10))
                .toIso8601String(),
          });
        }
        if (opts.path == '/api/v1/billing/orders/ord_live_1') {
          return _jsonBody(<String, dynamic>{
            'order': {
              'order_id': 'ord_live_1',
              'user_id': 'u_1',
              'plan_id': 'pro',
              'plan_name_snapshot': 'Pro 团队版',
              'billing_cycle': 'monthly',
              'channel_id': 'wechat_pay',
              'amount_cents': 4900,
              'currency': 'CNY',
              'status': orderStatus,
              'checkout_mode': 'qrcode',
              'checkout_url': 'weixin://wxpay/bizpayurl?pr=live1',
            },
          });
        }
        if (opts.path == '/api/v1/billing/orders') {
          return _jsonBody(<String, dynamic>{'items': <Object>[], 'total': 0});
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;

      final authCtrl = _MutableAuthController(
        AuthState(
          status: AuthStatus.authenticated,
          user: _sampleUser(),
          capabilities: _caps(billingEnabled: true),
        ),
      );
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://pro.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      final connectivityCtrl =
          StreamController<List<ConnectivityResult>>.broadcast();
      addTearDown(connectivityCtrl.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(_NoopReminderService()),
          apiClientProvider.overrideWithValue(api),
          inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
          connectivityStreamProvider.overrideWith(
            (ref) => connectivityCtrl.stream,
          ),
          authControllerProvider.overrideWith(() => authCtrl),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/settings',
            builder: (_, _) => const Scaffold(body: SettingsScreen()),
          ),
          GoRoute(path: '/billing', builder: (_, _) => const BillingScreen()),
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

      // Quota dialog offers direct button to /billing when commercial billing is enabled.
      final settingsCtx = tester.element(find.byType(SettingsScreen));
      final settingsRef = tester
          .state<ConsumerState>(find.byType(SettingsScreen))
          .ref;
      unawaited(
        showApiErrorOrQuotaDialog(
          context: settingsCtx,
          ref: settingsRef,
          error: const ApiProblemException(
            status: 429,
            code: 'AI_QUOTA_EXCEEDED',
            title: 'Quota exceeded',
            detail: '今日 AI 额度已达 20 次上限',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('今日 AI 额度已用完'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quota-open-billing-btn')));
      await tester.pumpAndSettle();

      // Now on BillingScreen.
      expect(find.byType(BillingScreen), findsOneWidget);
      expect(find.text('12 / 20'), findsOneWidget);
      expect(find.text('¥49.00 / 月'), findsOneWidget);

      // Initiate QR checkout -> quote dialog -> confirm -> verify Idempotency-Key + QR SVG Canvas + Countdown.
      await tester.ensureVisible(
        find.byKey(const ValueKey('billing-checkout-pro')),
      );
      await tester.tap(find.byKey(const ValueKey('billing-checkout-pro')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('billing-quote-confirm-btn')));
      await tester.pumpAndSettle();

      final checkoutReq = adapter.requests.firstWhere(
        (r) => r.path == '/api/v1/billing/checkout',
      );
      expect(
        (checkoutReq.headers['Idempotency-Key'] as String?)?.isNotEmpty,
        isTrue,
      );
      expect(
        find.byKey(const ValueKey('billing-qr-svg-canvas')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('billing-qr-countdown')),
        findsOneWidget,
      );

      // A subscription notification cannot by itself settle a pending order.
      final checkPending = container
          .read(activeCheckoutProvider.notifier)
          .markUpdatedFromSse(orderId: 'ord_live_1');
      await tester.pumpAndSettle();
      await checkPending;
      expect(
        adapter.requests.where(
          (r) => r.path == '/api/v1/billing/orders/ord_live_1',
        ),
        isNotEmpty,
      );
      expect(container.read(activeCheckoutProvider)?.paid, isFalse);
      expect(find.text('支付成功 · Pro 团队版'), findsNothing);
      expect(
        find.byKey(const ValueKey('billing-qr-svg-canvas')),
        findsOneWidget,
      );

      // Polling transitions order from pending -> paid after 3s.
      orderStatus = 'paid';
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('支付成功 · Pro 团队版'), findsOneWidget);
      expect(authCtrl.refreshCalls, greaterThanOrEqualTo(1));
      expect(meCalls, greaterThanOrEqualTo(2));

      // Incoming SSE billing.updated triggers full billing refresh + banner.
      final meCountBeforeSse = meCalls;
      final refresh = container
          .read(realtimeCoordinatorProvider)
          .handleDomainEvent(
            OnCueDomainEvent(
              eventId: 501,
              eventUid: 'evt_bill_501',
              eventType: 'billing.updated',
              occurredAt: DateTime.now().toUtc(),
              payload: const <String, dynamic>{
                'plan_id': 'pro',
                'plan_tier': 'pro',
                'order_id': 'ord_live_1',
              },
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      await refresh;
      expect(container.read(billingUpdateBannerProvider), isNotNull);
      expect(meCalls, greaterThan(meCountBeforeSse));

      final beforeRefund = meCalls;
      orderStatus = 'refunded';
      final refund = container
          .read(activeCheckoutProvider.notifier)
          .markUpdatedFromSse(orderId: 'ord_live_1');
      await tester.pumpAndSettle();
      await refund;
      // The order lookup invalidates both the account summary and the catalog.
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(meCalls, greaterThan(beforeRefund));
      expect(find.textContaining('已退款 · Pro 团队版'), findsOneWidget);
      expect(find.text('支付成功 · Pro 团队版'), findsNothing);
      expect(find.byKey(const ValueKey('billing-qr-svg-canvas')), findsNothing);
      expect(container.read(activeCheckoutProvider)?.paid, isFalse);

      // Close checkout banner cleanly so no dangling timers remain.
      container.read(activeCheckoutProvider.notifier).clear();
      await tester.pump();
    },
  );

  testWidgets(
    'BillingScreen enters App Store read-only compliance mode when inAppExternalCheckoutEnabled is false',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/billing/me') {
          return _jsonBody(<String, dynamic>{
            'settings': {
              'default_currency': 'CNY',
              'enabled_currencies': [],
              'enforcement_enabled': true,
              'grace_period_days': 3,
              'contact_email': '',
              'invoice_note': '',
            },
            'subscription': {
              'plan_id': 'free',
              'plan_name': '免费版',
              'plan_tier': 'free',
              'billing_cycle': 'manual',
              'status': 'free',
              'channel_id': '',
            },
            'entitlement': {
              'plan_id': 'free',
              'plan_name': '免费版',
              'plan_tier': 'free',
              'subscription_status': 'free',
              'daily_ai_limit': 20,
              'used_ai_today': 2,
              'max_team_members': 5,
            },
            'orders': <Object>[],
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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            apiClientProvider.overrideWithValue(api),
            inAppExternalCheckoutEnabledProvider.overrideWithValue(false),
            authControllerProvider.overrideWith(
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(billingEnabled: true),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const BillingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('billing-ios-readonly-notice')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('billing-cycle-switcher')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('billing-checkout-pro')), findsNothing);
    },
  );

  testWidgets(
    'SettingsScreen lays out Android permission buttons in an aligned 2x2 equal-width grid on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/auth/sessions') {
          return _jsonBody(<String, dynamic>{'items': <Object>[]});
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://oss.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            androidKeepAliveServiceProvider.overrideWithValue(
              _FakeAndroidKeepAliveService(),
            ),
            apiClientProvider.overrideWithValue(api),
            inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
            authControllerProvider.overrideWith(
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(billingEnabled: false),
                ),
              ),
            ),
          ],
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

      final gridFinder = find.byKey(const ValueKey('android-permission-grid'));
      await tester.ensureVisible(gridFinder);
      await tester.pumpAndSettle();
      expect(gridFinder, findsOneWidget);

      final r0 = tester.getRect(
        find.byKey(const ValueKey('android-perm-battery-btn')),
      );
      final r1 = tester.getRect(
        find.byKey(const ValueKey('android-perm-autostart-btn')),
      );
      final r2 = tester.getRect(
        find.byKey(const ValueKey('android-perm-alarm-btn')),
      );
      final r3 = tester.getRect(
        find.byKey(const ValueKey('android-perm-notif-btn')),
      );

      expect((r0.width - r1.width).abs(), lessThan(1.0));
      expect((r0.width - r2.width).abs(), lessThan(1.0));
      expect((r2.width - r3.width).abs(), lessThan(1.0));
      expect((r0.left - r2.left).abs(), lessThan(1.0));
      expect((r1.right - r3.right).abs(), lessThan(1.0));
      expect((r0.top - r1.top).abs(), lessThan(1.0));
      expect(r2.top, greaterThan(r0.bottom));
      expect((r2.top - r3.top).abs(), lessThan(1.0));
    },
  );

  Future<void> pumpQuotaHost(
    WidgetTester tester, {
    required bool billingEnabled,
  }) async {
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
          inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
          authControllerProvider.overrideWith(
            () => _MutableAuthController(
              AuthState(
                status: AuthStatus.authenticated,
                user: _sampleUser(),
                capabilities: _caps(billingEnabled: billingEnabled),
              ),
            ),
          ),
        ],
        child: buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: Consumer(
              builder: (ctx, ref, _) => Center(
                child: Column(
                  children: [
                    TextButton(
                      onPressed: () => showApiErrorOrQuotaDialog(
                        context: ctx,
                        ref: ref,
                        error: const ApiProblemException(
                          status: 413,
                          code: 'PLAN_LIMIT_EXCEEDED',
                          title: 'Subscription plan limit exceeded',
                          detail: '单个附件大小超出当前套餐上限（最大 5 MB）。',
                          meta: {
                            'limit_kind': 'max_attachment_bytes',
                            'limit': 5242880,
                            'actual_bytes': 8388608,
                          },
                        ),
                      ),
                      child: const Text('open-plan-413'),
                    ),
                    TextButton(
                      onPressed: () => showApiErrorOrQuotaDialog(
                        context: ctx,
                        ref: ref,
                        error: const ApiProblemException(
                          status: 429,
                          code: 'RATE_LIMITED',
                          title: 'Rate limit exceeded',
                          detail: '当前待支付订单过多，请完成现有订单或等待超时后再试。',
                          retryAfterSeconds: 60,
                          meta: {
                            'retry_after_seconds': 60,
                            'max_pending_orders': 5,
                          },
                        ),
                      ),
                      child: const Text('open-pending-rate-limit'),
                    ),
                    TextButton(
                      onPressed: () => showApiErrorOrQuotaDialog(
                        context: ctx,
                        ref: ref,
                        error: const ApiProblemException(
                          status: 413,
                          code: 'ATTACHMENT_TOO_LARGE',
                          title: 'Attachment exceeds maximum allowed size',
                          detail: '单个附件大小超出上限（最大 20 MB）。',
                          meta: {
                            'max_file_bytes': 20971520,
                            'actual_bytes': 26214400,
                          },
                        ),
                      ),
                      child: const Text('open-att-413'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'showApiErrorOrQuotaDialog renders 413 PLAN_LIMIT_EXCEEDED, 429 RATE_LIMITED, pending-order cap, and 413 payload limits on commercial instances',
    (tester) async {
      await pumpQuotaHost(tester, billingEnabled: true);

      // Commercial mode shows plan attachment limit dialog with billing CTA.
      await tester.tap(find.text('open-plan-413'));
      await tester.pumpAndSettle();
      expect(find.text('附件超出当前套餐上限'), findsOneWidget);
      expect(find.text('当前文件 8 MB · 上限 5 MB'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('quota-open-billing-btn')),
        findsOneWidget,
      );
      await tester.tap(find.text('知道了'));
      await tester.pumpAndSettle();

      // Pending-order 429 RATE_LIMITED shows rate-limit dialog without billing CTA.
      await tester.tap(find.text('open-pending-rate-limit'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('rate-limit-dialog')), findsOneWidget);
      expect(find.text('待支付订单已达上限'), findsOneWidget);
      expect(find.textContaining('请约 1 分钟后再试'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('quota-open-billing-btn')),
        findsNothing,
      );
      await tester.tap(find.text('知道了'));
      await tester.pumpAndSettle();

      // 413 ATTACHMENT_TOO_LARGE shows payload-limit dialog without billing CTA.
      await tester.tap(find.text('open-att-413'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('payload-limit-dialog')),
        findsOneWidget,
      );
      expect(find.text('附件超出大小上限'), findsOneWidget);
      expect(find.text('当前大小 25 MB · 上限 20 MB'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('quota-open-billing-btn')),
        findsNothing,
      );
      await tester.tap(find.text('知道了'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'showApiErrorOrQuotaDialog hides billing CTA for 413 PLAN_LIMIT_EXCEEDED on OSS instances',
    (tester) async {
      await pumpQuotaHost(tester, billingEnabled: false);
      await tester.tap(find.text('open-plan-413'));
      await tester.pumpAndSettle();
      expect(find.text('附件超出服务器上限'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('quota-open-billing-btn')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'BillingScreen supports free-hosted mode (zero /billing/plans calls) and checkout-paused mode',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final futureEnd = DateTime.now().toUtc().add(const Duration(days: 15));
      final dio = Dio();
      final adapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/billing/me') {
          return _jsonBody(<String, dynamic>{
            'settings': {
              'enforcement_enabled': true,
              'subscription_management_enabled': false,
              'checkout_enabled': false,
              'grace_period_days': 0,
              'contact_email': '',
              'invoice_note': '',
            },
            'subscription': {
              'subscription_id': 'sub_free',
              'plan_id': 'free',
              'plan_name': '免费版',
              'billing_cycle': 'manual',
              'status': 'active',
              'channel_id': '',
              'current_period_end': futureEnd.toIso8601String(),
              'cancel_at_period_end': false,
            },
            'entitlement': {
              'subject_type': 'user',
              'subject_id': 'u_1',
              'plan_id': 'free',
              'plan_name': '免费版',
              'subscription_status': 'active',
              'daily_ai_limit': 100,
              'used_ai_today': 10,
            },
          });
        }
        if (opts.path == '/api/v1/billing/plans') {
          return _jsonBody(<String, dynamic>{
            'default_currency': 'CNY',
            'enabled_currencies': [
              {'code': 'CNY', 'symbol': '¥', 'name': '人民币', 'minor_unit': 2},
            ],
            'enforcement_enabled': true,
            'subscription_management_enabled': true,
            'checkout_enabled': false,
            'plans': [
              {
                'plan_id': 'pro',
                'subject_type': 'user',
                'display_name': 'Pro 专业版',
                'currency': 'CNY',
                'monthly_price_cents': 4900,
                'features': ['更多 AI 次数'],
              },
            ],
            'channels': [
              {
                'channel_id': 'wechat_pay',
                'display_name': '微信支付',
                'environment': 'production',
                'supported_currencies': ['CNY'],
                'checkout_mode': 'qrcode',
              },
            ],
          });
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;

      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://pro.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      // 1) Free-hosted mode: billingEnabled=true, subscriptionManagement=false -> zero /billing/plans calls.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            apiClientProvider.overrideWithValue(api),
            inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
            authControllerProvider.overrideWith(
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(
                    billingEnabled: true,
                    subscriptionManagement: false,
                    checkoutEnabled: false,
                  ),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const BillingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('billing-free-hosted-notice')),
        findsOneWidget,
      );
      expect(
        adapter.requests.where((r) => r.path == '/api/v1/billing/plans'),
        isEmpty,
      );

      // 2) Checkout-paused mode: shows plans & paused notice, disables checkout button.
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('checkout-paused-scope'),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            apiClientProvider.overrideWithValue(api),
            inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
            authControllerProvider.overrideWith(
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(
                    billingEnabled: true,
                    subscriptionManagement: true,
                    checkoutEnabled: false,
                  ),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const BillingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('billing-checkout-paused-notice')),
        findsOneWidget,
      );
      final proBtn = tester.widget<FilledButton>(
        find.byKey(const ValueKey('billing-checkout-pro')),
      );
      expect(proBtn.onPressed, isNull);
    },
  );

  testWidgets(
    'SettingsScreen renders SseConnectionState.rateLimited status pill and reconnect banner',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/auth/sessions') {
          return _jsonBody(<String, dynamic>{'items': <Object>[]});
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://oss.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            reminderServiceProvider.overrideWithValue(_NoopReminderService()),
            apiClientProvider.overrideWithValue(api),
            sseConnectionStateProvider.overrideWith(
              (ref) => Stream<SseConnectionState>.value(
                SseConnectionState.rateLimited,
              ),
            ),
            sseStatusNoticeProvider.overrideWith(
              (ref) => Stream<String?>.value('实时同步连接数已达上限，请关闭多余页面后重试。'),
            ),
            authControllerProvider.overrideWith(
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(billingEnabled: false),
                ),
              ),
            ),
          ],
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

      expect(find.text('连接达上限'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('sse-rate-limit-banner')),
        findsOneWidget,
      );
      expect(find.text('立即重连'), findsOneWidget);

      final testNotifBtn = find.byKey(
        const ValueKey('settings-test-notif-btn'),
      );
      expect(testNotifBtn, findsOneWidget);
      await tester.ensureVisible(testNotifBtn);
      await tester.tap(testNotifBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('已发送测试通知'), findsOneWidget);
    },
  );

  testWidgets(
    'BillingScreen order history displays partial refund amount when refundedAmountCents > 0',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpClientAdapter((opts) async {
        if (opts.path == '/api/v1/billing/me') {
          return _jsonBody(<String, dynamic>{
            'settings': {
              'default_currency': 'CNY',
              'enabled_currencies': [
                {'code': 'CNY', 'symbol': '¥', 'name': '人民币', 'minor_unit': 2},
              ],
              'enforcement_enabled': true,
            },
            'subscription': {
              'plan_id': 'pro',
              'plan_name': 'Pro 团队版',
              'plan_tier': 'pro',
              'billing_cycle': 'monthly',
              'status': 'active',
              'channel_id': 'stripe',
              'cancel_at_period_end': false,
            },
            'entitlement': {
              'plan_id': 'pro',
              'plan_name': 'Pro 团队版',
              'plan_tier': 'pro',
              'subscription_status': 'active',
              'daily_ai_limit': 200,
              'used_ai_today': 1,
              'remaining_ai_today': 199,
            },
            'orders': [
              {
                'order_id': 'ord_partial_1',
                'user_id': 'u_1',
                'plan_id': 'pro',
                'plan_name_snapshot': 'Pro 团队版',
                'billing_cycle': 'monthly',
                'channel_id': 'stripe',
                'amount_cents': 4900,
                'refunded_amount_cents': 1500,
                'currency': 'CNY',
                'status': 'paid',
              },
            ],
          });
        }
        if (opts.path == '/api/v1/billing/plans') {
          return _jsonBody(<String, dynamic>{
            'default_currency': 'CNY',
            'enabled_currencies': [
              {'code': 'CNY', 'symbol': '¥', 'name': '人民币', 'minor_unit': 2},
            ],
            'enforcement_enabled': true,
            'plans': <Object>[],
            'channels': <Object>[],
          });
        }
        return _jsonBody(<String, dynamic>{}, status: 404);
      });
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://cloud.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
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
              () => _MutableAuthController(
                AuthState(
                  status: AuthStatus.authenticated,
                  user: _sampleUser(),
                  capabilities: _caps(billingEnabled: true),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            theme: OnCueTheme.light(),
            home: const BillingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('已退 ¥15.00'), findsOneWidget);
    },
  );
}

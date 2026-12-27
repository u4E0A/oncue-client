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
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/billing/billing_plan_picker.dart';
import 'package:oncue_client/features/organizations/organizations_screen.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/localized_test_app.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok_audit_test';

  @override
  Future<void> writeToken(String instanceId, String token) async {}
}

class _FixedAuthController extends AuthController {
  _FixedAuthController(this._state);

  final AuthState _state;

  @override
  AuthState build() => _state;
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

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

ResponseBody _json(Map<String, dynamic> data, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    status,
    headers: const <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  setUpAll(() async {
    await ensureTestDateFormatting();
  });

  testWidgets(
    'Org MEMBER skips admin endpoints, hides Bots/Audit tabs, and adopts only owned independent workspaces (#17, #18)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        final p = opts.path;
        if (p == '/api/v1/organizations') {
          return _json(<String, dynamic>{
            'items': <Map<String, dynamic>>[
              <String, dynamic>{
                'org_id': 'org_1',
                'name': 'Acme',
                'slug': 'acme',
                'status': 'active',
                'created_by': 'u_owner',
                'my_role': 'MEMBER',
                'my_status': 'active',
              },
            ],
          });
        }
        if (p == '/api/v1/organizations/org_1/members') {
          return _json(<String, dynamic>{
            'items': <Map<String, dynamic>>[
              <String, dynamic>{
                'org_id': 'org_1',
                'user_id': 'u_mem',
                'username': 'mem',
                'display_name': 'Member',
                'role': 'MEMBER',
                'status': 'active',
              },
            ],
          });
        }
        if (p == '/api/v1/organizations/org_1/scopes') {
          return _json(<String, dynamic>{'items': <Object>[]});
        }
        if (p == '/api/v1/organizations/org_1/scope-transfers/adopt' &&
            opts.method == 'POST') {
          return _json(<String, dynamic>{
            'transfer': <String, dynamic>{
              'transfer_id': 'tx_1',
              'scope_id': 'sc_owned',
              'org_id': 'org_1',
              'kind': 'adopt',
              'status': 'pending',
              'requested_by': 'u_mem',
            },
          }, status: 201);
        }
        // Admin-only endpoints return 403 if ever hit.
        if (p.endsWith('/usage') ||
            p.endsWith('/invites') ||
            p.endsWith('/scope-transfers') ||
            p.endsWith('/tokens') ||
            p.endsWith('/audit-logs')) {
          return _json(<String, dynamic>{
            'code': 'FORBIDDEN',
            'title': 'Forbidden',
          }, status: 403);
        }
        return _json(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_audit_test',
          dioOverride: dio,
        ),
      );

      const ownedScope = Scope(
        scopeId: 'sc_owned',
        name: 'Owned Team',
        liaisonUserId: 'u_mem',
      );
      const joinedScope = Scope(
        scopeId: 'sc_joined',
        name: 'Joined Team',
        liaisonUserId: 'u_other',
      );
      final membersByScope = <String, List<ScopeMember>>{
        'sc_owned': const <ScopeMember>[
          ScopeMember(
            scopeId: 'sc_owned',
            userId: 'u_mem',
            displayName: 'Member',
            role: ScopeRole.owner,
          ),
        ],
        'sc_joined': const <ScopeMember>[
          ScopeMember(
            scopeId: 'sc_joined',
            userId: 'u_mem',
            displayName: 'Member',
            role: ScopeRole.member,
          ),
        ],
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            apiClientProvider.overrideWithValue(api),
            scopesProvider.overrideWith(
              (ref) async => const CachedData<List<Scope>>(
                data: <Scope>[ownedScope, joinedScope],
                isFromOfflineCache: false,
              ),
            ),
            membersByScopeProvider.overrideWith(
              (ref) async => CachedData<Map<String, List<ScopeMember>>>(
                data: membersByScope,
                isFromOfflineCache: false,
              ),
            ),
            authControllerProvider.overrideWith(
              () => _FixedAuthController(
                const AuthState(
                  status: AuthStatus.authenticated,
                  user: User(
                    userId: 'u_mem',
                    username: 'mem',
                    displayName: 'Member',
                    personalScopeId: 'personal/u_mem',
                    preferences: UserPreferences(dueSoonMinutes: 60),
                  ),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: const OrganizationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Acme'), findsWidgets);
      expect(find.text('Org Bots'), findsNothing);
      expect(find.text('Audit log'), findsNothing);
      expect(find.text('Forbidden'), findsNothing);
      expect(
        adapter.requests.where(
          (r) =>
              r.path.endsWith('/usage') ||
              r.path.endsWith('/invites') ||
              (r.path.endsWith('/scope-transfers') && r.method == 'GET') ||
              r.path.endsWith('/tokens') ||
              r.path.endsWith('/audit-logs'),
        ),
        isEmpty,
      );

      await tester.tap(find.text('Workspaces'));
      await tester.pumpAndSettle();

      expect(find.text('Request adoption'), findsOneWidget);
      expect(find.text('Owned Team'), findsOneWidget);
      expect(find.text('Joined Team'), findsNothing);

      await tester.tap(find.text('Request adoption'));
      await tester.pumpAndSettle();

      final adoptReq = adapter.requests.where(
        (r) =>
            r.method == 'POST' &&
            r.path == '/api/v1/organizations/org_1/scope-transfers/adopt',
      );
      expect(adoptReq, hasLength(1));
      expect(
        (adoptReq.first.data as Map<String, dynamic>)['scope_id'],
        'sc_owned',
      );
    },
  );

  testWidgets(
    'BillingPlanPicker renders renewal label, credit breakdown, dates, next renewal price, and byte limits (#19)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        if (opts.path == '/api/v1/billing/quote' && opts.method == 'POST') {
          return _json(<String, dynamic>{
            'quote': <String, dynamic>{
              'eligible': true,
              'subject_type': 'user',
              'subject_id': 'u_1',
              'plan_id': 'pro',
              'plan_name': 'Pro',
              'billing_cycle': 'monthly',
              'order_kind': 'renewal',
              'currency': 'CNY',
              'standard_price_cents': 3900,
              'credit_applied_cents': 1000,
              'amount_cents': 2900,
              'current_plan_id': 'pro',
              'current_plan_name': 'Pro',
              'current_billing_cycle': 'monthly',
              'current_period_end': '2026-12-31T00:00:00Z',
              'projected_period_start': '2026-12-31T00:00:00Z',
              'projected_period_end': '2027-01-30T00:00:00Z',
              'next_renewal_price_cents': 3900,
              'quota_decreases': <Map<String, dynamic>>[
                <String, dynamic>{
                  'field': 'max_attachment_bytes',
                  'current_limit': 104857600,
                  'new_limit': 52428800,
                },
              ],
              'requires_quota_decrease_ack': true,
              'scheduled_segments_count': 0,
              'quote_snapshot_hash': 'v1.9999999999.abc.def',
              'expires_at': '2026-12-27T12:05:00Z',
              'credit_items': <Map<String, dynamic>>[
                <String, dynamic>{
                  'segment_id': 'seg_1',
                  'kind': 'active_prorated',
                  'credit_cents': 1000,
                },
              ],
            },
          });
        }
        return _json(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_audit_test',
          dioOverride: dio,
        ),
      );

      const cny = BillingCurrency(
        code: 'CNY',
        symbol: '¥',
        name: 'CNY',
        minorUnit: 2,
      );
      const catalog = BillingPlansResponse(
        defaultCurrency: 'CNY',
        enabledCurrencies: <BillingCurrency>[cny],
        enforcementEnabled: true,
        subscriptionManagementEnabled: true,
        checkoutEnabled: true,
        plans: <BillingPlan>[
          BillingPlan(
            planId: 'pro',
            displayName: 'Pro',
            currency: 'CNY',
            monthlyPriceCents: 3900,
            yearlyPriceCents: 39000,
          ),
        ],
        channels: <BillingChannelPublic>[
          BillingChannelPublic(
            channelId: 'stripe',
            displayName: 'Stripe',
            environment: 'sandbox',
            supportedCurrencies: <String>['CNY'],
          ),
        ],
      );
      const sub = BillingSubscriptionSummary(
        subjectType: 'user',
        subjectId: 'u_1',
        planId: 'pro',
        planName: 'Pro',
        billingCycle: 'monthly',
        status: 'active',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            apiClientProvider.overrideWithValue(api),
          ],
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: BillingPlanPicker(
                  catalog: const AsyncValue<BillingPlansResponse?>.data(catalog),
                  subscription: sub,
                  subjectType: 'user',
                  subjectId: null,
                  checkoutEnabled: true,
                  currency: 'CNY',
                  currencies: const <BillingCurrency>[cny],
                  onCurrencyChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('billing-checkout-pro')));
      await tester.pumpAndSettle();

      expect(find.text('Confirm subscription quote'), findsOneWidget);
      expect(find.text('Renewal'), findsOneWidget);
      expect(find.text('Remaining current period credit'), findsOneWidget);
      expect(find.text('Next renewal price'), findsOneWidget);
      expect(find.text('Current period end'), findsOneWidget);
      expect(find.text('Projected period end'), findsOneWidget);
      expect(find.textContaining('100.0 MB'), findsOneWidget);
      expect(find.textContaining('50.0 MB'), findsOneWidget);

      final confirmBtn = tester.widget<FilledButton>(
        find.byKey(const ValueKey('billing-quote-confirm-btn')),
      );
      expect(confirmBtn.onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('billing-quote-ack-checkbox')));
      await tester.pumpAndSettle();

      final confirmBtnAfter = tester.widget<FilledButton>(
        find.byKey(const ValueKey('billing-quote-confirm-btn')),
      );
      expect(confirmBtnAfter.onPressed, isNotNull);
    },
  );
}

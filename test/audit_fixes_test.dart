import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/app/realtime_coordinator.dart';
import 'package:oncue_client/core/config/server_instance.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/network/sse_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/routing/deep_link_handler.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/instance_registry_store.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/billing/active_checkout_card.dart';
import 'package:oncue_client/features/billing/billing_plan_picker.dart';
import 'package:oncue_client/features/billing/billing_providers.dart';
import 'package:oncue_client/features/billing/billing_screen.dart';
import 'package:oncue_client/features/inbox/inbox_screen.dart';
import 'package:oncue_client/features/organizations/organizations_screen.dart';
import 'package:oncue_client/features/shell/app_shell.dart';
import 'package:oncue_client/features/shell/desktop_sidebar.dart';
import 'package:oncue_client/features/shell/shell_header_bar.dart';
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

class _TestInstanceRegistryNotifier extends InstanceRegistryNotifier {
  _TestInstanceRegistryNotifier(this._initial);

  final InstanceRegistryState _initial;

  @override
  InstanceRegistryState build() => _initial;

  void setActive(String? id) {
    state = state.copyWith(activeInstanceId: id, clearActive: id == null);
  }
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
        if (p == '/api/v1/organizations/org_1/scope-transfers' &&
            opts.method == 'GET') {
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

  test(
    'OnCueSseClient preserves opaque range cursors and RealtimeCoordinator refreshes snapshot on stream.resync_required',
    () async {
      final seenCursors = <String>[];
      final sseDio = Dio();
      final sseAdapter = _RecordingAdapter((opts) async {
        final q = opts.queryParameters['after_event_id']?.toString() ?? '';
        if (q.isNotEmpty) seenCursors.add(q);
        final payload = jsonEncode(<String, dynamic>{
          'event_id': 180,
          'event_uid': 'evt_180',
          'event_type': 'task.updated',
          'schema_version': 1,
          'occurred_at': '2026-12-27T12:00:00Z',
          'scope_id': 'sc_1',
          'payload': <String, dynamic>{},
        });
        return ResponseBody.fromString(
          'id: 100:102-180\nevent: task.updated\ndata: $payload\n\n',
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>['text/event-stream'],
          },
        );
      });
      sseDio.httpClientAdapter = sseAdapter;
      final sseClient = OnCueSseClient(
        baseUrl: 'https://test.example.com',
        tokenProvider: () async => 'tok_sse',
        dioOverride: sseDio,
        backoffOverride: (_) => const Duration(milliseconds: 5),
      );
      addTearDown(sseClient.dispose);

      sseClient.start();
      await sseClient.events.first;
      expect(sseClient.lastEventId, '100:102-180');
      sseClient.reconnectNow();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(seenCursors, contains('100:102-180'));
      sseClient.stop();

      // Verify RealtimeCoordinator handles stream.resync_required by refreshing providers
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      var scopesBuilds = 0;
      var orgsBuilds = 0;
      var invitesBuilds = 0;
      var scheduleBuilds = 0;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          scopesProvider.overrideWith((ref) async {
            scopesBuilds++;
            return const CachedData<List<Scope>>(
              data: <Scope>[],
              isFromOfflineCache: false,
            );
          }),
          organizationsProvider.overrideWith((ref) async {
            orgsBuilds++;
            return const <Organization>[];
          }),
          myInvitesProvider.overrideWith((ref) async {
            invitesBuilds++;
            return const MyInvitesResponse();
          }),
          myScheduleProvider.overrideWith((ref) async {
            scheduleBuilds++;
            return const CachedData<MyScheduleResponse>(
              data: MyScheduleResponse(),
              isFromOfflineCache: false,
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(scopesProvider.future);
      await container.read(organizationsProvider.future);
      await container.read(myInvitesProvider.future);
      await container.read(myScheduleProvider.future);
      expect(scopesBuilds, 1);
      expect(orgsBuilds, 1);
      expect(invitesBuilds, 1);
      expect(scheduleBuilds, 1);

      await container
          .read(realtimeCoordinatorProvider)
          .handleDomainEvent(
            OnCueDomainEvent(
              eventId: 0,
              eventUid: 'resync:gap_window_exceeded:2200',
              eventType: 'stream.resync_required',
              occurredAt: DateTime.utc(2026, 12, 27, 12),
              payload: const <String, dynamic>{
                'reason': 'gap_window_exceeded',
                'latest_event_id': 2200,
              },
            ),
          );

      await container.read(scopesProvider.future);
      await container.read(organizationsProvider.future);
      await container.read(myInvitesProvider.future);
      await container.read(myScheduleProvider.future);
      expect(scopesBuilds, 2);
      expect(orgsBuilds, 2);
      expect(invitesBuilds, 2);
      expect(scheduleBuilds, 2);
    },
  );

  test(
    'ActiveCheckoutCard and subject switch clear old checkout & display deferred_conflict (#3/#7)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        if (opts.path == '/api/v1/billing/orders/ord_dc_fl') {
          return _json(<String, dynamic>{
            'order': <String, dynamic>{
              'order_id': 'ord_dc_fl',
              'subject_type': 'user',
              'subject_id': 'u_1',
              'buyer_user_id': 'u_1',
              'plan_id': 'pro',
              'plan_name_snapshot': 'Pro',
              'billing_cycle': 'monthly',
              'order_kind': 'renewal',
              'channel_id': 'stripe',
              'amount_cents': 3900,
              'currency': 'CNY',
              'status': 'paid',
              'fulfillment_status': 'deferred_conflict',
              'deferred_conflict': true,
              'conflict_reason': 'renewal_limit_reached',
              'conflict_message': 'Reconciliation required for this order.',
            },
          });
        }
        return _json(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_fl',
          dioOverride: dio,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          isBillingEnabledProvider.overrideWithValue(true),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(activeCheckoutProvider.notifier)
          .startCheckout(
            subjectType: 'user',
            subjectId: null,
            planName: 'Pro',
            amountLabel: '¥39.00',
            response: const BillingCheckoutResponse(
              orderId: 'ord_dc_fl',
              channel: 'stripe',
              checkoutMode: 'qrcode',
              checkoutUrl: 'https://pay.example.com/ord_dc_fl',
            ),
          );
      expect(container.read(activeCheckoutProvider), isNotNull);

      await container
          .read(activeCheckoutProvider.notifier)
          .checkOrderNow(manual: true);
      final dcState = container.read(activeCheckoutProvider);
      expect(dcState?.paid, isFalse);
      expect(dcState?.deferredConflict, isTrue);
      expect(dcState?.isTerminal, isTrue);
      expect(
        dcState?.statusMessage,
        'Reconciliation required for this order.',
      );

      // Switching billing subject clears active checkout state (#7)
      container
          .read(selectedBillingSubjectProvider.notifier)
          .selectOrganization('org_1');
      expect(container.read(activeCheckoutProvider), isNull);

      // Late startCheckout for previous subject is ignored
      container
          .read(activeCheckoutProvider.notifier)
          .startCheckout(
            subjectType: 'user',
            subjectId: null,
            planName: 'Pro',
            amountLabel: '¥39.00',
            response: const BillingCheckoutResponse(
              orderId: 'ord_late',
              channel: 'stripe',
              checkoutMode: 'redirect',
              checkoutUrl: 'https://pay.example.com/ord_late',
            ),
          );
      expect(container.read(activeCheckoutProvider), isNull);
    },
  );

  test(
    'RealtimeCoordinator handles run.*, bot.grant_updated, and invite.updated sync ticks (#12/#13)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      var runsBuilds = 0;
      var tokBuilds = 0;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          pendingRunsProvider.overrideWith((ref) async {
            runsBuilds++;
            return const <IngestRun>[];
          }),
          developerTokensProvider.overrideWith((ref) async {
            tokBuilds++;
            return const <DeveloperToken>[];
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(pendingRunsProvider.future);
      await container.read(developerTokensProvider.future);
      final org0 = container.read(orgSyncTickProvider);
      final inv0 = container.read(scopeInvitesSyncTickProvider);

      final coord = container.read(realtimeCoordinatorProvider);
      await coord.handleDomainEvent(
        OnCueDomainEvent(
          eventId: 1,
          eventUid: 'ev_run',
          eventType: 'run.interrupted',
          occurredAt: DateTime.utc(2026, 12, 27, 12),
          payload: const <String, dynamic>{},
        ),
      );
      await coord.handleDomainEvent(
        OnCueDomainEvent(
          eventId: 2,
          eventUid: 'ev_bot',
          eventType: 'bot.grant_updated',
          occurredAt: DateTime.utc(2026, 12, 27, 12),
          payload: const <String, dynamic>{},
        ),
      );
      await coord.handleDomainEvent(
        OnCueDomainEvent(
          eventId: 3,
          eventUid: 'ev_inv',
          eventType: 'invite.updated',
          occurredAt: DateTime.utc(2026, 12, 27, 12),
          payload: const <String, dynamic>{},
        ),
      );

      await container.read(pendingRunsProvider.future);
      await container.read(developerTokensProvider.future);
      expect(runsBuilds, 2);
      expect(tokBuilds, 2);
      expect(container.read(orgSyncTickProvider), greaterThan(org0));
      expect(container.read(scopeInvitesSyncTickProvider), greaterThan(inv0));
    },
  );

  testWidgets(
    'BillingPlanPicker ignores delayed checkout response after switching billing subject',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final checkoutStarted = Completer<void>();
      final checkoutCompleter = Completer<ResponseBody>();
      final launchedUrls = <Uri>[];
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
              'order_kind': 'new',
              'currency': 'CNY',
              'standard_price_cents': 3900,
              'credit_applied_cents': 0,
              'amount_cents': 3900,
              'requires_quota_decrease_ack': false,
              'quote_snapshot_hash': 'v1.9999999999.abc.def',
            },
          });
        }
        if (opts.path == '/api/v1/billing/checkout' && opts.method == 'POST') {
          if (!checkoutStarted.isCompleted) checkoutStarted.complete();
          return checkoutCompleter.future;
        }
        return _json(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_race',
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
        planId: 'free',
        planName: 'Free',
        billingCycle: 'monthly',
        status: 'active',
      );
      final instA = ServerInstance(
        id: 'inst_a',
        name: 'A',
        baseUrl: 'https://a.example.com',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          isBillingEnabledProvider.overrideWithValue(true),
          inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
          instanceRegistryProvider.overrideWith(
            () => _TestInstanceRegistryNotifier(
              InstanceRegistryState(
                instances: <ServerInstance>[instA],
                activeInstanceId: 'inst_a',
              ),
            ),
          ),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  final subject = ref.watch(selectedBillingSubjectProvider);
                  final active = ref.watch(activeCheckoutProvider);
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        if (active != null)
                          ActiveCheckoutCard(
                            checkout: active,
                            onRefresh: () async {},
                            onClose: () {},
                            onOpenUrl: (_) async {},
                          ),
                        BillingPlanPicker(
                          catalog: const AsyncValue<BillingPlansResponse?>.data(
                            catalog,
                          ),
                          subscription: sub,
                          subjectType: subject.type,
                          subjectId: subject.orgId,
                          checkoutEnabled: true,
                          currency: 'CNY',
                          currencies: const <BillingCurrency>[cny],
                          onCurrencyChanged: (_) {},
                          onLaunchExternalUrl: (uri) async {
                            launchedUrls.add(uri);
                            return true;
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('billing-checkout-pro')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('billing-quote-confirm-btn')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkoutStarted.isCompleted, isTrue);

      final checkoutReqs = adapter.requests
          .where((r) => r.path == '/api/v1/billing/checkout')
          .toList();
      expect(checkoutReqs, hasLength(1));
      expect(
        (checkoutReqs.first.data as Map<String, dynamic>)['subject_type'],
        'user',
      );

      // Switch billing subject while checkout request is in flight.
      container
          .read(selectedBillingSubjectProvider.notifier)
          .selectOrganization('org_1');
      await tester.pump();

      checkoutCompleter.complete(
        _json(<String, dynamic>{
          'order_id': 'ord_stale_subject',
          'channel': 'stripe',
          'checkout_mode': 'redirect',
          'checkout_url': 'https://pay.example.com/stale-redirect',
        }),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(container.read(activeCheckoutProvider), isNull);
      expect(
        find.byKey(const ValueKey('billing-active-checkout-card')),
        findsNothing,
      );
      expect(launchedUrls, isEmpty);
      expect(
        adapter.requests.where(
          (r) => r.path.startsWith('/api/v1/billing/orders/'),
        ),
        isEmpty,
      );
    },
  );

  testWidgets(
    'BillingPlanPicker drops delayed checkout response safely after unmount',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final checkoutStarted = Completer<void>();
      final checkoutCompleter = Completer<ResponseBody>();
      final launchedUrls = <Uri>[];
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
              'order_kind': 'new',
              'currency': 'CNY',
              'standard_price_cents': 3900,
              'credit_applied_cents': 0,
              'amount_cents': 3900,
              'requires_quota_decrease_ack': false,
              'quote_snapshot_hash': 'v1.9999999999.abc.def',
            },
          });
        }
        if (opts.path == '/api/v1/billing/checkout' && opts.method == 'POST') {
          if (!checkoutStarted.isCompleted) checkoutStarted.complete();
          return checkoutCompleter.future;
        }
        return _json(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_race_unmount',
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
        planId: 'free',
        planName: 'Free',
        billingCycle: 'monthly',
        status: 'active',
      );
      final instA = ServerInstance(
        id: 'inst_a',
        name: 'A',
        baseUrl: 'https://a.example.com',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          isBillingEnabledProvider.overrideWithValue(true),
          inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
          instanceRegistryProvider.overrideWith(
            () => _TestInstanceRegistryNotifier(
              InstanceRegistryState(
                instances: <ServerInstance>[instA],
                activeInstanceId: 'inst_a',
              ),
            ),
          ),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: BillingPlanPicker(
                  catalog: const AsyncValue<BillingPlansResponse?>.data(
                    catalog,
                  ),
                  subscription: sub,
                  subjectType: 'user',
                  subjectId: null,
                  checkoutEnabled: true,
                  currency: 'CNY',
                  currencies: const <BillingCurrency>[cny],
                  onCurrencyChanged: (_) {},
                  onLaunchExternalUrl: (uri) async {
                    launchedUrls.add(uri);
                    return true;
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('billing-checkout-pro')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('billing-quote-confirm-btn')));
      await tester.pumpAndSettle();
      expect(checkoutStarted.isCompleted, isTrue);

      // Exit page and unmount BillingPlanPicker before checkout response arrives.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: const Scaffold(body: Text('Exited')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      checkoutCompleter.complete(
        _json(<String, dynamic>{
          'order_id': 'ord_stale_unmount',
          'channel': 'stripe',
          'checkout_mode': 'qrcode',
          'checkout_url': 'https://pay.example.com/qr',
          'qr_code_url': 'https://pay.example.com/qr',
        }),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Exited'), findsOneWidget);
      expect(container.read(activeCheckoutProvider), isNull);
      expect(launchedUrls, isEmpty);
      expect(
        adapter.requests.where(
          (r) => r.path.startsWith('/api/v1/billing/orders/'),
        ),
        isEmpty,
      );
    },
  );

  testWidgets(
    'BillingPlanPicker ignores delayed checkout response after switching server instance',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final checkoutStarted = Completer<void>();
      final checkoutCompleter = Completer<ResponseBody>();
      final launchedUrls = <Uri>[];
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
              'order_kind': 'new',
              'currency': 'CNY',
              'standard_price_cents': 3900,
              'credit_applied_cents': 0,
              'amount_cents': 3900,
              'requires_quota_decrease_ack': false,
              'quote_snapshot_hash': 'v1.9999999999.abc.def',
            },
          });
        }
        if (opts.path == '/api/v1/billing/checkout' && opts.method == 'POST') {
          if (!checkoutStarted.isCompleted) checkoutStarted.complete();
          return checkoutCompleter.future;
        }
        return _json(<String, dynamic>{}, status: 404);
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_race_instance',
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
        planId: 'free',
        planName: 'Free',
        billingCycle: 'monthly',
        status: 'active',
      );
      final instA = ServerInstance(
        id: 'inst_a',
        name: 'A',
        baseUrl: 'https://a.example.com',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final instB = ServerInstance(
        id: 'inst_b',
        name: 'B',
        baseUrl: 'https://b.example.com',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final registryNotifier = _TestInstanceRegistryNotifier(
        InstanceRegistryState(
          instances: <ServerInstance>[instA, instB],
          activeInstanceId: 'inst_a',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          isBillingEnabledProvider.overrideWithValue(true),
          inAppExternalCheckoutEnabledProvider.overrideWithValue(true),
          instanceRegistryProvider.overrideWith(() => registryNotifier),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: BillingPlanPicker(
                  catalog: const AsyncValue<BillingPlansResponse?>.data(
                    catalog,
                  ),
                  subscription: sub,
                  subjectType: 'user',
                  subjectId: null,
                  checkoutEnabled: true,
                  currency: 'CNY',
                  currencies: const <BillingCurrency>[cny],
                  onCurrencyChanged: (_) {},
                  onLaunchExternalUrl: (uri) async {
                    launchedUrls.add(uri);
                    return true;
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('billing-checkout-pro')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('billing-quote-confirm-btn')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(checkoutStarted.isCompleted, isTrue);

      registryNotifier.setActive('inst_b');
      await tester.pump();

      checkoutCompleter.complete(
        _json(<String, dynamic>{
          'order_id': 'ord_stale_instance',
          'channel': 'stripe',
          'checkout_mode': 'redirect',
          'checkout_url': 'https://pay.example.com/stale-instance',
        }),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(container.read(activeCheckoutProvider), isNull);
      expect(launchedUrls, isEmpty);
      expect(
        adapter.requests.where(
          (r) => r.path.startsWith('/api/v1/billing/orders/'),
        ),
        isEmpty,
      );
    },
  );

  test('RegisterResponse parses invite_bound and parseOnCueDeepLink parses invite URLs (#7)', () {
    final reg = RegisterResponse.fromJson(<String, dynamic>{
      'user': <String, dynamic>{
        'user_id': 'u_1',
        'username': 'alice',
        'display_name': 'Alice',
        'personal_scope_id': 'personal/u_1',
        'preferences': <String, dynamic>{},
      },
      'invite_bound': true,
      'verification_required': true,
      'verification_delivery': 'smtp',
    });
    expect(reg.inviteBound, isTrue);

    final qLink = parseOnCueDeepLink(Uri.parse('oncue://invite?code=ABC123'));
    expect(qLink, isA<InviteDeepLink>());
    expect((qLink! as InviteDeepLink).code, 'ABC123');

    final pLink = parseOnCueDeepLink(Uri.parse('oncue://invite/XYZ789'));
    expect(pLink, isA<InviteDeepLink>());
    expect((pLink! as InviteDeepLink).code, 'XYZ789');

    final hLink = parseOnCueDeepLink(Uri.parse('https://oncue.example.com/?invite=WEB456'));
    expect(hLink, isA<InviteDeepLink>());
    expect((hLink! as InviteDeepLink).code, 'WEB456');
  });

  testWidgets(
    'AppShell prompts explicit invite confirmation on pendingInviteCodeProvider and InboxScreen shows shadowTaskCount (#7)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        if (opts.path == '/api/v1/invites/CODE_R7') {
          return _json(<String, dynamic>{
            'scope_id': 'sc_r7',
            'scope_name': 'R7 Team',
            'inviter_name': 'Lead',
            'shadow_user_id': 'sh_1',
            'shadow_display_name': 'Ghost',
            'shadow_task_count': 2,
            'expires_at': '2027-01-01T00:00:00Z',
          });
        }
        if (opts.path == '/api/v1/invites/CODE_R7/accept' && opts.method == 'POST') {
          return _json(<String, dynamic>{'scope_id': 'sc_r7', 'reclaimed_tasks': 2});
        }
        return _json(<String, dynamic>{'items': <Object>[]});
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_audit_test',
          dioOverride: dio,
        ),
      );
      final inst = ServerInstance(
        id: 'inst_r7',
        baseUrl: 'https://test.example.com',
        name: 'Test',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final registryNotifier = _TestInstanceRegistryNotifier(
        InstanceRegistryState(
          instances: <ServerInstance>[inst],
          activeInstanceId: 'inst_r7',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          instanceRegistryProvider.overrideWith(() => registryNotifier),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
          scopesProvider.overrideWith(
            (ref) async => const CachedData<List<Scope>>(
              data: <Scope>[],
              isFromOfflineCache: false,
            ),
          ),
          myInvitesProvider.overrideWith(
            (ref) async => MyInvitesResponse(
              scopeInvites: <ScopeTargetedInvite>[
                ScopeTargetedInvite(
                  inviteId: 'inv_sh',
                  scopeId: 'sc_r7',
                  scopeName: 'R7 Team',
                  inviterName: 'Lead',
                  shadowUserId: 'sh_1',
                  shadowDisplayName: 'Ghost',
                  shadowTaskCount: 3,
                  status: 'pending',
                  expiresAt: DateTime.utc(2027, 1, 1),
                ),
              ],
            ),
          ),
          myInboxProvider.overrideWith(
            (ref) async => const CachedData<MyInboxResponse>(
              data: MyInboxResponse(),
              isFromOfflineCache: false,
            ),
          ),
          pendingRunsProvider.overrideWith((ref) async => const <IngestRun>[]),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pendingInviteCodeProvider.notifier).setCode('CODE_R7');

      final router = GoRouter(
        routes: <RouteBase>[
          StatefulShellRoute.indexedStack(
            builder: (ctx, state, shell) => AppShell(navigationShell: shell),
            branches: <StatefulShellBranch>[
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(path: '/', builder: (_, _) => const InboxScreen()),
                ],
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('en'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('post-auth-invite-dialog')), findsOneWidget);
      expect(find.textContaining('2'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('post-auth-invite-accept-btn')));
      await tester.pumpAndSettle();
      expect(
        adapter.requests.where(
          (r) => r.method == 'POST' && r.path == '/api/v1/invites/CODE_R7/accept',
        ),
        hasLength(1),
      );
      expect(find.textContaining('Ghost'), findsOneWidget);
      expect(find.textContaining('3'), findsWidgets);
    },
  );

  testWidgets(
    'BillingScreen auto-resets ineligible org subject and keeps switcher + personal fallback on error (#11)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final orgsCtrl = StreamController<List<Organization>>.broadcast();
      addTearDown(orgsCtrl.close);
      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        if (opts.path == '/api/v1/billing/organizations/org_gone') {
          return _json(<String, dynamic>{'code': 'FORBIDDEN', 'title': 'Forbidden'}, status: 403);
        }
        return _json(<String, dynamic>{
          'settings': <String, dynamic>{
            'default_currency': 'CNY',
            'enabled_currencies': <Map<String, dynamic>>[
              <String, dynamic>{'code': 'CNY', 'symbol': '¥', 'name': 'CNY', 'minor_unit': 2, 'enabled': true},
            ],
            'enforcement_enabled': true,
            'subscription_management_enabled': false,
            'checkout_enabled': false,
            'grace_period_days': 3,
          },
          'subscription': <String, dynamic>{
            'subject_type': 'user',
            'subject_id': 'u_1',
            'plan_id': 'free',
            'plan_name': 'Free',
            'status': 'free',
          },
          'entitlement': <String, dynamic>{
            'subject_type': 'user',
            'subject_id': 'u_1',
            'plan_id': 'free',
            'plan_name': 'Free',
            'subscription_status': 'free',
            'used_ai_today': 0,
            'used_storage_bytes': 0,
          },
        });
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_audit_test',
          dioOverride: dio,
        ),
      );
      final orgListProviderState = StateProvider<AsyncValue<List<Organization>>>(
        (_) => const AsyncValue<List<Organization>>.loading(),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          isBillingEnabledProvider.overrideWithValue(true),
          isSubscriptionManagementEnabledProvider.overrideWithValue(false),
          isCheckoutEnabledProvider.overrideWithValue(false),
          organizationsProvider.overrideWith((ref) {
            final v = ref.watch(orgListProviderState);
            return v.when(
              data: (d) => d,
              loading: () => Completer<List<Organization>>().future,
              error: Future<List<Organization>>.error,
            );
          }),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(selectedBillingSubjectProvider.notifier).selectOrganization('org_gone');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: const BillingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('billing-subject-user')), findsOneWidget);
      expect(find.byKey(const ValueKey('billing-fallback-personal-btn')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('billing-fallback-personal-btn')));
      await tester.pumpAndSettle();
      expect(container.read(selectedBillingSubjectProvider).type, 'user');

      // Auto-reset when organizationsProvider data excludes selected org
      container.read(selectedBillingSubjectProvider.notifier).selectOrganization('org_gone');
      container.read(orgListProviderState.notifier).state = const AsyncValue<List<Organization>>.data(
        <Organization>[],
      );
      await tester.pumpAndSettle();
      expect(container.read(selectedBillingSubjectProvider).type, 'user');
    },
  );

  test(
    'RealtimeCoordinator stream.resync_required refreshes capabilities + billing when enabled and skips billing in community mode (#12)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      for (final billingEnabled in <bool>[false, true]) {
        int capCalls = 0;
        final dio = Dio();
        final adapter = _RecordingAdapter((opts) async {
          if (opts.path == '/api/v1/capabilities') {
            capCalls++;
            return _json(<String, dynamic>{
              'api_version': 'v1',
              'server_version': '0.4.1',
              'initialized': true,
              'commercial': <String, dynamic>{
                'edition': billingEnabled ? 'commercial' : 'community',
                'billing_enabled': billingEnabled,
                'subscription_management': billingEnabled,
                'checkout_enabled': billingEnabled,
                'quota_enforcement_enabled': billingEnabled,
              },
            });
          }
          if (opts.path == '/api/v1/billing/me') {
            return _json(<String, dynamic>{
              'settings': <String, dynamic>{
                'default_currency': 'CNY',
                'enabled_currencies': <Object>[],
                'enforcement_enabled': true,
                'subscription_management_enabled': true,
                'checkout_enabled': true,
                'grace_period_days': 3,
              },
              'subscription': <String, dynamic>{
                'subject_type': 'user',
                'subject_id': 'u_1',
                'plan_id': 'free',
                'plan_name': 'Free',
                'status': 'free',
              },
              'entitlement': <String, dynamic>{
                'subject_type': 'user',
                'subject_id': 'u_1',
                'plan_id': 'free',
                'plan_name': 'Free',
                'subscription_status': 'free',
                'used_ai_today': 0,
                'used_storage_bytes': 0,
              },
            });
          }
          if (opts.path == '/api/v1/billing/plans') {
            return _json(<String, dynamic>{
              'default_currency': 'CNY',
              'enabled_currencies': <Object>[],
              'enforcement_enabled': true,
              'subscription_management_enabled': true,
              'checkout_enabled': true,
              'plans': <Object>[],
              'channels': <Object>[],
            });
          }
          return _json(<String, dynamic>{'items': <Object>[]});
        });
        dio.httpClientAdapter = adapter;
        final api = OnCueApiClient(
          OnCueHttpClient(
            baseUrl: 'https://test.example.com',
            tokenProvider: () async => 'tok_audit_test',
            dioOverride: dio,
          ),
        );
        final inst = ServerInstance(
          id: 'inst_sync_${billingEnabled ? 'c' : 'o'}',
          baseUrl: 'https://test.example.com',
          name: 'Test',
          lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
        );
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
            apiClientProvider.overrideWithValue(api),
            instanceRegistryProvider.overrideWith(
              () => _TestInstanceRegistryNotifier(
                InstanceRegistryState(
                  instances: <ServerInstance>[inst],
                  activeInstanceId: inst.id,
                ),
              ),
            ),
            isBillingEnabledProvider.overrideWithValue(billingEnabled),
            isSubscriptionManagementEnabledProvider.overrideWithValue(billingEnabled),
            authControllerProvider.overrideWith(
              () => _SpyAuthController(
                const AuthState(
                  status: AuthStatus.authenticated,
                  user: User(
                    userId: 'u_1',
                    username: 'alice',
                    displayName: 'Alice',
                    personalScopeId: 'personal/u_1',
                    preferences: UserPreferences(dueSoonMinutes: 60),
                  ),
                ),
                onCapRefresh: () => capCalls++,
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        int summaryBuilds = 0;
        int plansBuilds = 0;
        final subSum = container.listen(billingSummaryProvider, (_, _) => summaryBuilds++);
        final subPlans = container.listen(
          billingPlansProvider((currency: null, subjectType: 'user')),
          (_, _) => plansBuilds++,
        );
        addTearDown(subSum.close);
        addTearDown(subPlans.close);
        await Future<void>.delayed(Duration.zero);
        final summaryBefore = summaryBuilds;
        final plansBefore = plansBuilds;
        final billingReqBefore = adapter.requests.where((r) => r.path.startsWith('/api/v1/billing/')).length;

        final coord = container.read(realtimeCoordinatorProvider);
        final ev = OnCueDomainEvent(
          eventId: 0,
          eventUid: 'evt_resync_${billingEnabled ? 'c' : 'o'}',
          eventType: 'stream.resync_required',
          occurredAt: DateTime.utc(2026, 12, 27, 12),
          payload: const <String, dynamic>{'reason': 'gap_window_exceeded'},
        );
        await coord.handleDomainEvent(ev);
        await Future<void>.delayed(Duration.zero);

        expect(capCalls, 1);
        final billingReqAfter = adapter.requests.where((r) => r.path.startsWith('/api/v1/billing/')).length;
        if (billingEnabled) {
          expect(summaryBuilds, greaterThan(summaryBefore));
          expect(plansBuilds, greaterThan(plansBefore));
          expect(billingReqAfter, greaterThan(billingReqBefore));
        } else {
          expect(billingReqAfter, 0);
        }
      }
    },
  );

  testWidgets(
    'AppShell invite clear avoids disposed ref error after unmount (Scenario A)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'oncue_pending_invite_code_inst_r8_a': 'CODE_UNMOUNT_A',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final clearStarted = Completer<void>();
      final clearRelease = Completer<void>();
      final store = _DelayedSaveInstanceRegistryStore(
        prefs,
        onSave: (instanceId, code) async {
          if (instanceId == 'inst_r8_a' && code == null) {
            if (!clearStarted.isCompleted) clearStarted.complete();
            await clearRelease.future;
          }
        },
      );

      final dio = Dio();
      final adapter = _RecordingAdapter(
        (opts) async => _json(<String, dynamic>{}, status: 404),
      );
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://test.example.com',
          tokenProvider: () async => 'tok_audit_test',
          dioOverride: dio,
        ),
      );
      final inst = ServerInstance(
        id: 'inst_r8_a',
        baseUrl: 'https://test.example.com',
        name: 'R8A',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          instanceRegistryStoreProvider.overrideWithValue(store),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          instanceRegistryProvider.overrideWith(
            () => _TestInstanceRegistryNotifier(
              InstanceRegistryState(
                instances: <ServerInstance>[inst],
                activeInstanceId: 'inst_r8_a',
              ),
            ),
          ),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
          scopesProvider.overrideWith(
            (ref) async => const CachedData<List<Scope>>(
              data: <Scope>[],
              isFromOfflineCache: false,
            ),
          ),
          myInvitesProvider.overrideWith(
            (ref) async => const MyInvitesResponse(),
          ),
          myInboxProvider.overrideWith(
            (ref) async => const CachedData<MyInboxResponse>(
              data: MyInboxResponse(),
              isFromOfflineCache: false,
            ),
          ),
          pendingRunsProvider.overrideWith((ref) async => const <IngestRun>[]),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        routes: <RouteBase>[
          StatefulShellRoute.indexedStack(
            builder: (ctx, state, shell) => AppShell(navigationShell: shell),
            branches: <StatefulShellBranch>[
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(path: '/', builder: (_, _) => const InboxScreen()),
                ],
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('en'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(clearStarted.isCompleted, isTrue);

      // Unmount AppShell before notifier.clear() completes.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      clearRelease.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        adapter.requests.where((r) => r.path.startsWith('/api/v1/invites/')),
        isEmpty,
      );
      expect(prefs.getString('oncue_pending_invite_code_inst_r8_a'), isNull);
    },
  );

  testWidgets(
    'Authenticated deep-link setCode never overwrites synchronous clear and mid-preview instance switch aborts cleanly (Scenario B)',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final savedCalls = <(String, String?)>[];
      final store = _DelayedSaveInstanceRegistryStore(
        prefs,
        onSave: (instanceId, code) async {
          savedCalls.add((instanceId, code));
        },
      );

      final previewStarted = Completer<void>();
      final previewGate = Completer<ResponseBody>();
      bool gateNextPreview = false;

      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        if (opts.path.startsWith('/api/v1/invites/') && opts.method == 'GET') {
          if (gateNextPreview) {
            if (!previewStarted.isCompleted) previewStarted.complete();
            return previewGate.future;
          }
          return _json(<String, dynamic>{
            'scope_id': 'sc_r8',
            'scope_name': 'R8 Team',
            'inviter_name': 'Lead',
            'shadow_task_count': 1,
            'expires_at': '2027-01-01T00:00:00Z',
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
      final instB = ServerInstance(
        id: 'inst_r8_b',
        baseUrl: 'https://test.example.com',
        name: 'R8B',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final instOther = ServerInstance(
        id: 'inst_r8_other',
        baseUrl: 'https://other.example.com',
        name: 'Other',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final registryNotifier = _TestInstanceRegistryNotifier(
        InstanceRegistryState(
          instances: <ServerInstance>[instB, instOther],
          activeInstanceId: 'inst_r8_b',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          instanceRegistryStoreProvider.overrideWithValue(store),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          instanceRegistryProvider.overrideWith(() => registryNotifier),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
          scopesProvider.overrideWith(
            (ref) async => const CachedData<List<Scope>>(
              data: <Scope>[],
              isFromOfflineCache: false,
            ),
          ),
          myInvitesProvider.overrideWith(
            (ref) async => const MyInvitesResponse(),
          ),
          myInboxProvider.overrideWith(
            (ref) async => const CachedData<MyInboxResponse>(
              data: MyInboxResponse(),
              isFromOfflineCache: false,
            ),
          ),
          pendingRunsProvider.overrideWith((ref) async => const <IngestRun>[]),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        routes: <RouteBase>[
          StatefulShellRoute.indexedStack(
            builder: (ctx, state, shell) => AppShell(navigationShell: shell),
            branches: <StatefulShellBranch>[
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(path: '/', builder: (_, _) => const InboxScreen()),
                ],
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('en'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await container
          .read(pendingInviteCodeProvider.notifier)
          .setCode('CODE_DL_RACE');
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('post-auth-invite-dialog')), findsOneWidget);
      expect(container.read(pendingInviteCodeProvider), isNull);
      expect(prefs.getString('oncue_pending_invite_code_inst_r8_b'), isNull);
      expect(
        savedCalls.where((c) => c.$1 == 'inst_r8_b' && c.$2 != null),
        isEmpty,
      );

      // Dismiss dialog and verify switching instance mid-preview aborts cleanly.
      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();

      gateNextPreview = true;
      await container
          .read(pendingInviteCodeProvider.notifier)
          .setCode('CODE_MID_SWITCH');
      for (var i = 0; i < 20 && !previewStarted.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(previewStarted.isCompleted, isTrue);

      registryNotifier.setActive('inst_r8_other');
      await tester.pump();
      previewGate.complete(
        _json(<String, dynamic>{
          'scope_id': 'sc_r8',
          'scope_name': 'Leaked Team',
          'inviter_name': 'Lead',
          'shadow_task_count': 0,
          'expires_at': '2027-01-01T00:00:00Z',
        }),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('post-auth-invite-dialog')), findsNothing);
      expect(find.textContaining('Leaked Team'), findsNothing);
      expect(
        adapter.requests.where((r) => r.path.endsWith('/accept')),
        isEmpty,
      );
      expect(prefs.getString('oncue_pending_invite_code_inst_r8_b'), isNull);
    },
  );

  test(
    'Delayed myScheduleProvider response after switching instance does not sync old reminders (#10)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final reqStarted = Completer<void>();
      final gate = Completer<ResponseBody>();
      final reminders = _SpyReminderService();

      final dio = Dio();
      final adapter = _RecordingAdapter((opts) async {
        if (opts.path == '/api/v1/me/schedule') {
          if (!reqStarted.isCompleted) {
            reqStarted.complete();
            return gate.future;
          }
          return _json(<String, dynamic>{
            'scheduled_tasks': <Object>[],
            'flex_tasks': <Object>[],
          });
        }
        return _json(<String, dynamic>{});
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://srv-a.example.com',
          tokenProvider: () async => 'tok_audit_test',
          dioOverride: dio,
        ),
      );
      final instA = ServerInstance(
        id: 'inst_a_r9',
        baseUrl: 'https://srv-a.example.com',
        name: 'A',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final instB = ServerInstance(
        id: 'inst_b_r9',
        baseUrl: 'https://srv-b.example.com',
        name: 'B',
        lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
      );
      final registryNotifier = _TestInstanceRegistryNotifier(
        InstanceRegistryState(
          instances: <ServerInstance>[instA, instB],
          activeInstanceId: instA.id,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          apiClientProvider.overrideWithValue(api),
          reminderServiceProvider.overrideWithValue(reminders),
          instanceRegistryProvider.overrideWith(() => registryNotifier),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(myScheduleProvider, (_, _) {});
      addTearDown(sub.close);
      await reqStarted.future;

      registryNotifier.setActive(instB.id);
      await Future<void>.delayed(Duration.zero);

      gate.complete(
        _json(<String, dynamic>{
          'scheduled_tasks': <Map<String, dynamic>>[
            <String, dynamic>{
              'task_id': 't_stale_a',
              'scope_id': 'personal/u_1',
              'creator_id': 'u_1',
              'assignee_id': 'u_1',
              'state': 'READY',
              'title': 'Stale Task A',
              'time_mode': 'EXACT',
              'due_at': DateTime.utc(2026, 12, 28, 10).toIso8601String(),
            },
          ],
          'flex_tasks': <Object>[],
        }),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(reminders.syncedTaskIds, isNot(contains('t_stale_a')));
    },
  );

  testWidgets(
    'Narrowed Windows AppShell keeps desktop header with drawer sidebar and restores pinned sidebar on widen',
    (tester) async {
      tester.view.physicalSize = const Size(560, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          tokenStoreProvider.overrideWithValue(_MemoryTokenStore()),
          reminderServiceProvider.overrideWithValue(_SpyReminderService()),
          instanceRegistryProvider.overrideWith(
            () => _TestInstanceRegistryNotifier(
              InstanceRegistryState(
                instances: <ServerInstance>[
                  ServerInstance(
                    id: 'inst_win',
                    baseUrl: 'https://test.example.com',
                    name: 'Test',
                    lastConnectedAt: DateTime.utc(2026, 12, 27, 12),
                  ),
                ],
                activeInstanceId: 'inst_win',
              ),
            ),
          ),
          authControllerProvider.overrideWith(
            () => _FixedAuthController(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice',
                  personalScopeId: 'personal/u_1',
                  preferences: UserPreferences(dueSoonMinutes: 60),
                ),
              ),
            ),
          ),
          scopesProvider.overrideWith(
            (ref) async => const CachedData<List<Scope>>(
              data: <Scope>[],
              isFromOfflineCache: false,
            ),
          ),
          myInvitesProvider.overrideWith(
            (ref) async => const MyInvitesResponse(),
          ),
          myInboxProvider.overrideWith(
            (ref) async => const CachedData<MyInboxResponse>(
              data: MyInboxResponse(),
              isFromOfflineCache: false,
            ),
          ),
          pendingRunsProvider.overrideWith((ref) async => const <IngestRun>[]),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        routes: <RouteBase>[
          StatefulShellRoute.indexedStack(
            builder: (ctx, state, shell) => AppShell(navigationShell: shell),
            branches: <StatefulShellBranch>[
              for (var i = 0; i < 5; i++)
                StatefulShellBranch(
                  routes: <RouteBase>[
                    GoRoute(
                      path: i == 0 ? '/' : '/branch-$i',
                      builder: (_, _) => Center(child: Text('branch-$i')),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('en'),
            supportedLocales: kSupportedAppLocales,
            localizationsDelegates: kTestLocalizationDelegates,
            theme: OnCueTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Narrow Windows keeps DesktopShellHeader and never switches to mobile NavigationBar.
      expect(find.byType(DesktopShellHeader), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(DesktopSidebar), findsNothing);
      expect(find.byKey(const ValueKey('shell-drawer-btn')), findsOneWidget);
      expect(find.text('branch-0'), findsOneWidget);

      // Opening the drawer shows DesktopSidebar; selecting Inbox navigates and closes it.
      await tester.tap(find.byKey(const ValueKey('shell-drawer-btn')));
      await tester.pumpAndSettle();
      expect(find.byType(DesktopSidebar), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(DesktopSidebar),
          matching: find.text('Inbox'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('branch-1'), findsOneWidget);
      expect(find.byType(DesktopSidebar), findsNothing);

      // Opening drawer and widening >= 720px restores pinned sidebar cleanly.
      await tester.tap(find.byKey(const ValueKey('shell-drawer-btn')));
      await tester.pumpAndSettle();
      expect(find.byType(DesktopSidebar), findsOneWidget);

      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();
      expect(find.byType(DesktopSidebar), findsOneWidget);
      expect(find.byKey(const ValueKey('shell-drawer-btn')), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.windows}),
  );
}

class _DelayedSaveInstanceRegistryStore extends InstanceRegistryStore {
  _DelayedSaveInstanceRegistryStore(super.prefs, {this.onSave});

  final Future<void> Function(String instanceId, String? code)? onSave;

  @override
  Future<void> savePendingInviteCode(String instanceId, String? code) async {
    if (onSave != null) {
      await onSave!(instanceId, code);
    }
    await super.savePendingInviteCode(instanceId, code);
  }
}

class _SpyAuthController extends _FixedAuthController {
  _SpyAuthController(super.state, {required this.onCapRefresh});

  final VoidCallback onCapRefresh;

  @override
  Future<void> refreshCapabilitiesOnly() async {
    onCapRefresh();
  }
}

class _SpyReminderService extends Fake implements ReminderService {
  int syncCalls = 0;
  int cancelAllCalls = 0;
  final List<String> syncedTaskIds = <String>[];

  int _epoch = 0;

  @override
  int get sessionEpoch => _epoch;

  @override
  Future<void> cancelAll() async {
    _epoch++;
    cancelAllCalls++;
  }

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
  }) async {
    syncCalls++;
    syncedTaskIds.addAll(tasks.map((t) => t.taskId));
  }
}

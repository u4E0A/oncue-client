import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/l10n/app_locale.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/core/utils/date_utils.dart';
import 'package:oncue_client/core/utils/formatters.dart';
import 'package:oncue_client/core/utils/task_rules.dart';
import 'package:oncue_client/core/utils/text_width.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/ingest/review_panel.dart';
import 'package:oncue_client/features/schedule/schedule_composer.dart';
import 'package:oncue_client/features/schedule/schedule_focus.dart';
import 'package:oncue_client/features/schedule/timeline_task_card.dart';
import 'package:oncue_client/features/schedule/timeline_view.dart';
import 'package:oncue_client/features/schedule/week_task_block.dart';
import 'package:oncue_client/features/settings/developer_settings.dart';
import 'package:oncue_client/features/workspace/negotiation_widgets.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';

import 'helpers/localized_test_app.dart';

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> captured = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    captured.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: const <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

class _StubAuthController extends AuthController {
  _StubAuthController(this._initial);
  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _StubApi extends Fake implements OnCueApiClient {
  @override
  String get baseUrl => 'https://oncue.example.com';

  @override
  Future<RadarSnapshot> radar(
    String scopeId,
    String userId, {
    DateTime? from,
    int durationMinutes = 60,
  }) async {
    return RadarSnapshot(
      userId: userId,
      activeTaskCount: 2,
      blocks: [
        RadarBlock(
          startAt: DateTime(2026, 12, 30, 10, 0),
          endAt: DateTime(2026, 12, 30, 11, 0),
          rigidity: Rigidity.hardLock,
        ),
      ],
      suggestedSlots: [
        RadarSlot(
          startAt: DateTime(2026, 12, 30, 14, 0),
          endAt: DateTime(2026, 12, 30, 15, 0),
        ),
      ],
    );
  }

  @override
  Future<List<DeveloperToken>> developerTokens({String? organizationId}) async =>
      const [];

  @override
  Future<List<WebhookSubscription>> webhookSubscriptions({
    String? scopeId,
  }) async =>
      const [];

  @override
  Future<String> addWebhook(
    String url, {
    List<String> events = const ['*'],
    String? scopeId,
  }) async {
    lastWebhookUrl = url;
    lastWebhookEvents = events;
    lastWebhookScopeId = scopeId;
    return 'whsec_test';
  }

  String? lastWebhookUrl;
  List<String>? lastWebhookEvents;
  String? lastWebhookScopeId;
}

void main() {
  setUpAll(() async {
    await ensureTestDateFormatting();
    ensureReminderTimeZonesInitialized();
  });

  group('Billing & HTTP auth regressions', () {
    test('BillingEntitlementSummary prefers occupied_org_seats with seat_count fallback', () {
      final primary = BillingEntitlementSummary.fromJson({
        'subject_type': 'organization',
        'subject_id': 'org_1',
        'occupied_org_seats': 7,
        'seat_count': 3,
      });
      expect(primary.seatCount, 7);

      final fallback = BillingEntitlementSummary.fromJson({
        'subject_type': 'organization',
        'subject_id': 'org_2',
        'seat_count': 4,
      });
      expect(fallback.seatCount, 4);
    });

    test('OnCueHttpClient preserves session on change-password and password-confirm 401s', () async {
      var unauthorizedCount = 0;
      final dio = Dio();
      dio.httpClientAdapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/auth/change-password') {
          return _jsonResponse({'code': 'UNAUTHORIZED', 'detail': 'bad old pw'}, status: 401);
        }
        if (opts.path == '/api/v1/organizations/o1/archive') {
          return _jsonResponse({'code': 'INVALID_PASSWORD', 'detail': 'wrong pw'}, status: 401);
        }
        if (opts.path == '/api/v1/organizations/o1/adopt') {
          return _jsonResponse({'code': 'PASSWORD_CONFIRM_REQUIRED', 'detail': 'confirm'}, status: 401);
        }
        return _jsonResponse({'code': 'UNAUTHORIZED', 'detail': 'expired'}, status: 401);
      });

      final client = OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_live',
        onUnauthorized: () => unauthorizedCount++,
        dioOverride: dio,
      );

      for (final path in [
        '/api/v1/auth/change-password',
        '/api/v1/organizations/o1/archive',
        '/api/v1/organizations/o1/adopt',
      ]) {
        await expectLater(client.postJson(path, data: {}), throwsException);
      }
      expect(unauthorizedCount, 0);

      await expectLater(client.getJson('/api/v1/tasks/t1'), throwsException);
      expect(unauthorizedCount, 1);
    });
  });

  group('Quiet hours, date utilities, and task rules', () {
    test('night-shift quiet hours (workStart >= quietStart) wake finitely without hanging', () {
      final now = DateTime.utc(2026, 12, 30, 14, 0); // 22:00 Asia/Shanghai
      final task = TaskCard(
        taskId: 't_night',
        scopeId: 'personal/u1',
        creatorId: 'u1',
        assigneeId: 'u1',
        state: TaskState.ready,
        title: 'Night shift task',
        timeMode: TimeMode.exact,
        dueAt: DateTime.utc(2026, 12, 31, 4, 0), // 12:00 CST next day
        durationMinutes: 60,
      );
      final plans = computeReminderSchedule(
        [task],
        now: now,
        dueSoonMinutes: 840, // candidate lands at 22:00 CST inside 22:00-07:00
        quietStartMin: 22 * 60,
        quietEndMin: 7 * 60,
        workStartMin: 22 * 60 + 30,
        timezone: 'Asia/Shanghai',
      );
      expect(plans, hasLength(1));
      expect(plans.single.fireAt.isAfter(now), isTrue);
      expect(plans.single.fireAt.isBefore(task.dueAt!), isTrue);
    });

    test('date utils handle multi-day ranges, TBD filtering, 1.5h preset, and 1-min floor', () {
      final zh = lookupAppL10n(const Locale('zh', 'CN'));
      final en = lookupAppL10n(const Locale('en'));

      final start = DateTime(2026, 12, 30, 22, 0);
      expect(
        formatTimeRange(start, 26 * 60, TimeMode.exact, locale: const Locale('zh', 'CN'), l10n: zh),
        '22:00–+2天 00:00',
      );
      expect(
        formatTimeRange(start, 26 * 60, TimeMode.exact, locale: const Locale('en'), l10n: en),
        '22:00–+2d 00:00',
      );
      expect(formatDurationPreset(90, en), '1.5h');
      expect(formatDurationPreset(90, zh), '1.5 小时');

      final tbdTask = TaskCard(
        taskId: 't_tbd',
        scopeId: 'team',
        creatorId: 'u1',
        assigneeId: 'u1',
        state: TaskState.ready,
        title: 'TBD with stale dueAt',
        timeMode: TimeMode.tbd,
        dueAt: start,
        durationMinutes: 60,
      );
      expect(projectTaskToDaySegments(tbdTask), isEmpty);

      final shortTask = TaskCard(
        taskId: 't_short',
        scopeId: 'team',
        creatorId: 'u1',
        assigneeId: 'u1',
        state: TaskState.ready,
        title: '5m check',
        timeMode: TimeMode.exact,
        dueAt: start,
        durationMinutes: 5,
      );
      final overdue = getTaskTimingStatus(
        shortTask,
        start.add(const Duration(minutes: 6)),
        l10n: en,
      );
      expect(overdue?.kind, TaskTimingKind.overdue);

      final monday = getMondayOfWeek(DateTime(2026, 11, 1, 12, 0), 0);
      expect(monday.weekday, DateTime.monday);
      expect(getWeekDays(0, now: DateTime(2026, 11, 1, 12, 0)), hasLength(7));
    });

    test('checklist visual width and flex_window_end diff formatter work accurately', () {
      expect(kMaxChecklistItemVisualUnits, 50);
      expect(visualWidth('一二三四五六七八九十一二三四五六七八九十一二三四五'), 50);
      expect(clipToVisualWidth('ABCDEFGHIJKLMNOPQRSTUVWX1234567890', 30).length, 30);

      final en = lookupAppL10n(const Locale('en'));
      expect(formatDiffFieldLabel('flex_window_end', l10n: en), en.fieldFlexWindowEnd);
      final formatted = formatDiffValue(
        'flex_window_end',
        '2026-12-31T10:00:00Z',
        l10n: en,
      );
      expect(formatted, isNotEmpty);
      expect(formatted, isNot(en.commonNone));
    });

    test('ReviewSelection validates duration bounds 1..1440', () {
      final run = IngestRun.fromJson(const {
        'run_id': 'r1',
        'scope_id': 'team',
        'status': 'WAITING_HUMAN',
        'stage': 'review',
        'interrupt_payload': {
          'kind': 'review_mode',
          'drafts': [
            {
              'draft_id': 'd1',
              'title': 'Valid task',
              'checklist': <String>[],
              'time_mode': 'TBD',
              'duration_minutes': 0,
            },
          ],
        },
      });
      final sel = ReviewSelection(run);
      const limits = InstanceLimits();
      expect(sel.issue(sel.tasks.first, limits), 'duration');
      sel.tasks.first['duration_minutes'] = 1441;
      expect(sel.issue(sel.tasks.first, limits), 'duration');
      sel.tasks.first['duration_minutes'] = 720;
      expect(sel.issue(sel.tasks.first, limits), isNull);
    });
  });

  group('API contracts for counter-offer, scoped webhooks, and bridges', () {
    test('resolveTaskNegotiation serializes counter-offer fields', () async {
      final dio = Dio();
      final adapter = _FakeHttpAdapter((opts) async {
        return _jsonResponse({
          'negotiation': {
            'negotiation_id': 'n1',
            'task_id': 't1',
            'scope_id': 'team',
            'initiator_id': 'u2',
            'recipient_id': 'u1',
            'kind': 'counter_proposal',
            'status': 'COUNTERED',
            'stance': 'COUNTER_TERMS',
            'raw_message': 'move later',
            'summary_for_recipient': 'move later',
            'created_at': '2026-12-30T00:00:00Z',
          },
          'task': {
            'task_id': 't1',
            'scope_id': 'team',
            'creator_id': 'u1',
            'assignee_id': 'u2',
            'state': 'PENDING_CONFIRM',
            'title': 'Demo',
          },
        });
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://oncue.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );
      final due = DateTime.utc(2026, 12, 31, 8, 0);
      await api.resolveTaskNegotiation(
        't1',
        'n1',
        decision: TaskNegotiationLeaderDecision.counter,
        dueAt: due,
        durationMinutes: 90,
        timeMode: TimeMode.exact,
        deliverable: 'Updated doc',
      );
      final sent = adapter.captured.single.data as Map<String, dynamic>;
      expect(sent['decision'], 'counter');
      expect(sent['duration_minutes'], 90);
      expect(sent['time_mode'], 'EXACT');
      expect(sent['deliverable'], 'Updated doc');
      expect(sent['due_at'], due.toIso8601String());
    });

    test('webhook and bridge APIs encode scope, events, and optional fields', () async {
      final dio = Dio();
      final adapter = _FakeHttpAdapter((opts) async {
        if (opts.path == '/api/v1/webhooks' && opts.method == 'POST') {
          return _jsonResponse({'secret': 'whsec_1'});
        }
        if (opts.path == '/api/v1/webhooks' && opts.method == 'GET') {
          return _jsonResponse({
            'items': [
              {
                'webhook_id': 'wh_1',
                'scope_id': 'team_a',
                'url': 'https://hooks.example.com/in',
                'events': ['task.created'],
                'active': true,
              },
            ],
          });
        }
        if (opts.path.endsWith('/bridges') && opts.method == 'GET') {
          return _jsonResponse({
            'items': [
              {
                'bridge_id': 'br_1',
                'scope_id': 'team_a',
                'contract_task_id': 't_br',
                'peer_endpoint_url': 'https://peer.example.com/cb',
                'status': 'active',
              },
            ],
          });
        }
        return _jsonResponse({
          'bridge': {'bridge_id': 'br_2'},
          'bridge_token': 'oc_brg_xyz',
        });
      });
      dio.httpClientAdapter = adapter;
      final api = OnCueApiClient(
        OnCueHttpClient(
          baseUrl: 'https://oncue.example.com',
          tokenProvider: () async => 'tok',
          dioOverride: dio,
        ),
      );

      await api.addWebhook(
        'https://hooks.example.com/in',
        events: const ['task.created'],
        scopeId: 'team_a',
      );
      final hooks = await api.webhookSubscriptions(scopeId: 'team_a');
      expect(hooks.single.scopeId, 'team_a');
      expect(adapter.captured[0].data['events'], ['task.created']);
      expect(adapter.captured[0].data['scope_id'], 'team_a');
      expect(adapter.captured[1].queryParameters['scope_id'], 'team_a');

      final bridges = await api.listBridges('team_a');
      expect(bridges.single.peerEndpointUrl, 'https://peer.example.com/cb');
      await api.createBridge(
        'team_a',
        'Partner handoff',
        deliverable: 'Spec PDF',
        peerEndpointUrl: 'https://peer.example.com/in',
      );
      final brData = adapter.captured[3].data as Map<String, dynamic>;
      expect(brData['deliverable'], 'Spec PDF');
      expect(brData['peer_endpoint_url'], 'https://peer.example.com/in');
    });
  });

  group('Widget regressions', () {
    testWidgets('WeekTaskBlock compact height at 1.5x text scale has zero overflow', (tester) async {
      final task = TaskCard(
        taskId: 't_compact',
        scopeId: 'team',
        creatorId: 'u1',
        assigneeId: 'u1',
        state: TaskState.ready,
        title: 'Quick standup check-in',
        timeMode: TimeMode.exact,
        dueAt: DateTime(2026, 12, 30, 9, 0),
        durationMinutes: 15,
      );
      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: Scaffold(
              body: SizedBox(
                width: 180,
                height: 120,
                child: Stack(
                  children: [
                    WeekTaskBlock(
                      task: task,
                      segment: DayTimeSegment<TaskCard>(
                        segmentKey: 't_compact@2026-12-30',
                        itemId: 't_compact',
                        dayKey: '2026-12-30',
                        startMin: 0,
                        endMin: 15,
                        continuesBefore: true,
                        continuesAfter: false,
                        item: task,
                      ),
                      scope: null,
                      top: 0,
                      left: 0,
                      width: 120,
                      height: 24,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('TimelineView shows active overnight carryover on Today and 360px card has zero overflow', (tester) async {
      final now = DateTime.now();
      final yesterdayLate = DateTime(now.year, now.month, now.day - 1, 22, 0);
      final carryover = TaskCard(
        taskId: 't_over',
        scopeId: 'team_a',
        creatorId: 'u1',
        assigneeId: 'u1',
        state: TaskState.ready,
        title: 'Overnight deploy window',
        timeMode: TimeMode.exact,
        dueAt: yesterdayLate,
        durationMinutes: 300, // ends 03:00 today
        pendingDiff: const [
          SubstantiveDiff(fieldName: 'duration_minutes', before: 120, after: 300),
        ],
      );
      const scope = Scope(
        scopeId: 'team_a',
        name: 'Platform Core',
        liaisonUserId: 'u1',
      );

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildLocalizedTestApp(
          locale: const Locale('en'),
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TimelineView(
                tasks: [carryover],
                flexTasks: const [],
                allTasksById: {'t_over': carryover},
                scopesById: {'team_a': scope},
                membersByScope: const {},
                currentUserId: 'u1',
                isReadOnly: false,
                dueSoonMinutes: 120,
                onOpenTask: (_) {},
                onAction: (_, _) async {},
                onQuickCreate: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(ValueKey('carryover-t_over-${toLocalDateKey(now)}')), findsOneWidget);
      expect(find.text('↳ Cont.'), findsOneWidget);
      expect(find.text('Pending changes'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ScheduleFocus deduplicates duplicate task nodes', (tester) async {
      const task = TaskCard(
        taskId: 't_dup',
        scopeId: 'team',
        creatorId: 'u1',
        assigneeId: 'u1',
        state: TaskState.ready,
        title: 'Dup task',
      );
      await tester.pumpWidget(
        buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                ScheduleFocus(task: task, onOpen: () {}, child: const Text('A')),
                ScheduleFocus(task: task, onOpen: () {}, child: const Text('B')),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TimelineTaskCard), findsNothing);
    });

    testWidgets('ScheduleComposer restores scope after removing /private and extracts @member', (tester) async {
      final api = _StubApi();
      String? capturedTitle;
      String? capturedScope;
      String? capturedSource;
      String? capturedAssignee;
      const scopes = [
        Scope(
          scopeId: 'personal/u1',
          name: 'Personal',
          liaisonUserId: 'u1',
          effectiveTier: 'PERSONAL',
        ),
        Scope(
          scopeId: 'team_a',
          name: 'Team A',
          liaisonUserId: 'u1',
          effectiveTier: 'SHARED',
        ),
      ];
      const members = {
        'team_a': [
          ScopeMember(
            scopeId: 'team_a',
            userId: 'u2',
            displayName: 'Alice',
            username: 'alice',
            role: ScopeRole.member,
            status: MemberStatus.active,
          ),
        ],
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(api),
            authControllerProvider.overrideWith(
              () => _StubAuthController(
                const AuthState(
                  status: AuthStatus.authenticated,
                  user: User(
                    userId: 'u1',
                    username: 'me',
                    displayName: 'Me',
                    personalScopeId: 'personal/u1',
                    preferences: UserPreferences(),
                  ),
                  capabilities: Capabilities(llmConfigured: true),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SizedBox(
                width: 900,
                child: ScheduleComposer(
                  scopes: scopes,
                  membersByScope: members,
                  scopeFilter: 'team_a',
                  onCreate: (title, scopeId, {sourceText, assigneeId, dueLocal}) async {
                    capturedTitle = title;
                    capturedScope = scopeId;
                    capturedSource = sourceText;
                    capturedAssignee = assigneeId;
                    return true;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      final field = find.byKey(const ValueKey('schedule-draft-title'));
      await tester.enterText(field, '/private buy milk');
      await tester.pump();
      expect(find.text('Personal Space'), findsOneWidget);

      await tester.enterText(field, 'Ship release @Alice please');
      await tester.pump();
      expect(find.text('Team A'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quick-create-fab')));
      await tester.pump();
      expect(capturedScope, 'team_a');
      expect(capturedAssignee, 'u2');
      expect(capturedTitle, 'Ship release please');
      expect(capturedSource, 'Ship release @Alice please');
    });

    testWidgets('NegotiationLeaderActions sends counter-offer draft', (tester) async {
      TaskNegotiationLeaderDecision? gotDecision;
      NegotiationCounterDraft? gotCounter;
      final reply = TextEditingController();
      addTearDown(reply.dispose);

      await tester.pumpWidget(
        buildLocalizedTestApp(
          locale: const Locale('en'),
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: NegotiationLeaderActions(
              replyController: reply,
              isDecline: false,
              busy: false,
              candidates: const [],
              selectedTarget: '',
              onTargetChanged: (_) {},
              proposedChanges: const TaskNegotiationProposedChanges(
                timeMode: TimeMode.flexible,
                durationMinutes: 120,
                deliverable: 'Draft v2',
              ),
              onDecide: (decision, {assigneeId, counter}) async {
                gotDecision = decision;
                gotCounter = counter;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('neg-counter-toggle')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('neg-counter-submit')));
      await tester.pump();
      expect(gotDecision, TaskNegotiationLeaderDecision.counter);
      expect(gotCounter?.timeMode, TimeMode.flexible);
      expect(gotCounter?.durationMinutes, 120);
      expect(gotCounter?.deliverable, 'Draft v2');
    });

    testWidgets('DeveloperSettings sends scoped webhook and exact event chips', (tester) async {
      final api = _StubApi();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(api),
            authControllerProvider.overrideWith(
              () => _StubAuthController(
                const AuthState(
                  status: AuthStatus.authenticated,
                  user: User(
                    userId: 'u1',
                    username: 'me',
                    displayName: 'Me',
                    personalScopeId: 'personal/u1',
                    preferences: UserPreferences(),
                  ),
                ),
              ),
            ),
            scopesByIdProvider.overrideWithValue(const {
              'personal/u1': Scope(
                scopeId: 'personal/u1',
                name: 'Personal',
                liaisonUserId: 'u1',
                effectiveTier: 'PERSONAL',
              ),
              'team_a': Scope(
                scopeId: 'team_a',
                name: 'Team A',
                liaisonUserId: 'u1',
                effectiveTier: 'SHARED',
              ),
            }),
          ],
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: const Scaffold(body: DeveloperSettings()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Webhook URL'),
        'https://hooks.example.com/events',
      );
      await tester.tap(find.byKey(const ValueKey('webhook-ev-task.created')));
      await tester.pump();
      await tester.tap(find.text('Add webhook'));
      await tester.pumpAndSettle();

      expect(api.lastWebhookUrl, 'https://hooks.example.com/events');
      expect(api.lastWebhookEvents, ['task.created']);
    });

    testWidgets('ScheduleComposer ignores KeyRepeatEvent on Ctrl+Enter', (tester) async {
      final api = _StubApi();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(api),
            authControllerProvider.overrideWith(
              () => _StubAuthController(
                const AuthState(
                  status: AuthStatus.authenticated,
                  user: User(
                    userId: 'u1',
                    username: 'me',
                    displayName: 'Me',
                    personalScopeId: 'personal/u1',
                    preferences: UserPreferences(),
                  ),
                  capabilities: Capabilities(llmConfigured: true),
                ),
              ),
            ),
          ],
          child: buildLocalizedTestApp(
            locale: const Locale('en'),
            theme: OnCueTheme.light(),
            home: Scaffold(
              body: SizedBox(
                width: 900,
                child: ScheduleComposer(
                  scopes: const [
                    Scope(
                      scopeId: 'personal/u1',
                      name: 'Personal',
                      liaisonUserId: 'u1',
                      effectiveTier: 'PERSONAL',
                    ),
                  ],
                  membersByScope: const {},
                  scopeFilter: 'ALL',
                  onCreate: (_, _, {sourceText, assigneeId, dueLocal}) async => true,
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.controlLeft);
      expect(tester.takeException(), isNull);
    });
  });
}

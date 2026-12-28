import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/config/app_build_flags.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/auth/auth_screen.dart';
import 'package:oncue_client/features/facts/facts_screen.dart';
import 'package:oncue_client/features/inbox/inbox_screen.dart';
import 'package:oncue_client/features/instances/instance_setup_screen.dart';
import 'package:oncue_client/features/instances/welcome_screen.dart';
import 'package:oncue_client/features/notifications/notifications_screen.dart';
import 'package:oncue_client/features/schedule/schedule_screen.dart';
import 'package:oncue_client/features/settings/settings_screen.dart';
import 'package:oncue_client/features/workspace/workspace_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemTokenStore implements TokenStore {
  @override
  Future<void> deleteToken(String instanceId) async {}

  @override
  Future<String?> readToken(String instanceId) async => 'tok_en';

  @override
  Future<void> writeToken(String instanceId, String token) async {}
}

class _NoopReminderService extends Fake implements ReminderService {
  @override
  void updateLocale(Locale locale) {}

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> cancelAll() async {}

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

class _FakeAndroidKeepAlive extends AndroidKeepAliveService {
  @override
  bool get isSupported => true;

  @override
  Future<AndroidKeepAliveStatus> loadStatus() async =>
      const AndroidKeepAliveStatus();
}

class _StaticAuth extends AuthController {
  _StaticAuth(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _FakeHttpAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/auth/sessions') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {
              'session_id': 'sess_123456',
              'created_at': DateTime.utc(2026, 12, 1, 9, 0).toIso8601String(),
              'expires_at': DateTime.utc(2027, 1, 1, 9, 0).toIso8601String(),
              'is_current': true,
            },
          ],
        }),
        200,
        headers: const {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == '/api/v1/me/notifications') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {
              'notif_id': 'n_1',
              'category': 'schedule',
              'kind': 'TASK_ASSIGNED',
              'title': 'New assignment',
              'body': 'Alice assigned a task to you',
              'action_type': 'OPEN_TASK',
              'action_target_id': 't_1',
              'read': false,
              'created_at': DateTime.utc(2026, 12, 22, 10, 0).toIso8601String(),
            },
          ],
          'unread_count': 1,
          'total': 1,
        }),
        200,
        headers: const {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({}),
      200,
      headers: const {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(ensureTestDateFormatting);

  const viewports = <Size>[Size(390, 844), Size(720, 800)];

  Future<ProviderContainer> buildContainer() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'oncue_app_locale_v1': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final dio = Dio()..httpClientAdapter = _FakeHttpAdapter();
    final api = OnCueApiClient(
      OnCueHttpClient(
        baseUrl: 'https://oncue.example.com',
        tokenProvider: () async => 'tok_en',
        localeTagProvider: () => 'en',
        dioOverride: dio,
      ),
    );

    final now = DateTime.now();
    const user = User(
      userId: 'u_1',
      username: 'alice',
      displayName: 'Alice Johnson',
      email: 'alice@example.com',
      isInstanceAdmin: true,
      personalScopeId: 'personal/u_1',
      preferences: UserPreferences(dueSoonMinutes: 60),
    );
    const scopes = [
      Scope(
        scopeId: 'team_eng',
        name: 'Product Engineering Team',
        liaisonUserId: 'u_1',
        accentColor: '#0E7490',
      ),
      Scope(
        scopeId: 'personal/u_1',
        name: 'Personal',
        liaisonUserId: 'u_1',
        effectiveTier: 'PERSONAL',
        accentColor: '#7C3AED',
      ),
    ];
    final task = TaskCard(
      taskId: 't_1',
      scopeId: 'team_eng',
      creatorId: 'u_1',
      assigneeId: 'u_1',
      state: TaskState.ready,
      title: 'Quarterly architecture review',
      timeMode: TimeMode.exact,
      dueAt: DateTime(now.year, now.month, now.day, 14, 0),
      durationMinutes: 60,
      deliverable: 'Summary notes and owner assignments',
      linkedFacts: const [
        LinkedFactSnapshot(
          factId: 'f_1',
          label: 'Conference room',
          definition: 'Includes projector',
          value: 'Building B 3F',
          recentlyUpdated: true,
        ),
      ],
    );
    final pendingTask = TaskCard(
      taskId: 't_2',
      scopeId: 'team_eng',
      creatorId: 'u_2',
      assigneeId: 'u_1',
      state: TaskState.pendingConfirm,
      title: 'Confirm API release checklist',
      timeMode: TimeMode.exact,
      dueAt: DateTime(now.year, now.month, now.day, 16, 0),
      durationMinutes: 30,
      missingSlots: const [MissingSlot(slotId: 's_1', label: 'Release owner')],
    );

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(_MemTokenStore()),
        reminderServiceProvider.overrideWithValue(_NoopReminderService()),
        androidKeepAliveServiceProvider.overrideWithValue(
          _FakeAndroidKeepAlive(),
        ),
        apiClientProvider.overrideWithValue(api),
        defaultServerConfigProvider.overrideWithValue(
          const DefaultServerConfig(
            url: 'https://cloud.oncue.example',
            name: 'OnCue Cloud',
          ),
        ),
        authControllerProvider.overrideWith(
          () => _StaticAuth(
            const AuthState(
              status: AuthStatus.authenticated,
              user: user,
              capabilities: Capabilities(
                apiVersion: 'v1',
                serverVersion: '0.9.0',
                initialized: true,
                registrationOpen: true,
                site: SiteConfig(
                  siteName: 'OnCue Studio',
                  siteSubtitle: '团队协作与日程协调系统',
                ),
              ),
            ),
          ),
        ),
        scopesProvider.overrideWith(
          (ref) async =>
              const CachedData(data: scopes, isFromOfflineCache: false),
        ),
        membersByScopeProvider.overrideWith(
          (ref) async => const CachedData(
            data: <String, List<ScopeMember>>{
              'team_eng': [
                ScopeMember(
                  scopeId: 'team_eng',
                  userId: 'u_1',
                  username: 'alice',
                  displayName: 'Alice Johnson',
                  role: ScopeRole.owner,
                ),
                ScopeMember(
                  scopeId: 'team_eng',
                  userId: 'u_2',
                  username: 'bob',
                  displayName: 'Bob Smith',
                  role: ScopeRole.member,
                ),
              ],
            },
            isFromOfflineCache: false,
          ),
        ),
        myScheduleProvider.overrideWith(
          (ref) async => CachedData(
            data: MyScheduleResponse(scheduledTasks: [task]),
            isFromOfflineCache: false,
          ),
        ),
        myInboxProvider.overrideWith(
          (ref) async => CachedData(
            data: MyInboxResponse(
              pendingConfirm: [pendingTask],
              slotRequests: [pendingTask],
            ),
            isFromOfflineCache: false,
          ),
        ),
        myFactsProvider.overrideWith(
          (ref) async => const CachedData(
            data: [
              CanonicalFact(
                factId: 'f_1',
                scopeId: 'team_eng',
                label: 'Conference room',
                definition: 'Includes projector and 60 seats',
                value: 'Building B 3F Auditorium',
                referenceCount: 3,
              ),
            ],
            isFromOfflineCache: false,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(instanceRegistryProvider.notifier)
        .upsertAndActivate(
          baseUrl: 'https://oncue.example.com',
          name: 'OnCue Studio',
        );
    return container;
  }

  for (final size in viewports) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets(
      'English locale renders core screens without overflow at $label',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = await buildContainer();
        final screens = <(String, Widget)>[
          ('WelcomeScreen', const WelcomeScreen()),
          ('InstanceSetupScreen', const InstanceSetupScreen()),
          ('AuthScreen', const AuthScreen()),
          ('ScheduleScreen', const ScheduleScreen()),
          ('InboxScreen', const InboxScreen()),
          ('FactsScreen', const FactsScreen()),
          ('NotificationsScreen', const NotificationsScreen()),
          ('SettingsScreen', const Scaffold(body: SettingsScreen())),
        ];

        for (final (name, widget) in screens) {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: buildLocalizedTestApp(
                locale: const Locale('en'),
                theme: OnCueTheme.light(),
                home: widget,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final ex = tester.takeException();
          expect(ex, isNull, reason: '$name threw at $label: $ex');
        }

        // Confirm default seed subtitle is localized into English on AuthScreen.
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: buildLocalizedTestApp(
              locale: const Locale('en'),
              theme: OnCueTheme.light(),
              home: const AuthScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Team scheduling and coordination'), findsOneWidget);
        expect(find.text('团队协作与日程协调系统'), findsNothing);
      },
    );
  }
}

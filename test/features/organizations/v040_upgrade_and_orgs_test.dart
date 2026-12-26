import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/app/app_router.dart';
import 'package:oncue_client/core/config/version_gate.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/auth/upgrade_required_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_test_app.dart';

class _MemTokenStore implements TokenStore {
  final Map<String, String> _tokens = <String, String>{};
  @override
  Future<void> deleteToken(String instanceId) async =>
      _tokens.remove(instanceId);
  @override
  Future<String?> readToken(String instanceId) async => _tokens[instanceId];
  @override
  Future<void> writeToken(String instanceId, String token) async =>
      _tokens[instanceId] = token;
}

class _StubReminder extends Fake implements ReminderService {
  @override
  Future<void> cancelAll() async {}
}

class _StubAndroidKeepAlive extends Fake implements AndroidKeepAliveService {
  @override
  Future<void> stopForegroundSync() async {}
  @override
  Future<void> cancelPeriodicCatchup() async {}
}

class _StubIosBg extends Fake implements IosBackgroundService {
  @override
  Future<void> cancelRefresh() async {}
}

class _StaticAuth extends AuthController {
  _StaticAuth(this._initial);
  final AuthState _initial;
  @override
  AuthState build() => _initial;
}

void main() {
  test('isServerVersionUnsupported rejects < 0.4.0 and accepts >= 0.4.0', () {
    expect(isServerVersionUnsupported('0.3.2'), isTrue);
    expect(isServerVersionUnsupported('v0.3.9+1'), isTrue);
    expect(isServerVersionUnsupported('0.2.0'), isTrue);
    expect(isServerVersionUnsupported('0.4.0'), isFalse);
    expect(isServerVersionUnsupported('0.4.0+13'), isFalse);
    expect(isServerVersionUnsupported('1.0.0'), isFalse);
    expect(isServerVersionUnsupported(''), isFalse);
    expect(isServerVersionUnsupported(null), isFalse);
  });

  test('Organization, OrganizationUsageSummary, and MyInvitesResponse roundtrip JSON', () {
    final org = Organization.fromJson(<String, dynamic>{
      'org_id': 'org_1',
      'name': 'Acme',
      'slug': 'acme',
      'status': 'active',
      'created_by': 'u_1',
      'my_role': 'OWNER',
      'my_status': 'active',
    });
    expect(org.orgId, 'org_1');
    expect(org.myRole, 'OWNER');

    final usage = OrganizationUsageSummary.fromJson(<String, dynamic>{
      'owner_type': 'organization',
      'owner_id': 'org_1',
      'plan_id': 'org_free',
      'plan_name': 'Org Free',
      'occupied_seats': 4,
      'max_org_seats': 10,
      'workspace_count': 2,
      'max_workspace_members': 3,
      'max_team_members': 10,
      'used_storage_bytes': 2048,
      'max_storage_bytes': 1048576,
      'max_attachment_bytes': 524288,
      'used_ai_today': 5,
      'daily_ai_limit': 50,
      'remaining_ai_today': 45,
    });
    expect(usage.occupiedSeats, 4);
    expect(usage.maxOrgSeats, 10);
    expect(usage.workspaceCount, 2);
    expect(usage.usedStorageBytes, 2048);
    expect(usage.usedAiToday, 5);

    final invites = MyInvitesResponse.fromJson(<String, dynamic>{
      'scope_invites': [
        {
          'invite_id': 'inv_s1',
          'scope_id': 'team_a',
          'scope_name': 'Team A',
          'inviter_name': 'Alice',
          'status': 'pending',
          'expires_at': '2027-01-01T00:00:00Z',
        },
      ],
      'org_invites': [
        {
          'invite_id': 'inv_o1',
          'org_id': 'org_1',
          'org_name': 'Acme',
          'inviter_name': 'Alice',
          'role': 'MEMBER',
          'status': 'pending',
          'expires_at': '2027-01-01T00:00:00Z',
        },
      ],
    });
    expect(invites.scopeInvites.single.inviteId, 'inv_s1');
    expect(invites.orgInvites.single.inviteId, 'inv_o1');
  });

  test('AuthController.handleUnauthorized clears AppDatabase instance cache', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final tokenStore = _MemTokenStore();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(tokenStore),
        reminderServiceProvider.overrideWithValue(_StubReminder()),
        androidKeepAliveServiceProvider.overrideWithValue(
          _StubAndroidKeepAlive(),
        ),
        iosBackgroundServiceProvider.overrideWithValue(_StubIosBg()),
        authControllerProvider.overrideWith(
          () => _StaticAuth(
            const AuthState(
              status: AuthStatus.authenticated,
              user: User(
                userId: 'u_1',
                username: 'alice',
                displayName: 'Alice',
                personalScopeId: 'personal/u_1',
                preferences: UserPreferences(),
              ),
              capabilities: Capabilities(serverVersion: '0.4.0'),
            ),
          ),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final inst = await container
        .read(instanceRegistryProvider.notifier)
        .upsertAndActivate(baseUrl: 'https://oncue.example.com', name: 'Test');
    await tokenStore.writeToken(inst.id, 'tok_1');
    await db.replaceScopes(inst.id, const [
      Scope(scopeId: 'team', name: 'Team', liaisonUserId: 'u_1'),
    ]);
    expect((await db.readScopes(inst.id))?.data, hasLength(1));

    await container.read(authControllerProvider.notifier).handleUnauthorized();
    expect(await tokenStore.readToken(inst.id), isNull);
    expect(await db.readScopes(inst.id), isNull);
  });

  testWidgets('Router redirects 0.3.2 server to ServerUpgradeRequiredScreen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(_MemTokenStore()),
        reminderServiceProvider.overrideWithValue(_StubReminder()),
        authControllerProvider.overrideWith(
          () => _StaticAuth(
            const AuthState(
              status: AuthStatus.authenticated,
              user: User(
                userId: 'u_1',
                username: 'alice',
                displayName: 'Alice',
                personalScopeId: 'personal/u_1',
                preferences: UserPreferences(),
              ),
              capabilities: Capabilities(serverVersion: '0.3.2'),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(instanceRegistryProvider.notifier)
        .upsertAndActivate(baseUrl: 'https://old.example.com', name: 'Old');

    final router = container.read(appRouterProvider);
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

    expect(find.byType(ServerUpgradeRequiredScreen), findsOneWidget);
    expect(find.textContaining('0.3.2'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/notifications/local_reminder_service.dart';
import 'package:oncue_client/core/platform/background_keepalive_service.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/storage/secure_token_store.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemTokenStore implements TokenStore {
  _MemTokenStore([Map<String, String>? initial])
    : _tokens = <String, String>{...?initial};

  final Map<String, String> _tokens;

  @override
  Future<void> deleteToken(String instanceId) async =>
      _tokens.remove(instanceId);

  @override
  Future<String?> readToken(String instanceId) async => _tokens[instanceId];

  @override
  Future<void> writeToken(String instanceId, String token) async =>
      _tokens[instanceId] = token;
}

class _StubReminderService extends Fake implements ReminderService {
  @override
  Future<void> cancelAll() async {}
}

class _StubAndroidKeepAlive extends Fake implements AndroidKeepAliveService {
  @override
  Future<void> stopForegroundSync() async {}

  @override
  Future<void> cancelPeriodicCatchup() async {}
}

class _StubIosBackground extends Fake implements IosBackgroundService {
  @override
  Future<void> cancelRefresh() async {}
}

class _RacingAuthApi extends Fake implements OnCueApiClient {
  Completer<AuthMeResponse> meCompleter = Completer<AuthMeResponse>();
  Completer<void> meStarted = Completer<void>();

  @override
  Future<Capabilities> capabilities() async => const Capabilities();

  @override
  Future<AuthMeResponse> me() {
    if (!meStarted.isCompleted) {
      meStarted.complete();
    }
    return meCompleter.future;
  }

  @override
  Future<LoginResponse> login({
    required String usernameOrEmail,
    required String password,
    String? inviteCode,
  }) async {
    return const LoginResponse(
      sessionToken: 'tok_bob',
      user: User(
        userId: 'u_bob',
        username: 'bob',
        displayName: 'Bob',
        personalScopeId: 'personal/u_bob',
        preferences: UserPreferences(),
      ),
    );
  }

  @override
  Future<void> logout() async {}
}

const _aliceUser = User(
  userId: 'u_alice',
  username: 'alice',
  displayName: 'Alice',
  personalScopeId: 'personal/u_alice',
  preferences: UserPreferences(),
);

Future<({ProviderContainer container, _RacingAuthApi api, AppDatabase db})>
_createHarness() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  final api = _RacingAuthApi();
  final tokenStore = _MemTokenStore();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokenStore),
      reminderServiceProvider.overrideWithValue(_StubReminderService()),
      androidKeepAliveServiceProvider.overrideWithValue(
        _StubAndroidKeepAlive(),
      ),
      iosBackgroundServiceProvider.overrideWithValue(_StubIosBackground()),
      apiClientProvider.overrideWithValue(api),
    ],
  );

  final inst = await container
      .read(instanceRegistryProvider.notifier)
      .upsertAndActivate(baseUrl: 'https://oncue.example.com', name: 'Test');
  await tokenStore.writeToken(inst.id, 'tok_initial');

  return (container: container, api: api, db: db);
}

void main() {
  test(
    'AuthController discards stale refresh() result after logout()',
    () async {
      final harness = await _createHarness();
      addTearDown(() async {
        harness.container.dispose();
        await harness.db.close();
      });

      final refreshFuture = harness.container
          .read(authControllerProvider.notifier)
          .refresh();
      await harness.api.meStarted.future.timeout(const Duration(seconds: 5));

      await harness.container.read(authControllerProvider.notifier).logout();
      expect(
        harness.container.read(authControllerProvider).status,
        AuthStatus.unauthenticated,
      );

      harness.api.meCompleter.complete(
        const AuthMeResponse(principalType: 'user', user: _aliceUser),
      );
      await refreshFuture;
      await Future<void>.delayed(Duration.zero);

      final finalState = harness.container.read(authControllerProvider);
      expect(finalState.status, AuthStatus.unauthenticated);
      expect(finalState.user, isNull);
    },
  );

  test('AuthController discards stale refresh() result superseded by newer login()', () async {
    final harness = await _createHarness();
    addTearDown(() async {
      harness.container.dispose();
      await harness.db.close();
    });

    final refreshFuture = harness.container
        .read(authControllerProvider.notifier)
        .refresh();
    await harness.api.meStarted.future.timeout(const Duration(seconds: 5));

    await harness.container
        .read(authControllerProvider.notifier)
        .login(usernameOrEmail: 'bob', password: 'secret');
    expect(
      harness.container.read(authControllerProvider).user?.username,
      'bob',
    );

    harness.api.meCompleter.complete(
      const AuthMeResponse(principalType: 'user', user: _aliceUser),
    );
    await refreshFuture;
    await Future<void>.delayed(Duration.zero);

    final finalState = harness.container.read(authControllerProvider);
    expect(finalState.status, AuthStatus.authenticated);
    expect(finalState.user?.username, 'bob');
  });
}

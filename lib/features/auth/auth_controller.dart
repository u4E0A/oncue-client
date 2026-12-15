import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../workspace/workspace_providers.dart';

enum AuthStatus { unconfigured, checking, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.capabilities,
    this.errorMessage,
    this.isOfflineSession = false,
  });

  const AuthState.unconfigured() : this(status: AuthStatus.unconfigured);
  const AuthState.checking({Capabilities? capabilities})
    : this(status: AuthStatus.checking, capabilities: capabilities);
  const AuthState.unauthenticated({
    Capabilities? capabilities,
    String? errorMessage,
  }) : this(
         status: AuthStatus.unauthenticated,
         capabilities: capabilities,
         errorMessage: errorMessage,
       );

  final AuthStatus status;
  final User? user;
  final Capabilities? capabilities;
  final String? errorMessage;
  final bool isOfflineSession;

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    Capabilities? capabilities,
    String? errorMessage,
    bool? isOfflineSession,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      capabilities: capabilities ?? this.capabilities,
      errorMessage: errorMessage,
      isOfflineSession: isOfflineSession ?? this.isOfflineSession,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final active = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    if (active == null) {
      return const AuthState.unconfigured();
    }
    Future.microtask(refresh);
    return const AuthState.checking();
  }

  Future<void> refresh() async {
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) {
      state = const AuthState.unconfigured();
      return;
    }

    final db = ref.read(appDatabaseProvider);
    final tokenStore = ref.read(tokenStoreProvider);
    final registryStore = ref.read(instanceRegistryStoreProvider);
    Capabilities? caps;

    try {
      caps = await api.capabilities();
      await db.saveCapabilities(active.id, caps);
      if (caps.site != null) {
        await ref
            .read(instanceRegistryProvider.notifier)
            .updateSiteMetadata(
              active.id,
              siteName: caps.site!.siteName,
              siteSubtitle: caps.site!.siteSubtitle,
            );
      }
    } catch (_) {
      caps = (await db.readCapabilities(active.id))?.data;
    }

    final token = await tokenStore.readToken(active.id);
    if (token == null || token.isEmpty) {
      state = AuthState.unauthenticated(capabilities: caps);
      return;
    }

    try {
      final meResp = await api.me();
      final freshCaps = await api.capabilities().catchError(
        (_) => caps ?? const Capabilities(),
      );
      await db.saveCapabilities(active.id, freshCaps);
      await registryStore.saveCachedUser(active.id, meResp.user);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: meResp.user,
        capabilities: freshCaps,
      );
    } on ApiProblemException catch (e) {
      if (e.isUnauthorized) {
        await tokenStore.deleteToken(active.id);
        await registryStore.clearCachedUser(active.id);
        state = AuthState.unauthenticated(capabilities: caps);
      } else if (e.isNetworkError) {
        final cachedUser = registryStore.loadCachedUser(active.id);
        if (cachedUser != null) {
          state = AuthState(
            status: AuthStatus.authenticated,
            user: cachedUser,
            capabilities: caps,
            isOfflineSession: true,
          );
        } else {
          state = AuthState.unauthenticated(
            capabilities: caps,
            errorMessage: e.userMessage,
          );
        }
      } else {
        state = AuthState.unauthenticated(
          capabilities: caps,
          errorMessage: e.userMessage,
        );
      }
    }
  }

  Future<void> login({
    required String usernameOrEmail,
    required String password,
    String? inviteCode,
  }) async {
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) {
      throw const ApiProblemException(
        status: 0,
        code: 'NO_SERVER',
        title: 'No server configured',
        detail: '请先选择或连接 OnCue 服务器',
      );
    }
    final res = await api.login(
      usernameOrEmail: usernameOrEmail,
      password: password,
      inviteCode: inviteCode,
    );
    await ref.read(tokenStoreProvider).writeToken(active.id, res.sessionToken);
    await ref
        .read(instanceRegistryStoreProvider)
        .saveCachedUser(active.id, res.user);
    final caps = await api.capabilities().catchError(
      (_) => state.capabilities ?? const Capabilities(),
    );
    await ref.read(appDatabaseProvider).saveCapabilities(active.id, caps);
    state = AuthState(
      status: AuthStatus.authenticated,
      user: res.user,
      capabilities: caps,
    );
  }

  Future<RegisterResponse> register({
    String? username,
    required String displayName,
    required String password,
    String? confirmPassword,
    String? email,
    String? inviteCode,
  }) async {
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) {
      throw const ApiProblemException(
        status: 0,
        code: 'NO_SERVER',
        title: 'No server configured',
        detail: '请先选择或连接 OnCue 服务器',
      );
    }
    final res = await api.register(
      username: username,
      displayName: displayName,
      password: password,
      confirmPassword: confirmPassword,
      email: email,
      inviteCode: inviteCode,
    );
    if (!res.verificationRequired &&
        res.sessionToken != null &&
        res.sessionToken!.isNotEmpty) {
      await ref
          .read(tokenStoreProvider)
          .writeToken(active.id, res.sessionToken!);
      await ref
          .read(instanceRegistryStoreProvider)
          .saveCachedUser(active.id, res.user);
      final caps = await api.capabilities().catchError(
        (_) => state.capabilities ?? const Capabilities(),
      );
      await ref.read(appDatabaseProvider).saveCapabilities(active.id, caps);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: res.user,
        capabilities: caps,
      );
    }
    return res;
  }

  void updateUser(User user) {
    final active = ref.read(instanceRegistryProvider).activeInstance;
    if (active != null) {
      ref.read(instanceRegistryStoreProvider).saveCachedUser(active.id, user);
    }
    if (state.isAuthenticated) {
      state = state.copyWith(user: user, isOfflineSession: false);
    }
  }

  Future<void> refreshCapabilitiesOnly() async {
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) return;
    try {
      final caps = await api.capabilities();
      await ref.read(appDatabaseProvider).saveCapabilities(active.id, caps);
      state = state.copyWith(capabilities: caps);
    } catch (_) {}
  }

  Future<void> logout({bool revokeAll = false}) async {
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (api != null) {
      try {
        if (revokeAll) {
          await api.logoutAll(keepCurrent: false);
        } else {
          await api.logout();
        }
      } catch (_) {}
    }
    await ref.read(reminderServiceProvider).cancelAll();
    await ref.read(androidKeepAliveServiceProvider).stopForegroundSync();
    await ref.read(androidKeepAliveServiceProvider).cancelPeriodicCatchup();
    await ref.read(iosBackgroundServiceProvider).cancelRefresh();
    if (active != null) {
      await ref.read(tokenStoreProvider).deleteToken(active.id);
      await ref.read(instanceRegistryStoreProvider).clearCachedUser(active.id);
      await ref.read(instanceRegistryStoreProvider).clearLastEventId(active.id);
      await ref.read(instanceRegistryStoreProvider).clearSeenNotifIds(active.id);
      await ref.read(appDatabaseProvider).clearInstance(active.id);
    }
    ref.read(selectedScopeFilterProvider.notifier).state = 'ALL';
    state = AuthState.unauthenticated(capabilities: state.capabilities);
  }

  Future<void> handleUnauthorized() async {
    if (state.status == AuthStatus.unauthenticated) return;
    final active = ref.read(instanceRegistryProvider).activeInstance;
    if (active != null) {
      await ref.read(tokenStoreProvider).deleteToken(active.id);
      await ref.read(instanceRegistryStoreProvider).clearCachedUser(active.id);
      await ref.read(instanceRegistryStoreProvider).clearLastEventId(active.id);
      await ref.read(instanceRegistryStoreProvider).clearSeenNotifIds(active.id);
    }
    ref.read(selectedScopeFilterProvider.notifier).state = 'ALL';
    await ref.read(reminderServiceProvider).cancelAll();
    await ref.read(androidKeepAliveServiceProvider).stopForegroundSync();
    await ref.read(androidKeepAliveServiceProvider).cancelPeriodicCatchup();
    await ref.read(iosBackgroundServiceProvider).cancelRefresh();
    state = AuthState.unauthenticated(
      capabilities: state.capabilities,
      errorMessage: '登录会话已失效，请重新登录',
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

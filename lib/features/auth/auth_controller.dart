import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/api_problem_localizer.dart';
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

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  bool get canAdminister =>
      isAuthenticated &&
      !isOfflineSession &&
      user!.isInstanceAdmin &&
      capabilities?.adminEnabled == true;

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
  int _refreshGeneration = 0;

  @override
  AuthState build() {
    _refreshGeneration++;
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
    final generation = ++_refreshGeneration;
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
      if (generation != _refreshGeneration) return;
      await db.saveCapabilities(active.id, caps);
      if (generation != _refreshGeneration) return;
      if (caps.site != null) {
        await ref
            .read(instanceRegistryProvider.notifier)
            .updateSiteMetadata(
              active.id,
              siteName: caps.site!.siteName,
              siteSubtitle: caps.site!.siteSubtitle,
            );
        if (generation != _refreshGeneration) return;
      }
    } catch (_) {
      if (generation != _refreshGeneration) return;
      caps = (await db.readCapabilities(active.id))?.data;
      if (generation != _refreshGeneration) return;
    }

    final token = await tokenStore.readToken(active.id);
    if (generation != _refreshGeneration) return;
    if (token == null || token.isEmpty) {
      state = AuthState.unauthenticated(capabilities: caps);
      return;
    }

    try {
      final meResp = await api.me();
      if (generation != _refreshGeneration) return;
      final freshCaps = await api.capabilities().catchError(
        (_) => caps ?? const Capabilities(),
      );
      if (generation != _refreshGeneration) return;
      await db.saveCapabilities(active.id, freshCaps);
      await registryStore.saveCachedUser(active.id, meResp.user);
      if (generation != _refreshGeneration) return;
      registryStore.setInstanceBlocked(active.id, blocked: false);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: meResp.user,
        capabilities: freshCaps,
      );
    } on ApiProblemException catch (e) {
      if (generation != _refreshGeneration) return;
      if (e.isUnauthorized) {
        registryStore.bumpSession(
          clearInstanceId: active.id,
          blockInstanceId: active.id,
        );
        await ref.read(reminderServiceProvider).cancelAll();
        await tokenStore.deleteToken(active.id);
        await registryStore.clearCachedUser(active.id);
        await registryStore.clearLastEventId(active.id);
        await registryStore.clearSeenNotifIds(active.id);
        await db.clearInstance(active.id);
        ref.read(selectedScopeFilterProvider.notifier).reset();
        if (generation != _refreshGeneration) return;
        state = AuthState.unauthenticated(capabilities: caps);
      } else if (e.isNetworkError) {
        final cachedUser = registryStore.loadCachedUser(active.id);
        state = cachedUser != null
            ? AuthState(
                status: AuthStatus.authenticated,
                user: cachedUser,
                capabilities: caps,
                isOfflineSession: true,
              )
            : AuthState.unauthenticated(
                capabilities: caps,
                errorMessage: localizeApiProblem(e, ref.read(appL10nProvider)),
              );
      } else {
        state = AuthState.unauthenticated(
          capabilities: caps,
          errorMessage: localizeApiProblem(e, ref.read(appL10nProvider)),
        );
      }
    }
  }

  Future<void> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    final generation = ++_refreshGeneration;
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) {
      throw const ApiProblemException(
        status: 0,
        code: 'NO_SERVER',
        title: 'No server configured',
        detail: '',
      );
    }
    final res = await api.login(
      usernameOrEmail: usernameOrEmail,
      password: password,
    );
    if (generation != _refreshGeneration) return;
    final registryStore = ref.read(instanceRegistryStoreProvider);
    final db = ref.read(appDatabaseProvider);
    final prevCachedUser = registryStore.loadCachedUser(active.id);
    if (prevCachedUser != null && prevCachedUser.userId != res.user.userId) {
      await db.clearInstance(active.id);
      await registryStore.clearLastEventId(active.id);
      await registryStore.clearSeenNotifIds(active.id);
    }
    await ref.read(tokenStoreProvider).writeToken(active.id, res.sessionToken);
    await registryStore.saveCachedUser(active.id, res.user);
    final caps = await api.capabilities().catchError(
      (_) => state.capabilities ?? const Capabilities(),
    );
    await db.saveCapabilities(active.id, caps);
    if (generation != _refreshGeneration) return;
    ref.read(selectedScopeFilterProvider.notifier).reset();
    registryStore.bumpSession(
      activeInstanceId: active.id,
      updateActiveInstance: true,
      unblockInstanceId: active.id,
    );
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
    final generation = ++_refreshGeneration;
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) {
      throw const ApiProblemException(
        status: 0,
        code: 'NO_SERVER',
        title: 'No server configured',
        detail: '',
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
    if (generation != _refreshGeneration) return res;
    if (!res.verificationRequired &&
        res.sessionToken != null &&
        res.sessionToken!.isNotEmpty) {
      final registryStore = ref.read(instanceRegistryStoreProvider);
      final db = ref.read(appDatabaseProvider);
      final prevCachedUser = registryStore.loadCachedUser(active.id);
      if (prevCachedUser != null && prevCachedUser.userId != res.user.userId) {
        await db.clearInstance(active.id);
        await registryStore.clearLastEventId(active.id);
        await registryStore.clearSeenNotifIds(active.id);
      }
      await ref
          .read(tokenStoreProvider)
          .writeToken(active.id, res.sessionToken!);
      await registryStore.saveCachedUser(active.id, res.user);
      final caps = await api.capabilities().catchError(
        (_) => state.capabilities ?? const Capabilities(),
      );
      await db.saveCapabilities(active.id, caps);
      if (generation != _refreshGeneration) return res;
      ref.read(selectedScopeFilterProvider.notifier).reset();
      registryStore.bumpSession(
        activeInstanceId: active.id,
        updateActiveInstance: true,
        unblockInstanceId: active.id,
      );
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
    final generation = _refreshGeneration;
    final active = ref.read(instanceRegistryProvider).activeInstance;
    final api = ref.read(apiClientProvider);
    if (active == null || api == null) return;
    try {
      final caps = await api.capabilities();
      if (generation != _refreshGeneration) return;
      await ref.read(appDatabaseProvider).saveCapabilities(active.id, caps);
      if (generation != _refreshGeneration) return;
      await ref
          .read(instanceRegistryProvider.notifier)
          .updateSiteMetadata(
            active.id,
            siteName: caps.site?.siteName,
            siteSubtitle: caps.site?.siteSubtitle,
          );
      if (generation != _refreshGeneration) return;
      state = state.copyWith(capabilities: caps);
    } catch (_) {}
  }

  Future<void> logout({bool revokeAll = false}) async {
    _refreshGeneration++;
    final active = ref.read(instanceRegistryProvider).activeInstance;
    ref
        .read(instanceRegistryStoreProvider)
        .bumpSession(
          clearInstanceId: active?.id,
          blockInstanceId: active?.id,
        );
    final cancelFuture = ref.read(reminderServiceProvider).cancelAll();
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
    await cancelFuture;
    await ref.read(androidKeepAliveServiceProvider).stopForegroundSync();
    await ref.read(androidKeepAliveServiceProvider).cancelPeriodicCatchup();
    await ref.read(iosBackgroundServiceProvider).cancelRefresh();
    if (active != null) {
      await ref.read(tokenStoreProvider).deleteToken(active.id);
      await ref.read(instanceRegistryStoreProvider).clearCachedUser(active.id);
      await ref.read(instanceRegistryStoreProvider).clearLastEventId(active.id);
      await ref
          .read(instanceRegistryStoreProvider)
          .clearSeenNotifIds(active.id);
      await ref.read(appDatabaseProvider).clearInstance(active.id);
    }
    ref.read(selectedScopeFilterProvider.notifier).reset();
    state = AuthState.unauthenticated(capabilities: state.capabilities);
  }

  Future<void> handleUnauthorized() async {
    _refreshGeneration++;
    if (state.status == AuthStatus.unauthenticated) return;
    final active = ref.read(instanceRegistryProvider).activeInstance;
    ref
        .read(instanceRegistryStoreProvider)
        .bumpSession(
          clearInstanceId: active?.id,
          blockInstanceId: active?.id,
        );
    final cancelFuture = ref.read(reminderServiceProvider).cancelAll();
    if (active != null) {
      await ref.read(tokenStoreProvider).deleteToken(active.id);
      await ref.read(instanceRegistryStoreProvider).clearCachedUser(active.id);
      await ref.read(instanceRegistryStoreProvider).clearLastEventId(active.id);
      await ref
          .read(instanceRegistryStoreProvider)
          .clearSeenNotifIds(active.id);
      await ref.read(appDatabaseProvider).clearInstance(active.id);
    }
    ref.read(selectedScopeFilterProvider.notifier).reset();
    await cancelFuture;
    await ref.read(androidKeepAliveServiceProvider).stopForegroundSync();
    await ref.read(androidKeepAliveServiceProvider).cancelPeriodicCatchup();
    await ref.read(iosBackgroundServiceProvider).cancelRefresh();
    state = AuthState.unauthenticated(
      capabilities: state.capabilities,
      errorMessage: ref.read(appL10nProvider).authSessionExpired,
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

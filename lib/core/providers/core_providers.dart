import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/generated/app_localizations.dart';
import '../config/app_build_flags.dart';
import '../config/server_instance.dart';
import '../l10n/app_locale.dart';
import '../models/models.dart';
import '../network/oncue_api_client.dart';
import '../network/oncue_http_client.dart';
import '../network/sse_client.dart';
import '../notifications/local_reminder_service.dart';
import '../platform/background_keepalive_service.dart';
import '../push/push_transport.dart';
import '../routing/deep_link_handler.dart';
import '../storage/app_database.dart';
import '../storage/instance_registry_store.dart';
import '../storage/notification_sync_store.dart';
import '../storage/portable_storage.dart';
import '../storage/portable_windows_token_store.dart';
import '../storage/secure_token_store.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final tokenStoreProvider = Provider<TokenStore>((ref) {
  if (Platform.isWindows &&
      WindowsPortableMode.isActive &&
      WindowsPortableMode.dataDirPath != null) {
    return PortableWindowsTokenStore(
      Directory(WindowsPortableMode.dataDirPath!),
    );
  }
  return SecureTokenStore();
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() {
    unawaited(db.close());
  });
  return db;
});

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => LocalReminderService(
    prefs: ref.watch(sharedPreferencesProvider),
    syncStore: ref.watch(notificationSyncStoreProvider),
  ),
);

final inAppExternalCheckoutEnabledProvider = Provider<bool>(
  (ref) => AppBuildFlags.isInAppExternalCheckoutEnabled(),
);

final defaultServerConfigProvider = Provider<DefaultServerConfig?>(
  (ref) => AppBuildFlags.defaultServerConfig(),
);

final androidKeepAliveServiceProvider = Provider<AndroidKeepAliveService>(
  (ref) => AndroidKeepAliveService(),
);

final iosBackgroundServiceProvider = Provider<IosBackgroundService>(
  (ref) => IosBackgroundService(),
);

final desktopTrayServiceProvider = Provider<DesktopTrayService>((ref) {
  final service = DesktopTrayService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

final pushTransportProvider = Provider<PushTransport>(
  (ref) => const LocalOnlyPushTransport(),
);

final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>(
  (ref) => Connectivity().onConnectivityChanged,
);

final deepLinkHandlerProvider = Provider<DeepLinkHandler>((ref) {
  final handler = DeepLinkHandler();
  ref.onDispose(() => unawaited(handler.dispose()));
  return handler;
});

final notificationSyncStoreProvider = Provider<NotificationSyncStore>((ref) {
  final store = MemoryNotificationSyncStore();
  ref.onDispose(store.close);
  return store;
});

final instanceRegistryStoreProvider = Provider<InstanceRegistryStore>(
  (ref) => InstanceRegistryStore(
    ref.watch(sharedPreferencesProvider),
    syncStore: ref.watch(notificationSyncStoreProvider),
  ),
);

class InstanceRegistryState {
  const InstanceRegistryState({
    this.instances = const <ServerInstance>[],
    this.activeInstanceId,
  });

  final List<ServerInstance> instances;
  final String? activeInstanceId;

  ServerInstance? get activeInstance {
    if (activeInstanceId == null) return null;
    for (final item in instances) {
      if (item.id == activeInstanceId) return item;
    }
    return instances.isNotEmpty ? instances.first : null;
  }

  InstanceRegistryState copyWith({
    List<ServerInstance>? instances,
    String? activeInstanceId,
    bool clearActive = false,
  }) {
    return InstanceRegistryState(
      instances: instances ?? this.instances,
      activeInstanceId: clearActive
          ? null
          : (activeInstanceId ?? this.activeInstanceId),
    );
  }
}

class InstanceRegistryNotifier extends Notifier<InstanceRegistryState> {
  static const _uuid = Uuid();

  @override
  InstanceRegistryState build() {
    final store = ref.watch(instanceRegistryStoreProvider);
    final instances = store.loadInstances();
    final savedActive = store.loadActiveInstanceId();
    final activeExists =
        savedActive != null && instances.any((e) => e.id == savedActive);
    final resolvedActiveId = activeExists
        ? savedActive
        : (instances.isNotEmpty ? instances.first.id : null);
    store.reconcileActiveInstance(activeInstanceId: resolvedActiveId);
    return InstanceRegistryState(
      instances: instances,
      activeInstanceId: resolvedActiveId,
    );
  }

  Future<ServerInstance> upsertAndActivate({
    required String baseUrl,
    String? name,
    String? siteName,
    String? siteSubtitle,
  }) async {
    final normalized = normalizeServerUrl(baseUrl);
    final store = ref.read(instanceRegistryStoreProvider);
    final now = DateTime.now().toUtc();
    final existingIdx = state.instances.indexWhere(
      (i) => i.baseUrl == normalized,
    );
    final ServerInstance saved;
    final List<ServerInstance> nextList;

    if (existingIdx >= 0) {
      final existing = state.instances[existingIdx];
      saved = existing.copyWith(
        name: (name != null && name.trim().isNotEmpty)
            ? name.trim()
            : existing.name,
        siteName: siteName ?? existing.siteName,
        siteSubtitle: siteSubtitle ?? existing.siteSubtitle,
        lastConnectedAt: now,
      );
      nextList = [...state.instances]..[existingIdx] = saved;
    } else {
      saved = ServerInstance(
        id: _uuid.v4(),
        name: (name ?? '').trim(),
        baseUrl: normalized,
        siteName: siteName,
        siteSubtitle: siteSubtitle,
        lastConnectedAt: now,
      );
      nextList = [saved, ...state.instances];
    }

    final prevActiveId = state.activeInstanceId;
    final changed = prevActiveId != null && prevActiveId != saved.id;
    state = InstanceRegistryState(
      instances: nextList,
      activeInstanceId: saved.id,
    );
    if (prevActiveId != saved.id) {
      store.bumpSession(
        activeInstanceId: saved.id,
        updateActiveInstance: true,
      );
    }
    final cancelFuture = changed
        ? ref.read(reminderServiceProvider).cancelAll()
        : null;
    await store.saveInstances(nextList);
    await store.saveActiveInstanceId(saved.id);
    if (cancelFuture != null) {
      await cancelFuture;
    }
    return saved;
  }

  Future<void> selectInstance(String id) async {
    if (!state.instances.any((e) => e.id == id)) return;
    final changed = state.activeInstanceId != id;
    final store = ref.read(instanceRegistryStoreProvider);
    final nextList = state.instances
        .map(
          (e) => e.id == id
              ? e.copyWith(lastConnectedAt: DateTime.now().toUtc())
              : e,
        )
        .toList();
    state = InstanceRegistryState(instances: nextList, activeInstanceId: id);
    if (changed) {
      store.bumpSession(activeInstanceId: id, updateActiveInstance: true);
    }
    final cancelFuture = changed
        ? ref.read(reminderServiceProvider).cancelAll()
        : null;
    await store.saveInstances(nextList);
    await store.saveActiveInstanceId(id);
    if (cancelFuture != null) {
      await cancelFuture;
    }
  }

  Future<void> updateSiteMetadata(
    String instanceId, {
    String? siteName,
    String? siteSubtitle,
  }) async {
    final idx = state.instances.indexWhere((e) => e.id == instanceId);
    if (idx < 0) return;
    final cur = state.instances[idx];
    if (cur.siteName == siteName && cur.siteSubtitle == siteSubtitle) return;
    final next = [...state.instances]
      ..[idx] = cur.copyWith(siteName: siteName, siteSubtitle: siteSubtitle);
    state = state.copyWith(instances: next);
    await ref.read(instanceRegistryStoreProvider).saveInstances(next);
  }

  Future<void> removeInstance(String id) async {
    final store = ref.read(instanceRegistryStoreProvider);
    final removedActive = state.activeInstanceId == id;
    final nextList = state.instances.where((e) => e.id != id).toList();
    final nextActive = removedActive
        ? (nextList.isNotEmpty ? nextList.first.id : null)
        : state.activeInstanceId;
    state = InstanceRegistryState(
      instances: nextList,
      activeInstanceId: nextActive,
    );
    if (removedActive) {
      store.bumpSession(
        activeInstanceId: nextActive,
        updateActiveInstance: true,
        clearInstanceId: id,
        unblockInstanceId: id,
      );
    } else {
      store.clearInstanceSyncState(id, clearAuthBlock: true);
    }
    final cancelFuture = removedActive
        ? ref.read(reminderServiceProvider).cancelAll()
        : null;
    await store.saveInstances(nextList);
    await store.saveActiveInstanceId(nextActive);
    await ref.read(tokenStoreProvider).deleteToken(id);
    await ref.read(instanceRegistryStoreProvider).clearCachedUser(id);
    await ref.read(instanceRegistryStoreProvider).clearLastEventId(id);
    await ref.read(instanceRegistryStoreProvider).clearSeenNotifIds(id);
    await ref.read(instanceRegistryStoreProvider).clearPendingInviteCode(id);
    await ref.read(appDatabaseProvider).clearInstance(id);
    if (cancelFuture != null) {
      await cancelFuture;
    }
  }
}

final instanceRegistryProvider =
    NotifierProvider<InstanceRegistryNotifier, InstanceRegistryState>(
      InstanceRegistryNotifier.new,
    );

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(instanceRegistryStoreProvider).loadThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(instanceRegistryStoreProvider).saveThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class AppLocalePreferenceNotifier extends Notifier<AppLocalePreference> {
  @override
  AppLocalePreference build() {
    return ref.watch(instanceRegistryStoreProvider).loadAppLocalePreference();
  }

  Future<void> setPreference(AppLocalePreference preference) async {
    state = preference;
    await ref
        .read(instanceRegistryStoreProvider)
        .saveAppLocalePreference(preference);
  }
}

final appLocalePreferenceProvider =
    NotifierProvider<AppLocalePreferenceNotifier, AppLocalePreference>(
      AppLocalePreferenceNotifier.new,
    );

class SystemLocalesNotifier extends Notifier<List<Locale>> {
  @override
  List<Locale> build() => PlatformDispatcher.instance.locales;

  void update(List<Locale> locales) {
    state = locales;
  }
}

final systemLocalesProvider =
    NotifierProvider<SystemLocalesNotifier, List<Locale>>(
      SystemLocalesNotifier.new,
    );

class ServerLocaleHintNotifier extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void updateFromServerTag(String? rawTag) {
    state = normalizeLocaleTag(rawTag);
  }
}

final serverLocaleHintProvider =
    NotifierProvider<ServerLocaleHintNotifier, Locale?>(
      ServerLocaleHintNotifier.new,
    );

final resolvedLocaleProvider = Provider<Locale>((ref) {
  final pref = ref.watch(appLocalePreferenceProvider);
  if (pref == AppLocalePreference.system) {
    final serverHint = ref.watch(serverLocaleHintProvider);
    if (serverHint != null) return serverHint;
  }
  final sysLocales = ref.watch(systemLocalesProvider);
  return pref.resolve(sysLocales);
});

final appL10nProvider = Provider<AppLocalizations>((ref) {
  final locale = ref.watch(resolvedLocaleProvider);
  return lookupAppL10n(locale);
});

class SuppressForegroundNotificationsNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref
        .watch(instanceRegistryStoreProvider)
        .loadSuppressForegroundNotifications();
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref
        .read(instanceRegistryStoreProvider)
        .saveSuppressForegroundNotifications(enabled);
  }
}

final suppressForegroundNotificationsProvider =
    NotifierProvider<SuppressForegroundNotificationsNotifier, bool>(
      SuppressForegroundNotificationsNotifier.new,
    );

class InFlightTaskActionsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  bool tryAcquire(String taskId) {
    if (state.contains(taskId)) return false;
    state = {...state, taskId};
    return true;
  }

  void release(String taskId) {
    if (!state.contains(taskId)) return;
    state = {
      for (final id in state)
        if (id != taskId) id,
    };
  }

  Future<T?> runGuarded<T>(String taskId, Future<T> Function() action) async {
    if (!tryAcquire(taskId)) return null;
    try {
      return await action();
    } finally {
      release(taskId);
    }
  }
}

final inFlightTaskActionsProvider =
    NotifierProvider<InFlightTaskActionsNotifier, Set<String>>(
      InFlightTaskActionsNotifier.new,
    );

class LastCatchupSyncAtNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void record(DateTime timestamp) => state = timestamp;
}

final lastCatchupSyncAtProvider =
    NotifierProvider<LastCatchupSyncAtNotifier, DateTime?>(
      LastCatchupSyncAtNotifier.new,
    );

typedef ManualCatchupRunner = Future<int> Function();

/// Hook invoked to manually run an unread notification catch-up sync.
///
/// Wired in `lib/app/bootstrap.dart` so `features/` stays decoupled from `app/`.
final manualCatchupRunnerProvider = Provider<ManualCatchupRunner?>(
  (ref) => null,
);

/// Hook invoked by [httpClientProvider] when an authenticated request returns 401.
///
/// Wired to auth state inside `lib/app/bootstrap.dart` so `core/` stays
/// decoupled from `features/`.
final unauthorizedHandlerProvider = Provider<VoidCallback?>((ref) => null);

final httpClientProvider = Provider<OnCueHttpClient?>((ref) {
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  if (active == null) return null;
  final tokenStore = ref.watch(tokenStoreProvider);
  final onUnauthorized = ref.watch(unauthorizedHandlerProvider);
  final client = OnCueHttpClient(
    baseUrl: active.baseUrl,
    tokenProvider: () => tokenStore.readToken(active.id),
    localeTagProvider: () =>
        toAcceptLanguageTag(ref.read(resolvedLocaleProvider)),
    onUnauthorized: onUnauthorized,
  );
  ref.onDispose(client.close);
  return client;
});

final apiClientProvider = Provider<OnCueApiClient?>((ref) {
  final http = ref.watch(httpClientProvider);
  if (http == null) return null;
  return OnCueApiClient(http);
});

final sseClientProvider = Provider<OnCueSseClient?>((ref) {
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  if (active == null) return null;
  final tokenStore = ref.watch(tokenStoreProvider);
  final registryStore = ref.watch(instanceRegistryStoreProvider);
  final onUnauthorized = ref.watch(unauthorizedHandlerProvider);
  final client = OnCueSseClient(
    baseUrl: active.baseUrl,
    tokenProvider: () => tokenStore.readToken(active.id),
    localeTagProvider: () =>
        toAcceptLanguageTag(ref.read(resolvedLocaleProvider)),
    initialLastEventId: registryStore.loadLastEventId(active.id),
    onLastEventIdChanged: (id) {
      unawaited(registryStore.saveLastEventId(active.id, id));
    },
    onUnauthorized: onUnauthorized,
  );
  ref.onDispose(client.dispose);
  return client;
});

final sseConnectionStateProvider = StreamProvider<SseConnectionState>((
  ref,
) async* {
  final client = ref.watch(sseClientProvider);
  if (client == null) {
    yield SseConnectionState.disconnected;
    return;
  }
  yield client.state;
  yield* client.stateStream;
});

final sseStatusNoticeProvider = StreamProvider<String?>((ref) async* {
  final client = ref.watch(sseClientProvider);
  if (client == null) {
    yield null;
    return;
  }
  yield client.lastErrorMessage;
  yield* client.noticeStream;
});

typedef CapabilitiesProber = Future<Capabilities> Function(
  String normalizedUrl,
);

final capabilitiesProberProvider = Provider<CapabilitiesProber>((ref) {
  return (String normalizedUrl) async {
    final http = OnCueHttpClient(
      baseUrl: normalizedUrl,
      tokenProvider: () async => null,
      localeTagProvider: () =>
          toAcceptLanguageTag(ref.read(resolvedLocaleProvider)),
    );
    try {
      return await OnCueApiClient(http).capabilities();
    } finally {
      http.close();
    }
  };
});

class PendingInviteCodeNotifier extends Notifier<String?> {
  final Map<String, int> _mutationSeqByInstance = <String, int>{};
  Future<void> _persistChain = Future<void>.value();

  @override
  String? build() {
    final activeId = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstanceId),
    );
    if (activeId == null) return null;
    return ref.watch(instanceRegistryStoreProvider).loadPendingInviteCode(activeId);
  }

  Future<void> setCode(String? code, {String? instanceId}) {
    final clean = code?.trim() ?? '';
    final nextValue = clean.isEmpty ? null : clean;
    final activeId = ref.read(instanceRegistryProvider).activeInstanceId;
    final targetInstanceId = instanceId ?? activeId;
    if (targetInstanceId == null) {
      state = nextValue;
      return Future<void>.value();
    }
    final seq = (_mutationSeqByInstance[targetInstanceId] ?? 0) + 1;
    _mutationSeqByInstance[targetInstanceId] = seq;
    final store = ref.read(instanceRegistryStoreProvider);
    if (targetInstanceId == activeId) {
      state = nextValue;
    }
    // If a listener synchronously cleared or superseded this code, skip stale persistence.
    if (_mutationSeqByInstance[targetInstanceId] != seq) {
      return _persistChain;
    }
    _persistChain = _persistChain.catchError((_) {}).then((_) async {
      if (_mutationSeqByInstance[targetInstanceId] != seq) return;
      await store.savePendingInviteCode(targetInstanceId, nextValue);
    });
    return _persistChain;
  }

  Future<void> clear({String? instanceId}) =>
      setCode(null, instanceId: instanceId);
}

final pendingInviteCodeProvider =
    NotifierProvider<PendingInviteCodeNotifier, String?>(
      PendingInviteCodeNotifier.new,
    );

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/storage/app_database.dart';
import '../../core/utils/task_rules.dart';
import '../auth/auth_controller.dart';
import 'api_error_feedback.dart';

enum ScheduleViewMode { timeline, week, board }

class CachedData<T> {
  const CachedData({
    required this.data,
    required this.isFromOfflineCache,
    this.cachedAt,
  });

  final T data;
  final bool isFromOfflineCache;
  final DateTime? cachedAt;
}

class PendingUndoAction {
  const PendingUndoAction({
    required this.api,
    required this.expiresAt,
    required this.run,
  });

  final OnCueApiClient api;
  final DateTime expiresAt;
  final Future<void> Function() run;
}

class PendingUndoNotifier extends Notifier<PendingUndoAction?> {
  @override
  PendingUndoAction? build() {
    ref.watch(apiClientProvider);
    ref.watch(authControllerProvider.select((s) => s.user?.userId));
    return null;
  }

  void set(PendingUndoAction action) => state = action;

  void clear() => state = null;
}

final pendingUndoProvider =
    NotifierProvider<PendingUndoNotifier, PendingUndoAction?>(
      PendingUndoNotifier.new,
    );

class ScheduleViewModeNotifier extends Notifier<ScheduleViewMode> {
  @override
  ScheduleViewMode build() => ScheduleViewMode.timeline;

  void setMode(ScheduleViewMode mode) => state = mode;
}

final scheduleViewModeProvider =
    NotifierProvider<ScheduleViewModeNotifier, ScheduleViewMode>(
      ScheduleViewModeNotifier.new,
    );

typedef TeamSelection = ({String scopeId, String? memberId});

class TeamSelectionNotifier extends Notifier<TeamSelection?> {
  @override
  TeamSelection? build() => null;
  void update(TeamSelection? value) => state = value;
}

final teamSelectionProvider =
    NotifierProvider<TeamSelectionNotifier, TeamSelection?>(
      TeamSelectionNotifier.new,
    );

class SelectedScopeFilterNotifier extends Notifier<String> {
  @override
  String build() => 'ALL';

  void select(String scopeId) {
    ref.read(teamSelectionProvider.notifier).update(null);
    state = scopeId;
  }

  void openTeam(String scopeId, {String? memberId}) {
    if (scopeId.startsWith('personal/')) return select(scopeId);
    ref.read(teamSelectionProvider.notifier).update((
      scopeId: scopeId,
      memberId: memberId,
    ));
    state = scopeId;
  }

  void reset() => select('ALL');
}

final selectedScopeFilterProvider =
    NotifierProvider<SelectedScopeFilterNotifier, String>(
      SelectedScopeFilterNotifier.new,
    );

class ShowCompletedBoardNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setValue(bool value) => state = value;

  void toggle() => state = !state;
}

final showCompletedBoardProvider =
    NotifierProvider<ShowCompletedBoardNotifier, bool>(
      ShowCompletedBoardNotifier.new,
    );

class HideWaitingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setValue(bool value) => state = value;

  void toggle() => state = !state;
}

final hideWaitingProvider = NotifierProvider<HideWaitingNotifier, bool>(
  HideWaitingNotifier.new,
);

class WeekOffsetNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void prev() => state -= 1;

  void next() => state += 1;

  void resetToday() => state = 0;

  void setOffset(int value) => state = value;
}

final weekOffsetProvider = NotifierProvider<WeekOffsetNotifier, int>(
  WeekOffsetNotifier.new,
);

Future<CachedData<T>> _fetchWithOfflineCache<T>(
  Ref ref, {
  required T emptyValue,
  required Future<T> Function(OnCueApiClient api, String instanceId)
  fetchAndPersist,
  required Future<CachedSnapshot<T>?> Function(String instanceId) readCache,
  bool throwIfUnauthenticated = false,
}) async {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((a) => a.isAuthenticated),
  );
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  final api = ref.watch(apiClientProvider);
  if (!isAuthenticated || active == null || api == null) {
    if (throwIfUnauthenticated) {
      throw const ApiProblemException(
        status: 401,
        code: 'UNAUTHORIZED',
        title: 'Unauthorized',
        detail: '',
      );
    }
    return CachedData(data: emptyValue, isFromOfflineCache: false);
  }

  try {
    final data = await fetchAndPersist(api, active.id);
    return CachedData(data: data, isFromOfflineCache: false);
  } on ApiProblemException catch (e) {
    if (e.isNetworkError) {
      final cached = await readCache(active.id);
      if (cached != null) {
        return CachedData(
          data: cached.data,
          isFromOfflineCache: true,
          cachedAt: cached.updatedAt,
        );
      }
    }
    rethrow;
  }
}

final scopesProvider = FutureProvider<CachedData<List<Scope>>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return _fetchWithOfflineCache<List<Scope>>(
    ref,
    emptyValue: const <Scope>[],
    fetchAndPersist: (api, instanceId) async {
      final items = await api.listScopes();
      await db.replaceScopes(instanceId, items);
      return items;
    },
    readCache: db.readScopes,
  );
});

final membersByScopeProvider =
    FutureProvider<CachedData<Map<String, List<ScopeMember>>>>((ref) async {
      final isAuthenticated = ref.watch(
        authControllerProvider.select((a) => a.isAuthenticated),
      );
      final active = ref.watch(
        instanceRegistryProvider.select((s) => s.activeInstance),
      );
      final api = ref.watch(apiClientProvider);
      final db = ref.watch(appDatabaseProvider);
      final scopesAsync = ref.watch(scopesProvider);
      if (!isAuthenticated || active == null || api == null) {
        return const CachedData(
          data: <String, List<ScopeMember>>{},
          isFromOfflineCache: false,
        );
      }
      final scopes = scopesAsync.valueOrNull?.data ?? const <Scope>[];
      if (scopes.isEmpty) {
        return const CachedData(
          data: <String, List<ScopeMember>>{},
          isFromOfflineCache: false,
        );
      }
      if (scopesAsync.valueOrNull?.isFromOfflineCache == true) {
        final cached = await db.readMembersByScope(active.id);
        if (cached != null) {
          return CachedData(
            data: cached.data,
            isFromOfflineCache: true,
            cachedAt: cached.updatedAt,
          );
        }
      }
      try {
        final entries = await Future.wait(
          scopes.map((s) async {
            try {
              final members = await api.listMembers(s.scopeId);
              return MapEntry(s.scopeId, members);
            } on ApiProblemException catch (e) {
              if (e.isNetworkError) rethrow;
              return MapEntry(s.scopeId, const <ScopeMember>[]);
            }
          }),
        );
        final result = Map<String, List<ScopeMember>>.fromEntries(entries);
        await db.replaceScopeMembers(active.id, result);
        return CachedData(data: result, isFromOfflineCache: false);
      } on ApiProblemException catch (e) {
        if (e.isNetworkError) {
          final cached = await db.readMembersByScope(active.id);
          if (cached != null) {
            return CachedData(
              data: cached.data,
              isFromOfflineCache: true,
              cachedAt: cached.updatedAt,
            );
          }
        }
        rethrow;
      }
    });

final myScheduleProvider = FutureProvider<CachedData<MyScheduleResponse>>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  final reminders = ref.watch(reminderServiceProvider);
  final originUserId = ref.watch(
    authControllerProvider.select((a) => a.user?.userId),
  );
  final reminderPrefs = ref.watch(
    authControllerProvider.select(
      (a) => (
        a.user?.preferences.dueSoonMinutes ?? 120,
        a.user?.preferences.quietStartMin,
        a.user?.preferences.quietEndMin,
        a.user?.preferences.workStartMin ?? 540,
        a.user?.preferences.timezone ?? 'Asia/Shanghai',
        a.user?.preferences.workPreset ?? 'STANDARD_9_18',
        a.user?.preferences.workEndMin ?? 1080,
      ),
    ),
  );
  var disposed = false;
  ref.onDispose(() => disposed = true);

  return _fetchWithOfflineCache<MyScheduleResponse>(
    ref,
    emptyValue: const MyScheduleResponse(),
    fetchAndPersist: (api, instanceId) async {
      bool stillCurrent() =>
          !disposed &&
          ref.read(instanceRegistryProvider).activeInstanceId == instanceId &&
          ref.read(authControllerProvider).isAuthenticated &&
          ref.read(authControllerProvider).user?.userId == originUserId;

      final res = await api.mySchedule(includeDone: true);
      if (!stillCurrent()) return res;
      await db.replaceMySchedule(instanceId, res);
      if (!stillCurrent()) return res;
      await reminders.syncDueReminders(
        [...res.scheduledTasks, ...res.flexTasks],
        dueSoonMinutes: reminderPrefs.$1,
        quietStartMin: reminderPrefs.$2,
        quietEndMin: reminderPrefs.$3,
        workStartMin: reminderPrefs.$4,
        timezone: reminderPrefs.$5,
        workPreset: reminderPrefs.$6,
        workEndMin: reminderPrefs.$7,
        instanceId: instanceId,
      );
      return res;
    },
    readCache: db.readMySchedule,
  );
});

// Team data is never persisted as personal tasks or scheduled as local reminders.
final teamScheduleProvider = FutureProvider.autoDispose
    .family<CachedData<MyScheduleResponse>, String>((ref, scopeId) async {
      final api = ref.watch(apiClientProvider);
      final user = ref.watch(
        authControllerProvider.select((s) => s.user?.userId),
      );
      if (api == null || user == null) {
        return const CachedData(
          data: MyScheduleResponse(),
          isFromOfflineCache: true,
        );
      }
      final tasks = await api.scopeSchedule(scopeId);
      return CachedData(
        data: MyScheduleResponse(
          scheduledTasks: tasks
              .where((t) => t.timeMode != TimeMode.flexible)
              .toList(),
          flexTasks: tasks
              .where((t) => t.timeMode == TimeMode.flexible)
              .toList(),
        ),
        isFromOfflineCache: false,
      );
    });

final displayedScheduleProvider =
    Provider<AsyncValue<CachedData<MyScheduleResponse>>>((ref) {
      final team = ref.watch(teamSelectionProvider);
      if (team == null) return ref.watch(myScheduleProvider);
      return ref.watch(teamScheduleProvider(team.scopeId));
    });

final myInboxProvider = FutureProvider<CachedData<MyInboxResponse>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return _fetchWithOfflineCache<MyInboxResponse>(
    ref,
    emptyValue: const MyInboxResponse(),
    fetchAndPersist: (api, instanceId) async {
      final res = await api.myInbox();
      await db.saveInbox(instanceId, res);
      return res;
    },
    readCache: db.readInbox,
  );
});

final myFactsProvider = FutureProvider<CachedData<List<CanonicalFact>>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return _fetchWithOfflineCache<List<CanonicalFact>>(
    ref,
    emptyValue: const <CanonicalFact>[],
    fetchAndPersist: (api, instanceId) async {
      final items = await api.myFacts();
      await db.replaceFacts(instanceId, items);
      return items;
    },
    readCache: db.readFacts,
  );
});

final notificationsProvider = FutureProvider<CachedData<NotificationsResponse>>(
  (ref) {
    final db = ref.watch(appDatabaseProvider);
    return _fetchWithOfflineCache<NotificationsResponse>(
      ref,
      emptyValue: const NotificationsResponse(),
      fetchAndPersist: (api, instanceId) async {
        final res = await api.listNotifications(limit: 50);
        await db.replaceNotifications(instanceId, res.items);
        return res;
      },
      readCache: db.readNotifications,
    );
  },
);

final taskDetailProvider = FutureProvider.family<CachedData<TaskCard>, String>((
  ref,
  taskId,
) {
  final db = ref.watch(appDatabaseProvider);
  return _fetchWithOfflineCache<TaskCard>(
    ref,
    emptyValue: TaskCard(
      taskId: taskId,
      scopeId: '',
      creatorId: '',
      assigneeId: '',
      state: TaskState.ready,
      title: '',
    ),
    throwIfUnauthenticated: true,
    fetchAndPersist: (api, instanceId) async {
      final task = await api.getTask(taskId);
      await db.updateCachedTaskIfPresent(instanceId, task);
      return task;
    },
    readCache: (instanceId) => db.readTaskById(instanceId, taskId),
  );
});

final scopesByIdProvider = Provider<Map<String, Scope>>((ref) {
  final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const <Scope>[];
  return <String, Scope>{for (final s in scopes) s.scopeId: s};
});

final membersByIdProvider = Provider<Map<String, ScopeMember>>((ref) {
  final byScope =
      ref.watch(membersByScopeProvider).valueOrNull?.data ??
      const <String, List<ScopeMember>>{};
  return <String, ScopeMember>{
    for (final members in byScope.values)
      for (final member in members) member.userId: member,
  };
});

final activeScheduleCountProvider = Provider<int>((ref) {
  final res = ref.watch(myScheduleProvider).valueOrNull?.data;
  if (res == null) return 0;
  return [...res.scheduledTasks, ...res.flexTasks]
      .where(
        (t) =>
            t.state != TaskState.done && t.state != TaskState.cancelledNotice,
      )
      .length;
});

final myInvitesProvider = FutureProvider<MyInvitesResponse>((ref) async {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((a) => a.isAuthenticated),
  );
  final isOffline = ref.watch(
    authControllerProvider.select((a) => a.isOfflineSession),
  );
  final api = ref.watch(apiClientProvider);
  if (!isAuthenticated || isOffline || api == null) {
    return const MyInvitesResponse();
  }
  try {
    return await api.getMyInvites();
  } on ApiProblemException {
    return const MyInvitesResponse();
  }
});

final pendingRunsProvider = FutureProvider<List<IngestRun>>((ref) async {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((a) => a.isAuthenticated),
  );
  final isOffline = ref.watch(
    authControllerProvider.select((a) => a.isOfflineSession),
  );
  final api = ref.watch(apiClientProvider);
  if (!isAuthenticated || isOffline || api == null) {
    return const <IngestRun>[];
  }
  try {
    return await api.listRuns(status: 'WAITING_HUMAN');
  } on ApiProblemException {
    return const <IngestRun>[];
  }
});

final organizationsProvider = FutureProvider<List<Organization>>((ref) async {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((a) => a.isAuthenticated),
  );
  final isOffline = ref.watch(
    authControllerProvider.select((a) => a.isOfflineSession),
  );
  final api = ref.watch(apiClientProvider);
  if (!isAuthenticated || isOffline || api == null) {
    return const <Organization>[];
  }
  return api.listOrganizations();
});

final inboxActionableCountProvider = Provider<int>((ref) {
  final inbox = ref.watch(myInboxProvider).valueOrNull?.data;
  final invites = ref.watch(myInvitesProvider).valueOrNull;
  final pendingRuns = ref.watch(pendingRunsProvider).valueOrNull;
  return (inbox?.actionableCount ?? 0) +
      (invites?.scopeInvites.length ?? 0) +
      (invites?.orgInvites.length ?? 0) +
      (pendingRuns?.length ?? 0);
});

class SyncTickNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final orgSyncTickProvider = NotifierProvider<SyncTickNotifier, int>(
  SyncTickNotifier.new,
);

final scopeInvitesSyncTickProvider = NotifierProvider<SyncTickNotifier, int>(
  SyncTickNotifier.new,
);

final developerTokensProvider =
    FutureProvider.autoDispose<List<DeveloperToken>>((ref) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const <DeveloperToken>[];
      return api.developerTokens();
    });

final scopeBotGrantsProvider = FutureProvider.autoDispose
    .family<List<BotScopeGrant>, String>((ref, scopeId) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const <BotScopeGrant>[];
      return api.listScopeBotGrants(scopeId);
    });

void _invalidateWorkspace(void Function(ProviderOrFamily) invalidate) {
  invalidate(myScheduleProvider);
  invalidate(teamScheduleProvider);
  invalidate(myInboxProvider);
  invalidate(myInvitesProvider);
  invalidate(pendingRunsProvider);
  invalidate(organizationsProvider);
  invalidate(myFactsProvider);
  invalidate(notificationsProvider);
  invalidate(scopesProvider);
  invalidate(membersByScopeProvider);
  invalidate(developerTokensProvider);
  invalidate(scopeBotGrantsProvider);
}

void invalidateWorkspaceData(WidgetRef ref) {
  _invalidateWorkspace(ref.invalidate);
  ref.read(orgSyncTickProvider.notifier).bump();
  ref.read(scopeInvitesSyncTickProvider.notifier).bump();
}

void invalidateWorkspaceFromRef(Ref ref) {
  _invalidateWorkspace(ref.invalidate);
  ref.read(orgSyncTickProvider.notifier).bump();
  ref.read(scopeInvitesSyncTickProvider.notifier).bump();
}

void invalidateWorkspaceFromContainer(ProviderContainer container) {
  _invalidateWorkspace(container.invalidate);
  container.read(orgSyncTickProvider.notifier).bump();
  container.read(scopeInvitesSyncTickProvider.notifier).bump();
}

/// Executes a task FSM action and shows an actionable 5-second undo SnackBar
/// when completing a task (`undo_complete`).
Future<TaskActionResponse?> performTaskActionWithFeedback({
  required BuildContext context,
  required WidgetRef ref,
  required TaskCard task,
  required TaskAction action,
  Map<String, dynamic> payload = const <String, dynamic>{},
}) async {
  final api = ref.read(apiClientProvider);
  if (api == null) return null;
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  return ref.read(inFlightTaskActionsProvider.notifier).runGuarded<
    TaskActionResponse?
  >(task.taskId, () async {
    try {
      final res = await api.taskAction(
        task.taskId,
        action,
        payload: payload,
        expectedVersion: task.version,
      );
      if (action == TaskAction.complete || action == TaskAction.cancel) {
        await container
            .read(reminderServiceProvider)
            .cancelForTask(task.taskId);
      }
      invalidateWorkspaceFromContainer(container);
      container.invalidate(taskDetailProvider(task.taskId));
      if (!context.mounted) return res;

      if (action == TaskAction.complete) {
        final l10n = context.l10n;
        final updated = res.task;
        Future<void> runUndo() async {
          if (container.read(apiClientProvider) != api ||
              container.read(authControllerProvider).isOfflineSession) {
            return;
          }
          await container
              .read(inFlightTaskActionsProvider.notifier)
              .runGuarded<void>(updated.taskId, () async {
                try {
                  await api.taskAction(
                    updated.taskId,
                    TaskAction.undoComplete,
                    expectedVersion: updated.version,
                  );
                  invalidateWorkspaceFromContainer(container);
                  container.invalidate(taskDetailProvider(updated.taskId));
                } on ApiProblemException catch (e) {
                  if (messenger.mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          localizeApiProblem(e, container.read(appL10nProvider)),
                        ),
                      ),
                    );
                  }
                } on Exception catch (e) {
                  if (messenger.mounted) {
                    messenger.showSnackBar(SnackBar(content: Text('$e')));
                  }
                }
              });
        }
        container
            .read(pendingUndoProvider.notifier)
            .set(
              PendingUndoAction(
                api: api,
                expiresAt: DateTime.now().add(const Duration(seconds: 10)),
                run: runUndo,
              ),
            );
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 5),
            content: Text(l10n.taskCompletedToast(task.title)),
            action: SnackBarAction(
              label: l10n.taskUndoBtn,
              textColor: const Color(0xFF67E8F9),
              onPressed: () {
                container.read(pendingUndoProvider.notifier).clear();
                unawaited(runUndo());
              },
            ),
          ),
        );
      } else if (action == TaskAction.toggleRigidity) {
        final l10n = context.l10n;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              res.task.rigidity == Rigidity.hardLock
                  ? l10n.taskLockedToast(task.title)
                  : l10n.taskUnlockedToast(task.title),
            ),
          ),
        );
      } else if (action == TaskAction.accept) {
        messenger.showSnackBar(
          SnackBar(content: Text(context.l10n.taskAcceptedToast(task.title))),
        );
      } else if (action == TaskAction.decline) {
        messenger.showSnackBar(
          SnackBar(content: Text(context.l10n.taskDeclinedToast(task.title))),
        );
      } else if (action == TaskAction.ackCancel) {
        messenger.showSnackBar(
          SnackBar(content: Text(context.l10n.taskAckCancelToast(task.title))),
        );
      }
      return res;
    } on ApiProblemException catch (e) {
      if (e.status == 409) {
        invalidateWorkspaceFromContainer(container);
        container.invalidate(taskDetailProvider(task.taskId));
      }
      if (context.mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
      return null;
    }
  });
}

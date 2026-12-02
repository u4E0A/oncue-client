import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../auth/auth_controller.dart';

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

final scheduleViewModeProvider = StateProvider<ScheduleViewMode>(
  (ref) => ScheduleViewMode.timeline,
);

final selectedScopeFilterProvider = StateProvider<String>((ref) => 'ALL');
final showCompletedBoardProvider = StateProvider<bool>((ref) => false);
final hideWaitingProvider = StateProvider<bool>((ref) => false);

final scopesProvider = FutureProvider<CachedData<List<Scope>>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  final api = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  if (!auth.isAuthenticated || active == null || api == null) {
    return const CachedData(data: <Scope>[], isFromOfflineCache: false);
  }
  try {
    final items = await api.listScopes();
    await db.replaceScopes(active.id, items);
    return CachedData(data: items, isFromOfflineCache: false);
  } on ApiProblemException catch (e) {
    if (e.isNetworkError) {
      final cached = await db.readScopes(active.id);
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

final membersByScopeProvider =
    FutureProvider<CachedData<Map<String, List<ScopeMember>>>>((ref) async {
      final auth = ref.watch(authControllerProvider);
      final active = ref.watch(
        instanceRegistryProvider.select((s) => s.activeInstance),
      );
      final api = ref.watch(apiClientProvider);
      final db = ref.watch(appDatabaseProvider);
      final scopesAsync = ref.watch(scopesProvider);
      if (!auth.isAuthenticated || active == null || api == null) {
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
        final result = <String, List<ScopeMember>>{};
        for (final s in scopes) {
          try {
            result[s.scopeId] = await api.listMembers(s.scopeId);
          } on ApiProblemException catch (e) {
            if (e.isNetworkError) rethrow;
            result[s.scopeId] = const <ScopeMember>[];
          }
        }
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
) async {
  final auth = ref.watch(authControllerProvider);
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  final api = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  final reminders = ref.watch(reminderServiceProvider);
  if (!auth.isAuthenticated || active == null || api == null) {
    return const CachedData(
      data: MyScheduleResponse(),
      isFromOfflineCache: false,
    );
  }
  try {
    final res = await api.mySchedule(includeDone: true);
    await db.replaceMySchedule(active.id, res);
    final leadMin = auth.user?.preferences.dueSoonMinutes ?? 120;
    await reminders.syncDueReminders(
      [...res.scheduledTasks, ...res.flexTasks],
      dueSoonMinutes: leadMin,
    );
    return CachedData(data: res, isFromOfflineCache: false);
  } on ApiProblemException catch (e) {
    if (e.isNetworkError) {
      final cached = await db.readMySchedule(active.id);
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

final myInboxProvider = FutureProvider<CachedData<MyInboxResponse>>((
  ref,
) async {
  final auth = ref.watch(authControllerProvider);
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  final api = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  if (!auth.isAuthenticated || active == null || api == null) {
    return const CachedData(
      data: MyInboxResponse(),
      isFromOfflineCache: false,
    );
  }
  try {
    final res = await api.myInbox();
    await db.saveInbox(active.id, res);
    return CachedData(data: res, isFromOfflineCache: false);
  } on ApiProblemException catch (e) {
    if (e.isNetworkError) {
      final cached = await db.readInbox(active.id);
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

final myFactsProvider = FutureProvider<CachedData<List<CanonicalFact>>>((
  ref,
) async {
  final auth = ref.watch(authControllerProvider);
  final active = ref.watch(
    instanceRegistryProvider.select((s) => s.activeInstance),
  );
  final api = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);
  if (!auth.isAuthenticated || active == null || api == null) {
    return const CachedData(
      data: <CanonicalFact>[],
      isFromOfflineCache: false,
    );
  }
  try {
    final items = await api.myFacts();
    await db.replaceFacts(active.id, items);
    return CachedData(data: items, isFromOfflineCache: false);
  } on ApiProblemException catch (e) {
    if (e.isNetworkError) {
      final cached = await db.readFacts(active.id);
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

final notificationsProvider =
    FutureProvider<CachedData<NotificationsResponse>>((ref) async {
      final auth = ref.watch(authControllerProvider);
      final active = ref.watch(
        instanceRegistryProvider.select((s) => s.activeInstance),
      );
      final api = ref.watch(apiClientProvider);
      final db = ref.watch(appDatabaseProvider);
      if (!auth.isAuthenticated || active == null || api == null) {
        return const CachedData(
          data: NotificationsResponse(),
          isFromOfflineCache: false,
        );
      }
      try {
        final res = await api.listNotifications(limit: 50);
        await db.replaceNotifications(active.id, res.items);
        return CachedData(data: res, isFromOfflineCache: false);
      } on ApiProblemException catch (e) {
        if (e.isNetworkError) {
          final cached = await db.readNotifications(active.id);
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

final taskDetailProvider =
    FutureProvider.family<CachedData<TaskCard>, String>((ref, taskId) async {
      final auth = ref.watch(authControllerProvider);
      final active = ref.watch(
        instanceRegistryProvider.select((s) => s.activeInstance),
      );
      final api = ref.watch(apiClientProvider);
      final db = ref.watch(appDatabaseProvider);
      if (!auth.isAuthenticated || active == null || api == null) {
        throw const ApiProblemException(
          status: 401,
          code: 'UNAUTHORIZED',
          title: 'Unauthorized',
          detail: '未登录',
        );
      }
      try {
        final task = await api.getTask(taskId);
        await db.saveTask(active.id, task);
        return CachedData(data: task, isFromOfflineCache: false);
      } on ApiProblemException catch (e) {
        if (e.isNetworkError) {
          final cached = await db.readTaskById(active.id, taskId);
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

void invalidateWorkspaceData(WidgetRef ref) {
  ref.invalidate(myScheduleProvider);
  ref.invalidate(myInboxProvider);
  ref.invalidate(myFactsProvider);
  ref.invalidate(notificationsProvider);
  ref.invalidate(scopesProvider);
  ref.invalidate(membersByScopeProvider);
}

void invalidateWorkspaceFromRef(Ref ref) {
  ref.invalidate(myScheduleProvider);
  ref.invalidate(myInboxProvider);
  ref.invalidate(myFactsProvider);
  ref.invalidate(notificationsProvider);
  ref.invalidate(scopesProvider);
  ref.invalidate(membersByScopeProvider);
}

/// Keeps the SSE stream lifecycle aligned with auth state and invalidates
/// affected workspace caches on incoming domain events.
final realtimeSyncProvider = Provider<void>((ref) {
  final auth = ref.watch(authControllerProvider);
  final sse = ref.watch(sseClientProvider);
  if (sse == null) return;

  if (!auth.isAuthenticated) {
    sse.stop();
    return;
  }

  sse.start();
  final sub = sse.events.listen((ev) {
    final t = ev.eventType;
    if (t == 'instance.settings_updated') {
      unawaited(ref.read(authControllerProvider.notifier).refreshCapabilitiesOnly());
    } else if (t == 'scope.updated' || t == 'member.shadow_promoted') {
      ref.invalidate(scopesProvider);
      ref.invalidate(membersByScopeProvider);
    } else if (t.startsWith('notification.')) {
      ref.invalidate(notificationsProvider);
    } else if (t.startsWith('fact.')) {
      ref.invalidate(myFactsProvider);
    }
    if (t.startsWith('task.') || t.startsWith('rebalance.')) {
      ref.invalidate(myScheduleProvider);
      ref.invalidate(myInboxProvider);
      final taskId = ev.payload['task_id']?.toString();
      if (taskId != null && taskId.isNotEmpty) {
        ref.invalidate(taskDetailProvider(taskId));
      }
    }
  });

  ref.onDispose(() {
    unawaited(sub.cancel());
    sse.stop();
  });
});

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
  final messenger = ScaffoldMessenger.of(context);
  try {
    final res = await api.taskAction(
      task.taskId,
      action,
      payload: payload,
      expectedVersion: task.version,
    );
    invalidateWorkspaceData(ref);
    ref.invalidate(taskDetailProvider(task.taskId));
    if (!context.mounted) return res;

    if (action == TaskAction.complete) {
      final updated = res.task;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          content: Text('已完成「${task.title}」'),
          action: SnackBarAction(
            label: '撤销',
            textColor: const Color(0xFF67E8F9),
            onPressed: () {
              unawaited(() async {
                try {
                  await api.taskAction(
                    updated.taskId,
                    TaskAction.undoComplete,
                    expectedVersion: updated.version,
                  );
                  invalidateWorkspaceData(ref);
                  ref.invalidate(taskDetailProvider(updated.taskId));
                } on ApiProblemException catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(e.userMessage)),
                  );
                }
              }());
            },
          ),
        ),
      );
    } else if (action == TaskAction.toggleRigidity) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            res.task.rigidity == Rigidity.hardLock
                ? '已锁定「${task.title}」'
                : '已解锁「${task.title}」为可协商',
          ),
        ),
      );
    } else if (action == TaskAction.accept) {
      messenger.showSnackBar(SnackBar(content: Text('已确认「${task.title}」')));
    } else if (action == TaskAction.decline) {
      messenger.showSnackBar(
        SnackBar(content: Text('已直接拒绝「${task.title}」并通知发起人')),
      );
    } else if (action == TaskAction.ackCancel) {
      messenger.showSnackBar(SnackBar(content: Text('已确认取消「${task.title}」')));
    }
    return res;
  } on ApiProblemException catch (e) {
    if (e.status == 409) {
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(task.taskId));
    }
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(e.userMessage)));
    }
    return null;
  }
}

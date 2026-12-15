import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';
import 'quick_create_task_sheet.dart';
import 'status_board_view.dart';
import 'timeline_view.dart';
import 'week_grid_view.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  Future<void> _openQuickCreate(
    BuildContext context,
    WidgetRef ref,
    List<Scope> scopes,
    Map<String, List<ScopeMember>> membersByScope,
    String currentUserId, {
    DateTime? initialDueLocal,
  }) async {
    final selectedFilter = ref.read(selectedScopeFilterProvider);
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QuickCreateTaskSheet(
        scopes: scopes,
        membersByScope: membersByScope,
        currentUserId: currentUserId,
        initialScopeId: selectedFilter == 'ALL' ? null : selectedFilter,
        initialDueLocal: initialDueLocal,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth.user?.userId ?? '';
    final dueSoonMinutes = auth.user?.preferences.dueSoonMinutes ?? 120;

    final scheduleAsync = ref.watch(myScheduleProvider);
    final scopesAsync = ref.watch(scopesProvider);
    final membersAsync = ref.watch(membersByScopeProvider);
    final mode = ref.watch(scheduleViewModeProvider);
    final scopeFilter = ref.watch(selectedScopeFilterProvider);
    final showCompleted = ref.watch(showCompletedBoardProvider);
    final hideWaiting = ref.watch(hideWaitingProvider);
    final inFlightIds = ref.watch(inFlightTaskActionsProvider);

    final scopes = scopesAsync.valueOrNull?.data ?? const <Scope>[];
    final scopesById = {for (final s in scopes) s.scopeId: s};
    final membersByScope =
        membersAsync.valueOrNull?.data ?? const <String, List<ScopeMember>>{};
    final membersMap = <String, ScopeMember>{
      for (final list in membersByScope.values)
        for (final m in list) m.userId: m,
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: scheduleAsync.hasValue &&
              !scheduleAsync.value!.isFromOfflineCache
          ? FloatingActionButton.extended(
              key: const ValueKey('quick-create-fab'),
              onPressed: () => _openQuickCreate(
                context,
                ref,
                scopes,
                membersByScope,
                currentUserId,
              ),
              icon: const Icon(Icons.add),
              label: const Text('快速创建'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async {
          invalidateWorkspaceData(ref);
          await ref.read(myScheduleProvider.future);
        },
        child: scheduleAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorRetryCard(
                message: formatFriendlyError(
                  err,
                  fallback: '加载排期失败，请稍后重试',
                ),
                onRetry: () => ref.invalidate(myScheduleProvider),
              ),
            ),
          ),
          data: (cached) {
            final schedule = cached.data;
            final isReadOnly = cached.isFromOfflineCache;
            final allTasksById = <String, TaskCard>{
              for (final t in schedule.scheduledTasks) t.taskId: t,
              for (final t in schedule.flexTasks) t.taskId: t,
            };

            final visibleTasks = schedule.scheduledTasks.where((t) {
              if (scopeFilter != 'ALL' && t.scopeId != scopeFilter) {
                return false;
              }
              if (hideWaiting && t.state == TaskState.waiting) return false;
              if (mode != ScheduleViewMode.board && t.state == TaskState.done) {
                return false;
              }
              if (t.state == TaskState.cancelledNotice) return false;
              return true;
            }).toList();

            final visibleFlex = schedule.flexTasks.where((t) {
              if (scopeFilter != 'ALL' && t.scopeId != scopeFilter) {
                return false;
              }
              if (hideWaiting && t.state == TaskState.waiting) return false;
              return t.state != TaskState.done &&
                  t.state != TaskState.cancelledNotice;
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
              children: [
                OnCueContentContainer(
                  maxWidth: mode == ScheduleViewMode.week ? 1280 : 980,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isReadOnly)
                        OfflineCacheBanner(
                          cachedAt: cached.cachedAt,
                          onRetry: () => invalidateWorkspaceData(ref),
                        ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SegmentedButton<ScheduleViewMode>(
                            key: const ValueKey('schedule-mode-switcher'),
                            segments: const [
                              ButtonSegment(
                                value: ScheduleViewMode.timeline,
                                label: Text('时间轴'),
                                icon: Icon(Icons.view_agenda_outlined, size: 16),
                              ),
                              ButtonSegment(
                                value: ScheduleViewMode.week,
                                label: Text('7日周视图'),
                                icon: Icon(
                                  Icons.calendar_view_week_outlined,
                                  size: 16,
                                ),
                              ),
                              ButtonSegment(
                                value: ScheduleViewMode.board,
                                label: Text('状态看板'),
                                icon: Icon(Icons.view_kanban_outlined, size: 16),
                              ),
                            ],
                            selected: {mode},
                            onSelectionChanged: (sel) =>
                                ref
                                        .read(scheduleViewModeProvider.notifier)
                                        .state =
                                    sel.first,
                          ),
                          FilterChip(
                            label: const Text('隐藏等待前置'),
                            selected: hideWaiting,
                            onSelected: (v) =>
                                ref.read(hideWaitingProvider.notifier).state =
                                    v,
                          ),
                        ],
                      ),
                      if (scopes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: const Text('全部工作区'),
                                  selected: scopeFilter == 'ALL',
                                  onSelected: (_) =>
                                      ref
                                              .read(
                                                selectedScopeFilterProvider
                                                    .notifier,
                                              )
                                              .state =
                                          'ALL',
                                ),
                              ),
                              ...scopes.map((s) {
                                final label = s.effectiveTier == 'PERSONAL'
                                    ? '个人空间'
                                    : s.name;
                                final accent = parseHexColor(
                                  s.accentColor,
                                  fallback: c.brand,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    avatar: CircleAvatar(
                                      radius: 4,
                                      backgroundColor: accent,
                                    ),
                                    label: Text(label),
                                    selected: scopeFilter == s.scopeId,
                                    onSelected: (_) =>
                                        ref
                                                .read(
                                                  selectedScopeFilterProvider
                                                      .notifier,
                                                )
                                                .state =
                                            s.scopeId,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      switch (mode) {
                        ScheduleViewMode.timeline => TimelineView(
                          tasks: visibleTasks,
                          flexTasks: visibleFlex,
                          allTasksById: allTasksById,
                          scopesById: scopesById,
                          membersMap: membersMap,
                          currentUserId: currentUserId,
                          isReadOnly: isReadOnly,
                          dueSoonMinutes: dueSoonMinutes,
                          inFlightTaskIds: inFlightIds,
                          onOpenTask: (tid) =>
                              GoRouter.maybeOf(context)?.push('/tasks/$tid'),
                          onAction: (task, action) =>
                              performTaskActionWithFeedback(
                                context: context,
                                ref: ref,
                                task: task,
                                action: action,
                              ),
                          onQuickCreate: () => _openQuickCreate(
                            context,
                            ref,
                            scopes,
                            membersByScope,
                            currentUserId,
                          ),
                        ),
                        ScheduleViewMode.week => WeekGridView(
                          tasks: visibleTasks,
                          scopesById: scopesById,
                          isReadOnly: isReadOnly,
                          onCreateAtSlot: (slotLocal) => _openQuickCreate(
                            context,
                            ref,
                            scopes,
                            membersByScope,
                            currentUserId,
                            initialDueLocal: slotLocal,
                          ),
                          onOpenTask: (tid) =>
                              GoRouter.maybeOf(context)?.push('/tasks/$tid'),
                        ),
                        ScheduleViewMode.board => StatusBoardView(
                          tasks: visibleTasks,
                          scopesById: scopesById,
                          membersMap: membersMap,
                          currentUserId: currentUserId,
                          showCompleted: showCompleted,
                          isReadOnly: isReadOnly,
                          inFlightTaskIds: inFlightIds,
                          onToggleShowCompleted: () =>
                              ref
                                      .read(showCompletedBoardProvider.notifier)
                                      .state =
                                  !showCompleted,
                          onOpenTask: (tid) =>
                              GoRouter.maybeOf(context)?.push('/tasks/$tid'),
                          onAction: (task, action) =>
                              performTaskActionWithFeedback(
                                context: context,
                                ref: ref,
                                task: task,
                                action: action,
                              ),
                        ),
                      },
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

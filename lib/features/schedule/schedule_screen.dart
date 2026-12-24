import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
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
    final l10n = context.l10n;
    final currentUserId = ref.watch(
      authControllerProvider.select((s) => s.user?.userId ?? ''),
    );
    final dueSoonMinutes = ref.watch(
      authControllerProvider.select(
        (s) => s.user?.preferences.dueSoonMinutes ?? 120,
      ),
    );

    final scheduleAsync = ref.watch(myScheduleProvider);
    final scopesAsync = ref.watch(scopesProvider);
    final membersAsync = ref.watch(membersByScopeProvider);
    final mode = ref.watch(scheduleViewModeProvider);
    final weekOffset = ref.watch(weekOffsetProvider);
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
      floatingActionButton:
          scheduleAsync.hasValue && !scheduleAsync.value!.isFromOfflineCache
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
              label: Text(l10n.schedQuickCreate),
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
                message: formatLocalizedError(
                  err,
                  l10n,
                  fallback: l10n.schedLoadFailed,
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
                      LayoutBuilder(
                        builder: (context, toolbarConstraints) {
                          final showShortcutHint =
                              toolbarConstraints.maxWidth >= 680;
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              OnCueSegmented<ScheduleViewMode>(
                                key: const ValueKey('schedule-mode-switcher'),
                                value: mode,
                                tone: OnCueSegmentedTone.ink,
                                options: [
                                  OnCueSegmentedOption(
                                    value: ScheduleViewMode.timeline,
                                    label: l10n.schedModeTimeline,
                                  ),
                                  OnCueSegmentedOption(
                                    value: ScheduleViewMode.week,
                                    label: l10n.schedModeWeek,
                                  ),
                                  OnCueSegmentedOption(
                                    value: ScheduleViewMode.board,
                                    label: l10n.schedModeBoard,
                                  ),
                                ],
                                onChanged: (next) => ref
                                    .read(scheduleViewModeProvider.notifier)
                                    .setMode(next),
                              ),
                              _ReadyOnlyToggleButton(
                                selected: hideWaiting,
                                label: l10n.schedHideWaiting,
                                showShortcutHint: showShortcutHint,
                                onTap: () => ref
                                    .read(hideWaitingProvider.notifier)
                                    .toggle(),
                              ),
                            ],
                          );
                        },
                      ),
                      if (scopes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: _ScopeFilterPill(
                                  label: l10n.commonAllWorkspaces,
                                  selected: scopeFilter == 'ALL',
                                  onTap: () => ref
                                      .read(
                                        selectedScopeFilterProvider.notifier,
                                      )
                                      .reset(),
                                ),
                              ),
                              ...scopes.map((s) {
                                final label = s.effectiveTier == 'PERSONAL'
                                    ? l10n.commonPersonalSpace
                                    : s.name;
                                final accent = parseHexColor(
                                  s.accentColor,
                                  fallback: c.brand,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: _ScopeFilterPill(
                                    label: label,
                                    dotColor: accent,
                                    selected: scopeFilter == s.scopeId,
                                    onTap: () => ref
                                        .read(
                                          selectedScopeFilterProvider.notifier,
                                        )
                                        .select(s.scopeId),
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
                          weekOffset: weekOffset,
                          onWeekOffsetChanged: (next) => ref
                              .read(weekOffsetProvider.notifier)
                              .setOffset(next),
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
                          onToggleShowCompleted: () => ref
                              .read(showCompletedBoardProvider.notifier)
                              .toggle(),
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

class _ReadyOnlyToggleButton extends StatelessWidget {
  const _ReadyOnlyToggleButton({
    required this.selected,
    required this.label,
    required this.showShortcutHint,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final bool showShortcutHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Material(
      color: selected ? c.brandSoft : c.surface,
      borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
      child: InkWell(
        borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
            border: Border.all(color: selected ? c.brandBorder : c.hair),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: selected ? c.brand : c.inkSec,
                ),
              ),
              if (showShortcutHint) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: c.canvas,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: c.hairStrong),
                  ),
                  child: Text(
                    'E',
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 10, color: c.inkMuted),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopeFilterPill extends StatelessWidget {
  const _ScopeFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? c.brand : c.ink;
    final activeFg = isDark ? c.canvas : c.surface;
    return Material(
      color: selected ? activeBg : c.surface,
      borderRadius: BorderRadius.circular(OnCueTokens.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(OnCueTokens.radiusPill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(OnCueTokens.radiusPill),
            border: Border.all(color: selected ? activeBg : c.hair),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: selected ? activeFg : dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: selected ? activeFg : c.inkSec,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

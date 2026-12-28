import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../ingest/ingest_dialog.dart';
import '../workspace/workspace_providers.dart';
import 'quick_create_task_sheet.dart';
import 'schedule_focus.dart';
import 'status_board_view.dart';
import 'task_time_menu.dart';
import 'timeline_view.dart';
import 'week_grid_view.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  Future<bool?> _openQuickCreate(
    BuildContext context,
    WidgetRef ref,
    List<Scope> scopes,
    Map<String, List<ScopeMember>> membersByScope,
    String currentUserId, {
    DateTime? initialDueLocal,
    String initialTitle = '',
    String? initialScopeId,
  }) async {
    final selectedFilter = ref.read(selectedScopeFilterProvider);
    return showQuickCreate(
      context,
      QuickCreateTaskSheet(
        withSuggestions: true,
        scopes: scopes,
        membersByScope: membersByScope,
        currentUserId: currentUserId,
        initialScopeId:
            initialScopeId ?? (selectedFilter == 'ALL' ? null : selectedFilter),
        initialDueLocal: initialDueLocal,
        initialTitle: initialTitle,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentUserId = ref.watch(
      authControllerProvider.select((s) => s.user?.userId ?? ''),
    );
    final dueSoonMinutes = ref.watch(
      authControllerProvider.select(
        (s) => s.user?.preferences.dueSoonMinutes ?? 120,
      ),
    );

    final team = ref.watch(teamSelectionProvider);
    final offline = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final scheduleAsync = ref.watch(displayedScheduleProvider);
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
    final members = {
      for (final entry in membersByScope.entries)
        entry.key: {for (final m in entry.value) m.userId: m},
    };

    Future<void> retry() async {
      if (offline) await ref.read(authControllerProvider.notifier).refresh();
      if (context.mounted) invalidateWorkspaceData(ref);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: () async {
          await retry();
          if (!context.mounted) return;
          if (team == null) {
            await ref.read(myScheduleProvider.future);
          } else {
            await ref.read(teamScheduleProvider(team.scopeId).future);
          }
        },
        child: scheduleAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ErrorRetryCard(
                    message: formatLocalizedError(
                      err,
                      l10n,
                      fallback: l10n.schedLoadFailed,
                    ),
                    onRetry: retry,
                  ),
                  if (team != null)
                    TextButton(
                      onPressed: ref
                          .read(selectedScopeFilterProvider.notifier)
                          .reset,
                      child: Text(l10n.schedBack),
                    ),
                ],
              ),
            ),
          ),
          data: (cached) {
            final schedule = cached.data;
            final isReadOnly = offline || cached.isFromOfflineCache;
            final allTasksById = <String, TaskCard>{
              for (final t in schedule.scheduledTasks) t.taskId: t,
              for (final t in schedule.flexTasks) t.taskId: t,
            };

            bool visible(TaskCard task) {
              if (scopeFilter != 'ALL' && task.scopeId != scopeFilter) {
                return false;
              }
              if (team?.memberId != null && team!.memberId != task.assigneeId) {
                return false;
              }
              if (hideWaiting && task.state != TaskState.ready) return false;
              if (task.state == TaskState.done &&
                  mode != ScheduleViewMode.board) {
                return false;
              }
              return task.state != TaskState.cancelledNotice;
            }

            final visibleTasks = schedule.scheduledTasks
                .where(visible)
                .toList();
            final visibleFlex = schedule.flexTasks.where(visible).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                OnCueContentContainer(
                  maxWidth:
                      mode == ScheduleViewMode.week ||
                          (OnCueTextStyles.isDesktop &&
                              mode == ScheduleViewMode.board)
                      ? 1280
                      : 980,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isReadOnly)
                        OfflineCacheBanner(
                          cachedAt: cached.cachedAt,
                          onRetry: retry,
                        ),
                      if (!isReadOnly)
                        _ScheduleComposer(
                          scopes: scopes,
                          scopeFilter: scopeFilter,
                          onCreate: (title, scopeId) => _openQuickCreate(
                            context,
                            ref,
                            scopes,
                            membersByScope,
                            currentUserId,
                            initialTitle: title,
                            initialScopeId: scopeId,
                          ),
                        ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 760;
                          return Wrap(
                            spacing: 10,
                            runSpacing: 6,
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
                                onChanged: ref
                                    .read(scheduleViewModeProvider.notifier)
                                    .setMode,
                              ),
                              if (scopes.isNotEmpty || team != null)
                                _ScopeMenus(
                                  scopes: scopes,
                                  team: team,
                                  members: members[team?.scopeId] ?? const {},
                                  tasks: allTasksById.values,
                                  inline:
                                      OnCueTextStyles.isDesktop &&
                                      constraints.maxWidth >= 680,
                                  scopeFilter: scopeFilter,
                                  offline: isReadOnly,
                                ),
                              if (mode == ScheduleViewMode.board)
                                FilterChip(
                                  label: Text(l10n.schedShowCompleted),
                                  selected: showCompleted,
                                  onSelected: (_) => ref
                                      .read(showCompletedBoardProvider.notifier)
                                      .toggle(),
                                ),
                              _ReadyOnlyToggleButton(
                                selected: hideWaiting,
                                label: l10n.schedHideWaiting,
                                showShortcutHint:
                                    wide && mode != ScheduleViewMode.board,
                                onTap: ref
                                    .read(hideWaitingProvider.notifier)
                                    .toggle,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      if (mode == ScheduleViewMode.week &&
                          visibleFlex.isNotEmpty) ...[
                        FlexibleBacklogDock(
                          tasks: visibleFlex,
                          showAssignee: team != null,
                          scopesById: scopesById,
                          membersByScope: members,
                          currentUserId: currentUserId,
                          isReadOnly: isReadOnly,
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
                        ),
                        const SizedBox(height: 12),
                      ],
                      switch (mode) {
                        ScheduleViewMode.timeline => TimelineView(
                          showAssignee: team != null,
                          tasks: visibleTasks,
                          flexTasks: visibleFlex,
                          allTasksById: allTasksById,
                          scopesById: scopesById,
                          membersByScope: members,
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
                          inFlight: inFlightIds,
                          onPreview: (task, start, duration) async {
                            final api = ref.read(apiClientProvider);
                            if (api == null ||
                                ref
                                    .read(authControllerProvider)
                                    .isOfflineSession) {
                              return null;
                            }
                            return api.ripplePreview(
                              task.taskId,
                              proposedDueAt: start,
                              proposedDurationMinutes: duration,
                            );
                          },
                          onReschedule: (task, start, duration) =>
                              rescheduleTask(context, task, start, duration),
                          membersByScope: members,
                          showAssignee: team != null,
                          currentUserId: currentUserId,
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
                          tasks: {
                            for (final t in [...visibleTasks, ...visibleFlex])
                              t.taskId: t,
                          }.values.toList(),
                          showAssignee: team != null,
                          scopesById: scopesById,
                          membersByScope: members,
                          currentUserId: currentUserId,
                          showCompleted: showCompleted,
                          isReadOnly: isReadOnly,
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
                  fontWeight: OnCueTextStyles.labelWeight,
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

class _ScopeMenus extends ConsumerWidget {
  const _ScopeMenus({
    required this.scopes,
    required this.scopeFilter,
    required this.team,
    required this.members,
    required this.tasks,
    required this.inline,
    required this.offline,
  });
  final List<Scope> scopes;
  final String scopeFilter;
  final TeamSelection? team;
  final Map<String, ScopeMember> members;
  final Iterable<TaskCard> tasks;
  final bool inline;
  final bool offline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.read(selectedScopeFilterProvider.notifier);
    final active = team;
    final labels = {for (final s in scopes) s.scopeId: s.localizedLabel(l10n)};
    final teams = scopes.where(
      (s) =>
          !s.scopeId.startsWith('personal/') && s.effectiveTier != 'PERSONAL',
    );
    final counts = <String, int>{};
    if (inline && active != null) {
      for (final task in tasks) {
        if (task.scopeId != active.scopeId ||
            task.state == TaskState.done ||
            task.state == TaskState.cancelledNotice) {
          continue;
        }
        counts.update(task.assigneeId, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final owners = {
      'ALL': l10n.schedAllMembers,
      'UNASSIGNED': l10n.commonUnassigned,
      for (final m in members.values)
        m.userId: inline && m.status == MemberStatus.shadow
            ? '${m.displayName} · ${l10n.schedUnclaimed}'
            : m.displayName,
    };
    if (inline) {
      for (final entry in counts.entries) {
        if (owners.containsKey(entry.key)) {
          owners[entry.key] = '${owners[entry.key]} (${entry.value})';
        }
      }
    }
    Widget menu(
      String tooltip,
      IconData icon,
      Map<String, String> choices,
      ValueChanged<String> onSelected, {
      String? selected,
    }) {
      return PopupMenuButton<String>(
        tooltip: tooltip,
        initialValue: selected,
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final item in choices.entries)
            PopupMenuItem(
              value: item.key,
              child: Text(
                item.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: context.oncueColors.brand),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  choices[selected] ?? tooltip,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: OnCueTextStyles.emphasisWeight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.expand_more, size: 16),
            ],
          ),
        ),
      );
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        if (inline && active == null)
          _InlineFilters(
            choices: {'ALL': l10n.commonAllWorkspaces, ...labels},
            selected: scopeFilter,
            moreLabel: l10n.schedMoreScopes,
            onSelected: filter.select,
          )
        else if (active == null)
          menu(
            l10n.schedMoreScopes,
            Icons.filter_alt_outlined,
            {'ALL': l10n.commonAllWorkspaces, ...labels},
            filter.select,
            selected: scopeFilter,
          )
        else
          IconButton(
            tooltip: l10n.schedBack,
            onPressed: filter.reset,
            icon: const Icon(Icons.arrow_back, size: 18),
          ),
        if (!offline && teams.isNotEmpty)
          menu(
            l10n.schedTeam,
            Icons.groups_outlined,
            {for (final s in teams) s.scopeId: s.name},
            filter.openTeam,
            selected: active?.scopeId,
          ),
        if (inline && active != null)
          _InlineFilters(
            choices: owners,
            selected: active.memberId ?? 'ALL',
            moreLabel: l10n.schedMoreMembers,
            onSelected: (id) => filter.openTeam(
              active.scopeId,
              memberId: id == 'ALL' ? null : id,
            ),
          )
        else if (active != null)
          menu(
            l10n.schedAllMembers,
            Icons.person_outline,
            owners,
            (id) => filter.openTeam(
              active.scopeId,
              memberId: id == 'ALL' ? null : id,
            ),
            selected: active.memberId ?? 'ALL',
          ),
      ],
    );
  }
}

class _InlineFilters extends StatelessWidget {
  const _InlineFilters({
    required this.choices,
    required this.selected,
    required this.moreLabel,
    required this.onSelected,
  });

  final Map<String, String> choices;
  final String selected;
  final String moreLabel;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final ids = choices.keys.toList();
    // Keep "All" and the current selection visible even in large teams.
    final limit = ids.length > 7 ? 6 : ids.length;
    if (ids.indexOf(selected) >= limit) {
      ids.remove(selected);
      ids.insert(1, selected);
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final id in ids.take(limit))
          Semantics(
            selected: selected == id,
            button: true,
            child: Tooltip(
              message: choices[id]!,
              child: Material(
                color: selected == id ? c.ink : c.surface,
                shape: StadiumBorder(
                  side: BorderSide(color: selected == id ? c.ink : c.hair),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => onSelected(id),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      choices[id]!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: selected == id
                            ? OnCueTextStyles.emphasisWeight
                            : OnCueTextStyles.labelWeight,
                        color: selected == id ? c.surface : c.inkSec,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (ids.length > limit)
          PopupMenuButton<String>(
            tooltip: moreLabel,
            onSelected: onSelected,
            itemBuilder: (_) => [
              for (final id in ids.skip(limit))
                PopupMenuItem(value: id, child: Text(choices[id]!)),
            ],
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '+${ids.length - limit}',
                    style: OnCueTextStyles.bodyMuted(c),
                  ),
                  Icon(Icons.expand_more, size: 14, color: c.inkMuted),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ScheduleComposer extends StatefulWidget {
  const _ScheduleComposer({
    required this.onCreate,
    required this.scopes,
    required this.scopeFilter,
  });
  final List<Scope> scopes;
  final String scopeFilter;
  final Future<bool?> Function(String, String?) onCreate;
  @override
  State<_ScheduleComposer> createState() => _ScheduleComposerState();
}

class _ScheduleComposerState extends State<_ScheduleComposer> {
  final _title = TextEditingController();
  final _draftFocus = ComposerFocusNode();
  String? _draftScopeId;

  @override
  void didUpdateWidget(_ScheduleComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scopeFilter != widget.scopeFilter ||
        !widget.scopes.any((s) => s.scopeId == _draftScopeId)) {
      _draftScopeId = null;
    }
  }

  @override
  void dispose() {
    _draftFocus.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _ingest(String? scopeId) async {
    final ok = await showIngestDialog(
      context,
      widget.scopes,
      scopeId,
      _title.text.trim(),
    );
    if (mounted && ok == true) {
      _title.clear();
      setState(() => _draftScopeId = null);
    }
  }

  Future<void> _open(String? scopeId) async {
    final created = await widget.onCreate(_title.text.trim(), scopeId);
    if (mounted && created == true) {
      _title.clear();
      setState(() => _draftScopeId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final desktop = OnCueTextStyles.isDesktop;
    final controlHeight = desktop ? 40.0 : 48.0;
    final target = desktop
        ? widget.scopes
                  .where(
                    (s) => s.scopeId == (_draftScopeId ?? widget.scopeFilter),
                  )
                  .firstOrNull ??
              widget.scopes.firstOrNull
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: controlHeight,
              child: TextField(
                key: const ValueKey('schedule-draft-title'),
                controller: _title,
                focusNode: _draftFocus,
                textInputAction: TextInputAction.next,
                textAlignVertical: TextAlignVertical.center,
                onSubmitted: (text) =>
                    widget.scopes.isNotEmpty &&
                        RegExp(
                          r'^/(plan|规划|batch|批量|notes|纪要|private|私事|assign|安排)(?=\s|$)',
                          caseSensitive: false,
                        ).hasMatch(text.trim())
                    ? _ingest(target?.scopeId)
                    : _open(target?.scopeId),
                decoration: InputDecoration(
                  hintText: l10n.schedDraftHint,
                  hintMaxLines: 1,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: desktop ? 10 : 12,
                    vertical: 0,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minWidth: desktop ? 36 : 44,
                    minHeight: controlHeight,
                  ),
                  suffixIconConstraints: BoxConstraints(
                    minHeight: controlHeight,
                  ),
                  suffixIcon:
                      target == null || MediaQuery.sizeOf(context).width < 980
                      ? null
                      : PopupMenuButton<String>(
                          key: const ValueKey('schedule-draft-scope'),
                          tooltip: l10n.qcTargetWorkspace,
                          initialValue: target.scopeId,
                          onSelected: (value) =>
                              setState(() => _draftScopeId = value),
                          itemBuilder: (_) => [
                            for (final scope in widget.scopes)
                              PopupMenuItem(
                                value: scope.scopeId,
                                child: Text(scope.localizedLabel(l10n)),
                              ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: parseHexColor(target.accentColor),
                                ),
                                const SizedBox(width: 6),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 120,
                                  ),
                                  child: Text(
                                    target.localizedLabel(l10n),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: context.oncueColors.inkSec,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.expand_more, size: 16),
                              ],
                            ),
                          ),
                        ),
                  prefixIcon: Icon(
                    Icons.edit_calendar_outlined,
                    size: desktop ? 16 : 18,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (widget.scopes.isNotEmpty) ...[
            if (desktop && MediaQuery.sizeOf(context).width >= 1050)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, controlHeight),
                  fixedSize: Size.fromHeight(controlHeight),
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                key: const ValueKey('ingest-open'),
                onPressed: () => _ingest(target?.scopeId),
                icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                label: Text(l10n.ingestTitle),
              )
            else
              IconButton(
                style: IconButton.styleFrom(
                  minimumSize: Size.square(controlHeight),
                  fixedSize: Size.square(controlHeight),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                key: const ValueKey('ingest-open'),
                onPressed: () => _ingest(target?.scopeId),
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                tooltip: l10n.ingestTitle,
              ),
            const SizedBox(width: 6),
          ],
          if (MediaQuery.sizeOf(context).width < 720)
            IconButton.filled(
              style: IconButton.styleFrom(
                minimumSize: Size.square(controlHeight),
                fixedSize: Size.square(controlHeight),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              key: const ValueKey('quick-create-fab'),
              onPressed: () => _open(target?.scopeId),
              tooltip: l10n.schedQuickCreate,
              icon: const Icon(Icons.add),
            )
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: Size(0, controlHeight),
                fixedSize: Size.fromHeight(controlHeight),
                visualDensity: VisualDensity.standard,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              key: const ValueKey('quick-create-fab'),
              onPressed: () => _open(target?.scopeId),
              icon: Icon(Icons.add, size: desktop ? 16 : 18),
              label: Text(l10n.schedQuickCreate),
            ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import 'overdue_actions.dart';
import 'schedule_focus.dart';
import 'schedule_people.dart';
import 'task_time_menu.dart';
import 'timeline_task_card.dart';

class TimelineView extends StatefulWidget {
  const TimelineView({
    super.key,
    this.showAssignee = false,
    required this.tasks,
    required this.flexTasks,
    required this.allTasksById,
    required this.scopesById,
    required this.membersByScope,
    required this.currentUserId,
    required this.isReadOnly,
    required this.dueSoonMinutes,
    required this.onOpenTask,
    required this.onAction,
    required this.onQuickCreate,
    this.onQuickCreateForDay,
    this.inFlightTaskIds = const <String>{},
  });

  final bool showAssignee;
  final List<TaskCard> tasks;
  final List<TaskCard> flexTasks;
  final Map<String, TaskCard> allTasksById;
  final Map<String, Scope> scopesById;
  final Map<String, Map<String, ScopeMember>> membersByScope;
  final String currentUserId;
  final bool isReadOnly;
  final int dueSoonMinutes;
  final void Function(String taskId) onOpenTask;
  final Future<void> Function(TaskCard task, TaskAction action) onAction;
  final VoidCallback onQuickCreate;
  final void Function(DateTime dayLocal)? onQuickCreateForDay;
  final Set<String> inFlightTaskIds;

  @override
  State<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<TimelineView> {
  Timer? _minuteTimer;
  final GlobalKey _todayHeaderKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _minuteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final now = DateTime.now();
    final todayKey = toLocalDateKey(now);
    final carryovers = widget.tasks
        .where(
          (t) =>
              t.timeMode == TimeMode.exact &&
              t.dueAt != null &&
              t.state != TaskState.done &&
              t.state != TaskState.cancelledNotice &&
              toLocalDateKey(t.dueAt!.toLocal()).compareTo(todayKey) < 0 &&
              projectTaskToDaySegments(t).any(
                (s) => s.dayKey == todayKey && s.continuesBefore,
              ),
        )
        .toList()
      ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
    final rawGroups = groupTasksByDay(widget.tasks);
    final groups = <DayTaskGroup>[...rawGroups];
    if (carryovers.isNotEmpty && !groups.any((g) => g.dayKey == todayKey)) {
      final insertIdx = groups.indexWhere(
        (g) => g.dayKey == 'TBD' || g.dayKey.compareTo(todayKey) > 0,
      );
      final todayGroup = DayTaskGroup(dayKey: todayKey, items: const []);
      if (insertIdx < 0) {
        groups.add(todayGroup);
      } else {
        groups.insert(insertIdx, todayGroup);
      }
    }
    final overdue =
        widget.tasks
            .where(
              (task) =>
                  !widget.isReadOnly &&
                  widget.currentUserId.isNotEmpty &&
                  task.rigidity != Rigidity.hardLock &&
                  (task.assigneeId == widget.currentUserId ||
                      task.scopeId == 'personal/${widget.currentUserId}' ||
                      widget
                              .membersByScope[task.scopeId]?[task.assigneeId]
                              ?.status ==
                          MemberStatus.shadow) &&
                  getTaskTimingStatus(task, now, l10n: l10n)?.kind ==
                      TaskTimingKind.overdue,
            )
            .toList()
          ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));

    final hasToday = groups.any((g) => g.dayKey == todayKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasToday)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ActionChip(
                key: const ValueKey('timeline-jump-today'),
                visualDensity: VisualDensity.compact,
                avatar: Icon(Icons.today, size: 14, color: c.brand),
                label: Text(
                  l10n.schedJumpToday,
                  style: TextStyle(fontSize: 11, color: c.brand),
                ),
                onPressed: () {
                  final targetCtx = _todayHeaderKey.currentContext;
                  if (targetCtx != null) {
                    Scrollable.ensureVisible(
                      targetCtx,
                      duration: const Duration(milliseconds: 220),
                      alignment: 0.05,
                    );
                  }
                },
              ),
            ),
          ),
        if (widget.flexTasks.isNotEmpty) ...[
          FlexibleBacklogDock(
            tasks: widget.flexTasks,
            showAssignee: widget.showAssignee,
            scopesById: widget.scopesById,
            membersByScope: widget.membersByScope,
            currentUserId: widget.currentUserId,
            isReadOnly: widget.isReadOnly,
            onOpenTask: widget.onOpenTask,
            onAction: widget.onAction,
            inFlightTaskIds: widget.inFlightTaskIds,
          ),
          const SizedBox(height: 16),
        ],
        if (overdue.isNotEmpty)
          OverdueActions(
            tasks: overdue,
            busy: overdue.any((t) => widget.inFlightTaskIds.contains(t.taskId)),
          ),
        if (groups.isEmpty && carryovers.isEmpty)
          EmptyStateCard(
            icon: Icons.calendar_today_outlined,
            title: l10n.schedEmptyTitle,
            subtitle: l10n.schedEmptySubtitle,
            action: widget.isReadOnly
                ? null
                : FilledButton.icon(
                    onPressed: widget.onQuickCreate,
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(l10n.schedQuickCreate),
                  ),
          )
        else
          ...groups.map((grp) {
            final heading = formatDayHeading(
              grp.dayKey,
              now: now,
              locale: locale,
              l10n: l10n,
            );
            final groupCarryovers =
                heading.isToday ? carryovers : const <TaskCard>[];
            final nowSplitIdx = heading.isToday
                ? grp.items.indexWhere((t) {
                    if (t.dueAt == null || t.timeMode == TimeMode.tbd) {
                      return true;
                    }
                    return t.dueAt!.toLocal().isAfter(now);
                  })
                : -99;

            final entries =
                <({bool isNow, bool isCarryover, TaskCard? task})>[
                  for (final ct in groupCarryovers)
                    (isNow: false, isCarryover: true, task: ct),
                ];
            for (var i = 0; i < grp.items.length; i++) {
              if (heading.isToday && nowSplitIdx == i) {
                entries.add((isNow: true, isCarryover: false, task: null));
              }
              entries.add((
                isNow: false,
                isCarryover: false,
                task: grp.items[i],
              ));
            }
            if (heading.isToday && nowSplitIdx == -1) {
              entries.add((isNow: true, isCarryover: false, task: null));
            }

            DateTime? parsedDay;
            if (grp.dayKey != 'TBD') {
              final parts = grp.dayKey.split('-');
              if (parts.length == 3) {
                parsedDay = DateTime.tryParse(
                  '${parts[0]}-${parts[1]}-${parts[2]}',
                );
              }
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    key: heading.isToday ? _todayHeaderKey : null,
                    padding: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.hair)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  heading.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: OnCueTextStyles.isDesktop
                                        ? 12
                                        : 13,
                                    fontWeight: OnCueTextStyles.headingWeight,
                                    color: heading.isToday ? c.brand : c.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.commonCountItems(
                                  grp.items.length + groupCarryovers.length,
                                ),
                                style: OnCueTextStyles.monoNum(
                                  TextStyle(fontSize: 11, color: c.inkMuted),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!widget.isReadOnly &&
                            parsedDay != null &&
                            widget.onQuickCreateForDay != null)
                          IconButton(
                            key: ValueKey('timeline-add-${grp.dayKey}'),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.schedAddOnDay(heading.title),
                            icon: Icon(Icons.add, size: 16, color: c.inkMuted),
                            onPressed: () =>
                                widget.onQuickCreateForDay!(parsedDay!),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...entries.map((entry) {
                    if (entry.isNow) {
                      return _NowCueNeedle(now: now);
                    }
                    final t = entry.task!;
                    return TimelineTaskCard(
                      key: entry.isCarryover
                          ? ValueKey('carryover-${t.taskId}-$todayKey')
                          : ValueKey('task-${t.taskId}'),
                      isOvernightContinuation: entry.isCarryover,
                      task: t,
                      showAssignee: widget.showAssignee,
                      scope: widget.scopesById[t.scopeId],
                      allTasksById: widget.allTasksById,
                      membersMap: widget.membersByScope[t.scopeId] ?? const {},
                      currentUserId: widget.currentUserId,
                      isReadOnly: widget.isReadOnly,
                      dueSoonMinutes: widget.dueSoonMinutes,
                      now: now,
                      busy: widget.inFlightTaskIds.contains(t.taskId),
                      onTap: () => widget.onOpenTask(t.taskId),
                      onAction: (action) => widget.onAction(t, action),
                    );
                  }),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _NowCueNeedle extends StatelessWidget {
  const _NowCueNeedle({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final stamp = formatMinutesOfDay(now.hour * 60 + now.minute);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          OnCueBadge(
            label: context.l10n.dateNowStamp(stamp),
            color: c.brand,
            backgroundColor: c.brandSoft,
            borderColor: c.brandBorder,
            mono: true,
            fontSize: 10,
            borderRadius: OnCueTokens.radiusPill,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    c.brand.withValues(alpha: 0.75),
                    c.brand.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FlexibleBacklogDock extends StatefulWidget {
  const FlexibleBacklogDock({
    super.key,
    this.showAssignee = false,
    required this.tasks,
    required this.scopesById,
    required this.membersByScope,
    required this.currentUserId,
    required this.isReadOnly,
    required this.onOpenTask,
    required this.onAction,
    this.inFlightTaskIds = const <String>{},
  });

  final bool showAssignee;
  final List<TaskCard> tasks;
  final Map<String, Scope> scopesById;
  final Map<String, Map<String, ScopeMember>> membersByScope;
  final String currentUserId;
  final bool isReadOnly;
  final void Function(String taskId) onOpenTask;
  final Future<void> Function(TaskCard task, TaskAction action) onAction;
  final Set<String> inFlightTaskIds;

  @override
  State<FlexibleBacklogDock> createState() => _FlexibleBacklogDockState();
}

class _FlexibleBacklogDockState extends State<FlexibleBacklogDock> {
  bool expanded = true;
  void onToggleExpanded() => setState(() => expanded = !expanded);

  @override
  Widget build(BuildContext context) {
    final FlexibleBacklogDock(
      :tasks,
      :showAssignee,
      :scopesById,
      :membersByScope,
      :currentUserId,
      :isReadOnly,
      :onOpenTask,
      :onAction,
      :inFlightTaskIds,
    ) = widget;
    final c = context.oncueColors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(OnCueTokens.spaceMd),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(OnCueTokens.radiusLg),
        border: Border.all(color: c.hairStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: c.brandSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.layers_outlined,
                          size: 14,
                          color: c.brand,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.schedFlexDockTitle,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: OnCueTextStyles.headingWeight,
                            color: c.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OnCueBadge(
                        label: l10n.commonCountItems(tasks.length),
                        color: c.brand,
                        backgroundColor: c.brandSoft,
                        borderColor: c.brandBorder,
                        mono: true,
                        fontSize: 10,
                        borderRadius: OnCueTokens.radiusPill,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: c.inkMuted,
                ),
              ],
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            ...tasks.map((t) {
              final sc = scopesById[t.scopeId];
              final accent = parseHexColor(sc?.accentColor, fallback: c.brand);
              final members =
                  membersByScope[t.scopeId] ?? const <String, ScopeMember>{};
              final acceptOk = canAcceptTask(t, currentUserId, members);
              final people = schedulePeopleLabel(
                t,
                members,
                l10n,
                currentUserId: currentUserId,
                showAssignee: showAssignee,
              );
              final desktop = OnCueTextStyles.isDesktop;
              final details = [
                if (sc != null) sc.localizedLabel(l10n),
                ?people,
                if (t.rigidity == Rigidity.hardLock) l10n.rigidityLocked,
              ].join(' · ');
              final busy = inFlightTaskIds.contains(t.taskId);
              return ScheduleFocus(
                task: t,
                onOpen: () => onOpenTask(t.taskId),
                child: InkWell(
                  onTap: () => onOpenTask(t.taskId),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: desktop
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.title,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight:
                                            OnCueTextStyles.emphasisWeight,
                                        color: c.ink,
                                      ),
                                    ),
                                    if (details.isNotEmpty)
                                      Text(
                                        details,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: c.inkMuted,
                                        ),
                                      ),
                                  ],
                                )
                              : Text(
                                  people != null
                                      ? '${t.title} · $people'
                                      : t.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: OnCueTextStyles.labelWeight,
                                    color: c.ink,
                                  ),
                                ),
                        ),
                        if (t.flexWindowEnd != null) ...[
                          const SizedBox(width: 6),
                          OnCueBadge(
                            label: l10n.schedFlexWindowBefore(
                              formatShortDateTime(
                                t.flexWindowEnd,
                                locale: context.appLocale,
                                l10n: l10n,
                              ),
                            ),
                            color: c.warn,
                            backgroundColor: c.warnSoft,
                            fontSize: 10,
                            borderRadius: 5,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        Text(
                          l10n.commonMinutesShort(t.durationMinutes),
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                        ),
                        if (!isReadOnly &&
                            t.rigidity != Rigidity.hardLock &&
                            (t.assigneeId == currentUserId ||
                                t.scopeId.startsWith('personal/') ||
                                members[t.assigneeId]?.status ==
                                    MemberStatus.shadow))
                          TaskTimeMenu(
                            task: t,
                            busy: busy,
                            inline: MediaQuery.sizeOf(context).width >= 1040,
                          ),
                        if (!isReadOnly && acceptOk) ...[
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: busy
                                ? null
                                : () => onAction(t, TaskAction.accept),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 30),
                              visualDensity: VisualDensity.standard,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.schedAccept,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ] else if (!isReadOnly &&
                            t.state == TaskState.ready) ...[
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => onAction(t, TaskAction.complete),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 30),
                              visualDensity: VisualDensity.standard,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.schedComplete,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

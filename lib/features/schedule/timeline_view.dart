import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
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
    required this.membersMap,
    required this.currentUserId,
    required this.isReadOnly,
    required this.dueSoonMinutes,
    required this.onOpenTask,
    required this.onAction,
    required this.onQuickCreate,
    this.inFlightTaskIds = const <String>{},
  });

  final bool showAssignee;
  final List<TaskCard> tasks;
  final List<TaskCard> flexTasks;
  final Map<String, TaskCard> allTasksById;
  final Map<String, Scope> scopesById;
  final Map<String, ScopeMember> membersMap;
  final String currentUserId;
  final bool isReadOnly;
  final int dueSoonMinutes;
  final void Function(String taskId) onOpenTask;
  final Future<void> Function(TaskCard task, TaskAction action) onAction;
  final VoidCallback onQuickCreate;
  final Set<String> inFlightTaskIds;

  @override
  State<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<TimelineView> {
  bool _flexExpanded = true;
  Timer? _minuteTimer;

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
    final groups = groupTasksByDay(widget.tasks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.flexTasks.isNotEmpty) ...[
          _FlexibleBacklogDock(
            tasks: widget.flexTasks,
            showAssignee: widget.showAssignee,
            scopesById: widget.scopesById,
            membersMap: widget.membersMap,
            currentUserId: widget.currentUserId,
            isReadOnly: widget.isReadOnly,
            expanded: _flexExpanded,
            onToggleExpanded: () =>
                setState(() => _flexExpanded = !_flexExpanded),
            onOpenTask: widget.onOpenTask,
            onAction: widget.onAction,
            inFlightTaskIds: widget.inFlightTaskIds,
          ),
          const SizedBox(height: 16),
        ],
        if (groups.isEmpty)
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
            final nowSplitIdx = heading.isToday
                ? grp.items.indexWhere((t) {
                    if (t.dueAt == null || t.timeMode == TimeMode.tbd) {
                      return true;
                    }
                    return t.dueAt!.toLocal().isAfter(now);
                  })
                : -99;

            final entries = <({bool isNow, TaskCard? task})>[];
            for (var i = 0; i < grp.items.length; i++) {
              if (heading.isToday && nowSplitIdx == i) {
                entries.add((isNow: true, task: null));
              }
              entries.add((isNow: false, task: grp.items[i]));
            }
            if (heading.isToday && nowSplitIdx == -1) {
              entries.add((isNow: true, task: null));
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.hair)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          heading.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: heading.isToday ? c.brand : c.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.commonCountItems(grp.items.length),
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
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
                      task: t,
                      showAssignee: widget.showAssignee,
                      scope: widget.scopesById[t.scopeId],
                      allTasksById: widget.allTasksById,
                      membersMap: widget.membersMap,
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

class _FlexibleBacklogDock extends StatelessWidget {
  const _FlexibleBacklogDock({
    this.showAssignee = false,
    required this.tasks,
    required this.scopesById,
    required this.membersMap,
    required this.currentUserId,
    required this.isReadOnly,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onOpenTask,
    required this.onAction,
    this.inFlightTaskIds = const <String>{},
  });

  final bool showAssignee;
  final List<TaskCard> tasks;
  final Map<String, Scope> scopesById;
  final Map<String, ScopeMember> membersMap;
  final String currentUserId;
  final bool isReadOnly;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final void Function(String taskId) onOpenTask;
  final Future<void> Function(TaskCard task, TaskAction action) onAction;
  final Set<String> inFlightTaskIds;

  @override
  Widget build(BuildContext context) {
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
                            fontWeight: FontWeight.w700,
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
              final acceptOk = canAcceptTask(t, currentUserId, membersMap);
              final busy = inFlightTaskIds.contains(t.taskId);
              return InkWell(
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
                        child: Text(
                          showAssignee
                              ? '${t.title} · ${taskOwnerLabel(t, membersMap, l10n)}'
                              : t.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: c.ink,
                          ),
                        ),
                      ),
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
                              t.scopeId.startsWith('personal/')))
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
                      ] else if (!isReadOnly && t.state == TaskState.ready) ...[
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
              );
            }),
          ],
        ],
      ),
    );
  }
}

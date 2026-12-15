import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/shared_widgets.dart';

class TimelineView extends StatefulWidget {
  const TimelineView({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final now = DateTime.now();
    final groups = groupTasksByDay(widget.tasks);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.flexTasks.isNotEmpty) ...[
          _FlexibleBacklogDock(
            tasks: widget.flexTasks,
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
            title: '当前筛选条件下暂无排期',
            subtitle: '点击下方按钮即可快速创建日程',
            action: widget.isReadOnly
                ? null
                : FilledButton.icon(
                    onPressed: widget.onQuickCreate,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('快速创建日程'),
                  ),
          )
        else
          ...groups.map((grp) {
            final heading = formatDayHeading(grp.dayKey, now: now);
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
                          '${grp.items.length} 项',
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _TaskCardTile(
                        task: t,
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
                      ),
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
    final stamp =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: c.brandSoft,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: c.brandBorder),
            ),
            child: Text(
              '此刻 $stamp',
              style: OnCueTextStyles.monoNum(
                TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: c.brand,
                ),
              ),
            ),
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hairStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.layers_outlined, size: 14, color: c.brand),
                ),
                const SizedBox(width: 8),
                Text(
                  '本周弹性任务',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: c.brandBorder),
                  ),
                  child: Text(
                    '${tasks.length} 项',
                    style: OnCueTextStyles.monoNum(
                      TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: c.brand,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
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
                  padding: const EdgeInsets.symmetric(vertical: 8),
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
                          t.title,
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
                        '${t.durationMinutes} 分钟',
                        style: OnCueTextStyles.monoNum(
                          TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                      ),
                      if (!isReadOnly && acceptOk) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed:
                              busy ? null : () => onAction(t, TaskAction.accept),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text('接受', style: TextStyle(fontSize: 11)),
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
                            minimumSize: Size.zero,
                          ),
                          child: const Text('完成', style: TextStyle(fontSize: 11)),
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

class _TaskCardTile extends StatelessWidget {
  const _TaskCardTile({
    required this.task,
    required this.scope,
    required this.allTasksById,
    required this.membersMap,
    required this.currentUserId,
    required this.isReadOnly,
    required this.dueSoonMinutes,
    required this.now,
    this.busy = false,
    required this.onTap,
    required this.onAction,
  });

  final TaskCard task;
  final Scope? scope;
  final Map<String, TaskCard> allTasksById;
  final Map<String, ScopeMember> membersMap;
  final String currentUserId;
  final bool isReadOnly;
  final int dueSoonMinutes;
  final DateTime now;
  final bool busy;
  final VoidCallback onTap;
  final Future<void> Function(TaskAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final stateMeta = TaskStateMeta.of(task.state, c);
    final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
    final isPersonal = task.scopeId.startsWith('personal/');
    final scopeLabel = isPersonal ? '个人空间' : (scope?.name ?? task.scopeId);
    final timing = getTaskTimingStatus(
      task,
      now,
      dueSoonMinutes: dueSoonMinutes,
    );
    final canToggleLock =
        !isReadOnly && (task.assigneeId == currentUserId || isPersonal);
    final canAccept = canAcceptTask(task, currentUserId, membersMap);
    final hasPendingFactAck = task.linkedFacts.any(
      (f) => f.semanticChangePending,
    );

    return Material(
      color: task.state == TaskState.waiting ? c.surfaceSubtle : c.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: timing?.kind == TaskTimingKind.inProgress
                  ? c.ready.withValues(alpha: 0.45)
                  : c.hair,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              formatTimeRange(
                                task.dueAt,
                                task.durationMinutes,
                                task.timeMode,
                              ),
                              style: OnCueTextStyles.monoNum(
                                TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: c.inkSec,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: stateMeta.badgeBackground,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                stateMeta.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: stateMeta.color,
                                ),
                              ),
                            ),
                            if (timing != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: timing.kind == TaskTimingKind.inProgress
                                      ? c.readySoft
                                      : timing.kind == TaskTimingKind.overdue
                                      ? c.warnSoft
                                      : c.dangerSoft,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  timing.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: timing.kind ==
                                            TaskTimingKind.inProgress
                                        ? c.ready
                                        : timing.kind == TaskTimingKind.overdue
                                        ? c.warn
                                        : c.danger,
                                  ),
                                ),
                              ),
                            ],
                            const Spacer(),
                            Text(
                              scopeLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                            if (canToggleLock) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                tooltip: task.rigidity == Rigidity.hardLock
                                    ? '已锁定时间（点击解锁）'
                                    : '锁定时间',
                                onPressed: busy
                                    ? null
                                    : () =>
                                        onAction(TaskAction.toggleRigidity),
                                icon: Icon(
                                  task.rigidity == Rigidity.hardLock
                                      ? Icons.lock
                                      : Icons.lock_open_outlined,
                                  size: 14,
                                  color: task.rigidity == Rigidity.hardLock
                                      ? c.ink
                                      : c.inkFaint,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.ink,
                                  decoration: task.state == TaskState.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            if (!isReadOnly &&
                                task.state == TaskState.pendingConfirm &&
                                canAccept)
                              FilledButton(
                                onPressed: busy
                                    ? null
                                    : () => onAction(TaskAction.accept),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                child: const Text(
                                  '接受',
                                  style: TextStyle(fontSize: 12),
                                ),
                              )
                            else if (!isReadOnly &&
                                task.state == TaskState.ready)
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => onAction(TaskAction.complete),
                                icon: Icon(
                                  Icons.check,
                                  size: 14,
                                  color: c.ready,
                                ),
                                label: const Text(
                                  '完成',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                              )
                            else if (!isReadOnly &&
                                task.state == TaskState.cancelledNotice)
                              FilledButton(
                                onPressed: busy
                                    ? null
                                    : () => onAction(TaskAction.ackCancel),
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.danger,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                child: const Text(
                                  '知晓并移出',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                          ],
                        ),
                        if (task.checklist.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: task.checklist
                                .map(
                                  (step) => Text(
                                    '• $step',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.inkSec,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        if (task.deliverable != null ||
                            hasPendingFactAck ||
                            task.missingSlots.isNotEmpty ||
                            task.upstreamCancelled) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (task.deliverable != null &&
                                  task.deliverable!.isNotEmpty)
                                _CardMetaChip(
                                  icon: Icons.description_outlined,
                                  label: '交付：${task.deliverable}',
                                  color: c.inkSec,
                                  background: c.surfaceSubtle,
                                ),
                              if (hasPendingFactAck)
                                _CardMetaChip(
                                  icon: Icons.warning_amber_rounded,
                                  label: '资料说明已变更',
                                  color: c.warn,
                                  background: c.warnSoft,
                                ),
                              if (task.upstreamCancelled)
                                _CardMetaChip(
                                  icon: Icons.link_off,
                                  label: '前置已取消',
                                  color: c.danger,
                                  background: c.dangerSoft,
                                ),
                              if (task.missingSlots.isNotEmpty)
                                _CardMetaChip(
                                  icon: Icons.help_outline,
                                  label:
                                      '待补 ${task.missingSlots.map((s) => s.label).join('、')}',
                                  color: c.brand,
                                  background: c.brandSoft,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardMetaChip extends StatelessWidget {
  const _CardMetaChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

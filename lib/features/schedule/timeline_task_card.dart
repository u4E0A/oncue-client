import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import 'schedule_focus.dart';
import 'schedule_people.dart';
import 'task_time_menu.dart';

class TimelineTaskCard extends StatelessWidget {
  const TimelineTaskCard({
    super.key,
    this.showAssignee = false,
    required this.task,
    required this.scope,
    required this.allTasksById,
    required this.membersMap,
    required this.currentUserId,
    required this.isReadOnly,
    required this.dueSoonMinutes,
    required this.now,
    this.busy = false,
    this.isOvernightContinuation = false,
    required this.onTap,
    required this.onAction,
  });

  final bool showAssignee;
  final TaskCard task;
  final Scope? scope;
  final Map<String, TaskCard> allTasksById;
  final Map<String, ScopeMember> membersMap;
  final String currentUserId;
  final bool isReadOnly;
  final int dueSoonMinutes;
  final DateTime now;
  final bool busy;
  final bool isOvernightContinuation;
  final VoidCallback onTap;
  final Future<void> Function(TaskAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final desktop = OnCueTextStyles.isDesktop;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final stateMeta = TaskStateMeta.of(task.state, c, l10n: l10n);
    final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
    final isPersonal = task.scopeId.startsWith('personal/');
    final scopeLabel = isPersonal
        ? l10n.commonPersonalSpace
        : (scope?.localizedLabel(l10n) ?? task.scopeId);
    final timing = getTaskTimingStatus(
      task,
      now,
      dueSoonMinutes: dueSoonMinutes,
      l10n: l10n,
      locale: locale,
    );
    final timingVisual = timing == null
        ? null
        : TaskTimingVisual.of(timing.kind, c);
    final isHardLocked = task.rigidity == Rigidity.hardLock;
    final canToggleLock =
        !isReadOnly && (task.assigneeId == currentUserId || isPersonal);
    final canAccept = canAcceptTask(task, currentUserId, membersMap);
    final people = schedulePeopleLabel(
      task,
      membersMap,
      l10n,
      currentUserId: currentUserId,
      showAssignee: showAssignee,
    );

    final upstreamTasks = task.dependsOn
        .map((id) => allTasksById[id])
        .whereType<TaskCard>()
        .toList();
    final doneDeps = upstreamTasks
        .where((u) => u.state == TaskState.done)
        .length;
    final pendingNames = upstreamTasks
        .where((u) => u.state != TaskState.done)
        .map(
          (u) => desktop && u.scopeId == task.scopeId
              ? membersMap[u.assigneeId]?.displayName ?? u.title
              : u.title,
        )
        .take(2)
        .toList();

    final hasMetaChips =
        (task.deliverable != null && task.deliverable!.isNotEmpty) ||
        task.dependsOn.isNotEmpty ||
        task.linkedFacts.isNotEmpty ||
        task.missingSlots.isNotEmpty ||
        task.upstreamCancelled ||
        task.pendingDiff.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 680;
        final card = Material(
          color: task.state == TaskState.waiting ? c.surfaceSubtle : c.surface,
          borderRadius: BorderRadius.circular(OnCueTokens.radiusLg),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(OnCueTokens.radiusLg),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(OnCueTokens.radiusLg),
                border: Border.all(
                  color: timing?.kind == TaskTimingKind.inProgress
                      ? c.ready.withValues(alpha: 0.45)
                      : c.hair,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  if (isHardLocked)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: HardLockStripeOverlay(
                          stripeColor: c.ink.withValues(alpha: 0.045),
                        ),
                      ),
                    ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: desktop ? 3 : 4, color: accent),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTopMetaRow(
                                  c: c,
                                  l10n: l10n,
                                  wide: wide,
                                  locale: locale,
                                  stateMeta: stateMeta,
                                  timing: timing,
                                  timingVisual: timingVisual,
                                  scopeLabel: scopeLabel,
                                  people: desktop ? people : null,
                                  accent: accent,
                                  canToggleLock: canToggleLock,
                                ),
                                const SizedBox(height: 2),
                                _buildTitleAndActionRow(
                                  c: c,
                                  l10n: l10n,
                                  canAccept: canAccept,
                                  canMove:
                                      !isReadOnly &&
                                      (canToggleLock ||
                                          membersMap[task.assigneeId]?.status ==
                                              MemberStatus.shadow) &&
                                      !isHardLocked,
                                ),
                                if (!desktop && people != null)
                                  Text(
                                    people,
                                    style: TextStyle(
                                      color: c.inkSec,
                                      fontSize: 11,
                                    ),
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
                                if (hasMetaChips) ...[
                                  const SizedBox(height: 6),
                                  _buildMetaChips(
                                    c: c,
                                    l10n: l10n,
                                    doneDeps: doneDeps,
                                    pendingNames: pendingNames,
                                    upstreamTasks: upstreamTasks,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        final entry = Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ScheduleFocus(task: task, onOpen: onTap, child: card),
        );
        if (!wide) return entry;
        return Stack(
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              left: 111,
              child: Container(
                width: 1,
                color: desktop ? c.hair : c.hairStrong,
              ),
            ),
            Positioned(
              left: desktop ? 108 : 107,
              top: desktop ? 23 : 22,
              child: Container(
                width: desktop ? 7 : 9,
                height: desktop ? 7 : 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: stateMeta.color,
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatTimeRange(
                              task.dueAt,
                              task.durationMinutes,
                              task.timeMode,
                              showShortRanges: desktop,
                              locale: locale,
                              l10n: l10n,
                            ),
                            style: OnCueTextStyles.monoNum(
                              TextStyle(
                                fontWeight: OnCueTextStyles.emphasisWeight,
                                fontSize: desktop ? 12 : 14,
                                color: desktop ? c.inkSec : c.ink,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: desktop ? 2 : 6),
                        if (desktop)
                          Text(
                            task.state == TaskState.waiting &&
                                    task.dependsOn.isNotEmpty
                                ? '${stateMeta.label} $doneDeps/${task.dependsOn.length}'
                                : stateMeta.label,
                            textAlign: TextAlign.end,
                            style: OnCueTextStyles.pillLabel(stateMeta.color),
                          )
                        else
                          OnCueBadge(
                            label: stateMeta.label,
                            color: stateMeta.color,
                            backgroundColor: stateMeta.badgeBackground,
                            fontSize: 11,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(child: entry),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopMetaRow({
    required bool wide,
    required OnCueColors c,
    required AppLocalizations l10n,
    required Locale locale,
    required TaskStateMeta stateMeta,
    required TaskTimingStatus? timing,
    required TaskTimingVisual? timingVisual,
    required String scopeLabel,
    required String? people,
    required Color accent,
    required bool canToggleLock,
  }) {
    final desktop = OnCueTextStyles.isDesktop;
    final scopeText = Text(
      scopeLabel,
      maxLines: 1,
      textAlign: TextAlign.start,
      overflow: TextOverflow.ellipsis,
      style: OnCueTextStyles.pillLabel(c.accentText(accent)),
    );
    final timingLabels = <Widget>[
      if (isOvernightContinuation)
        OnCueBadge(
          label: l10n.schedOvernightContTag,
          color: c.brand,
          backgroundColor: c.brandSoft,
          borderColor: c.brandBorder,
          fontSize: 10,
          borderRadius: 5,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
      if (!wide) ...[
        Text(
          formatTimeRange(
            task.dueAt,
            task.durationMinutes,
            task.timeMode,
            showShortRanges: desktop,
            locale: locale,
            l10n: l10n,
          ),
          style: OnCueTextStyles.monoNum(
            TextStyle(
              fontSize: 12,
              fontWeight: OnCueTextStyles.emphasisWeight,
              color: c.inkSec,
            ),
          ),
        ),
        if (!desktop) const SizedBox(width: 6),
        OnCueBadge(
          label: stateMeta.label,
          color: stateMeta.color,
          backgroundColor: stateMeta.badgeBackground,
          fontSize: 10,
          borderRadius: 5,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
      ],
      if (timing != null && timingVisual != null) ...[
        if (!desktop) const SizedBox(width: 6),
        OnCueBadge(
          label: timing.label,
          color: timingVisual.color,
          backgroundColor: timingVisual.background,
          borderColor: timingVisual.border,
          fontSize: 10,
          borderRadius: 5,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
      ],
    ];
    return Row(
      children: [
        if (desktop)
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 3,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: wide
                  ? WrapAlignment.spaceBetween
                  : WrapAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    scopeText,
                    if (people != null)
                      Text(
                        '· $people',
                        style: TextStyle(fontSize: 11, color: c.inkSec),
                      ),
                    if (!canToggleLock && task.rigidity == Rigidity.hardLock)
                      Tooltip(
                        message: l10n.rigidityLocked,
                        child: Icon(
                          Icons.lock_outline,
                          size: 13,
                          color: c.inkMuted,
                        ),
                      ),
                  ],
                ),
                ...timingLabels,
              ],
            ),
          )
        else
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [...timingLabels, scopeText],
            ),
          ),
        if (canToggleLock) ...[
          const SizedBox(width: 4),
          IconButton(
            style: IconButton.styleFrom(
              minimumSize: const Size.square(28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.standard,
            ),
            padding: const EdgeInsets.all(4),
            tooltip: task.rigidity == Rigidity.hardLock
                ? l10n.schedUnlockTooltip
                : l10n.schedLockTooltip,
            onPressed: busy ? null : () => onAction(TaskAction.toggleRigidity),
            icon: Icon(
              task.rigidity == Rigidity.hardLock
                  ? Icons.lock
                  : Icons.lock_open_outlined,
              size: 14,
              color: task.rigidity == Rigidity.hardLock ? c.ink : c.inkFaint,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTitleAndActionRow({
    required OnCueColors c,
    required AppLocalizations l10n,
    required bool canAccept,
    required bool canMove,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            task.title,
            style: TextStyle(
              fontSize: OnCueTextStyles.isDesktop ? 13 : 14,
              fontWeight: OnCueTextStyles.emphasisWeight,
              color: c.ink,
              decoration: task.state == TaskState.done
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
        ),
        if (canMove &&
            task.state != TaskState.done &&
            task.state != TaskState.cancelledNotice)
          TaskTimeMenu(task: task, busy: busy),
        if (!isReadOnly && task.state == TaskState.pendingConfirm && canAccept)
          FilledButton(
            onPressed: busy ? null : () => onAction(TaskAction.accept),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(0, 30),
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(l10n.schedAccept, style: const TextStyle(fontSize: 12)),
          )
        else if (!isReadOnly && task.state == TaskState.ready)
          OutlinedButton.icon(
            onPressed: busy ? null : () => onAction(TaskAction.complete),
            icon: Icon(Icons.check, size: 14, color: c.ready),
            label: Text(
              l10n.schedComplete,
              style: const TextStyle(fontSize: 12),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 30),
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          )
        else if (!isReadOnly && task.state == TaskState.cancelledNotice)
          FilledButton(
            onPressed: busy ? null : () => onAction(TaskAction.ackCancel),
            style: FilledButton.styleFrom(
              backgroundColor: c.danger,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 30),
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.schedAckCancel,
              style: const TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildMetaChips({
    required OnCueColors c,
    required AppLocalizations l10n,
    required int doneDeps,
    required List<String> pendingNames,
    required List<TaskCard> upstreamTasks,
  }) {
    final desktop = OnCueTextStyles.isDesktop;
    Widget preview(String message, Widget child) =>
        message.isNotEmpty ? Tooltip(message: message, child: child) : child;
    final waitText = pendingNames.isNotEmpty
        ? l10n.schedWaitingDepsNamed(
            pendingNames.join(l10n.commonListSeparator),
            doneDeps,
            task.dependsOn.length,
          )
        : l10n.schedWaitingDepsCount(doneDeps, task.dependsOn.length);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (task.deliverable != null && task.deliverable!.isNotEmpty)
          preview(
            task.deliverable!,
            OnCueBadge(
              icon: Icons.description_outlined,
              label: l10n.schedDeliverablePrefix(task.deliverable!),
              color: c.inkSec,
              backgroundColor: c.surfaceSubtle,
              borderRadius: 6,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            ),
          ),
        if (task.upstreamCancelled)
          OnCueBadge(
            icon: Icons.link_off,
            label: l10n.schedUpstreamCancelled,
            color: c.danger,
            backgroundColor: c.dangerSoft,
            borderRadius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          ),
        if (task.pendingDiff.isNotEmpty)
          OnCueBadge(
            icon: Icons.edit_note_outlined,
            label: l10n.schedPendingChangesBadge,
            color: c.warn,
            backgroundColor: c.warnSoft,
            borderRadius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          ),
        if (task.state == TaskState.waiting && task.dependsOn.isNotEmpty)
          preview(
            upstreamTasks
                .map((u) {
                  final state = TaskStateMeta.of(u.state, c, l10n: l10n);
                  final name = u.scopeId == task.scopeId
                      ? membersMap[u.assigneeId]?.displayName
                      : null;
                  return [u.title, ?name, state.label].join(' · ');
                })
                .join('\n'),
            OnCueBadge(
              icon: Icons.hourglass_top_rounded,
              label: waitText,
              color: c.inkMuted,
              backgroundColor: c.surfaceSubtle,
              borderRadius: 6,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            ),
          )
        else if (task.dependsOn.isNotEmpty)
          OnCueBadge(
            icon: Icons.account_tree_outlined,
            label: l10n.schedDepsBadge(task.dependsOn.length),
            color: c.inkSec,
            backgroundColor: c.surfaceSubtle,
            borderRadius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          ),
        for (final fact in task.linkedFacts)
          preview(
            '${fact.label} · ${l10n.commonVersionTag(fact.version)}\n${fact.value}\n${fact.definition}',
            OnCueBadge(
              icon: Icons.link,
              label: fact.semanticChangePending
                  ? l10n.schedFactSemanticChanged(fact.label)
                  : (fact.recentlyUpdated
                        ? l10n.schedFactUpdated(fact.label)
                        : fact.label),
              color: fact.semanticChangePending
                  ? c.warn
                  : (fact.recentlyUpdated ? c.ready : c.inkSec),
              backgroundColor: fact.semanticChangePending
                  ? c.warnSoft
                  : (fact.recentlyUpdated ? c.readySoft : c.surfaceSubtle),
              borderRadius: 6,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            ),
          ),
        if (desktop || task.missingSlots.any((s) => s.requested))
          for (final slot in task.missingSlots)
            OnCueBadge(
              icon: slot.requested ? Icons.schedule : Icons.help_outline,
              label: slot.requested
                  ? '${slot.label} · ${l10n.schedSlotRequested}'
                  : l10n.schedMissingSlotsBadge(slot.label),
              color: c.brand,
              backgroundColor: c.brandSoft,
              borderRadius: 6,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            )
        else if (task.missingSlots.isNotEmpty)
          OnCueBadge(
            icon: Icons.help_outline,
            label: l10n.schedMissingSlotsBadge(
              task.missingSlots
                  .map((s) => s.label)
                  .join(l10n.commonListSeparator),
            ),
            color: c.brand,
            backgroundColor: c.brandSoft,
            borderRadius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          ),
      ],
    );
  }
}

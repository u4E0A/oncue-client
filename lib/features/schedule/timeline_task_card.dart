import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';

class TimelineTaskCard extends StatelessWidget {
  const TimelineTaskCard({
    super.key,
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

    final upstreamTasks = task.dependsOn
        .map((id) => allTasksById[id])
        .whereType<TaskCard>()
        .toList();
    final doneDeps = upstreamTasks
        .where((u) => u.state == TaskState.done)
        .length;
    final pendingNames = upstreamTasks
        .where((u) => u.state != TaskState.done)
        .map((u) => u.title)
        .take(2)
        .toList();

    final hasMetaChips =
        (task.deliverable != null && task.deliverable!.isNotEmpty) ||
        task.dependsOn.isNotEmpty ||
        task.linkedFacts.isNotEmpty ||
        task.missingSlots.isNotEmpty ||
        task.upstreamCancelled;

    return Material(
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
                            _buildTopMetaRow(
                              c: c,
                              l10n: l10n,
                              locale: locale,
                              stateMeta: stateMeta,
                              timing: timing,
                              timingVisual: timingVisual,
                              scopeLabel: scopeLabel,
                              accent: accent,
                              canToggleLock: canToggleLock,
                            ),
                            const SizedBox(height: 6),
                            _buildTitleAndActionRow(
                              c: c,
                              l10n: l10n,
                              canAccept: canAccept,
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
  }

  Widget _buildTopMetaRow({
    required OnCueColors c,
    required AppLocalizations l10n,
    required Locale locale,
    required TaskStateMeta stateMeta,
    required TaskTimingStatus? timing,
    required TaskTimingVisual? timingVisual,
    required String scopeLabel,
    required Color accent,
    required bool canToggleLock,
  }) {
    return Row(
      children: [
        Text(
          formatTimeRange(
            task.dueAt,
            task.durationMinutes,
            task.timeMode,
            locale: locale,
            l10n: l10n,
          ),
          style: OnCueTextStyles.monoNum(
            TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.inkSec,
            ),
          ),
        ),
        const SizedBox(width: 6),
        OnCueBadge(
          label: stateMeta.label,
          color: stateMeta.color,
          backgroundColor: stateMeta.badgeBackground,
          fontSize: 10,
          borderRadius: 5,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
        if (timing != null && timingVisual != null) ...[
          const SizedBox(width: 6),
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
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            scopeLabel,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ),
        if (canToggleLock) ...[
          const SizedBox(width: 4),
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(),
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
  }) {
    return Row(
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
        if (!isReadOnly && task.state == TaskState.pendingConfirm && canAccept)
          FilledButton(
            onPressed: busy ? null : () => onAction(TaskAction.accept),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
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
              minimumSize: Size.zero,
            ),
          )
        else if (!isReadOnly && task.state == TaskState.cancelledNotice)
          FilledButton(
            onPressed: busy ? null : () => onAction(TaskAction.ackCancel),
            style: FilledButton.styleFrom(
              backgroundColor: c.danger,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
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
  }) {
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
          OnCueBadge(
            icon: Icons.description_outlined,
            label: l10n.schedDeliverablePrefix(task.deliverable!),
            color: c.inkSec,
            backgroundColor: c.surfaceSubtle,
            borderRadius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
        if (task.state == TaskState.waiting && task.dependsOn.isNotEmpty)
          OnCueBadge(
            icon: Icons.hourglass_top_rounded,
            label: waitText,
            color: c.inkMuted,
            backgroundColor: c.surfaceSubtle,
            borderRadius: 6,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
        if (task.missingSlots.isNotEmpty)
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

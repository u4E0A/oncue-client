import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class NegotiationChangesSummary extends StatelessWidget {
  const NegotiationChangesSummary({
    super.key,
    required this.proposedChanges,
    this.impactSummary,
    this.suggestedAssigneeName,
    this.assigneeChipLabelBuilder,
  });

  final TaskNegotiationProposedChanges proposedChanges;
  final TaskNegotiationImpactSummary? impactSummary;
  final String? suggestedAssigneeName;
  final String Function(String name)? assigneeChipLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final ch = proposedChanges;
    final assigneeLabel = ch.suggestedAssigneeId == null
        ? suggestedAssigneeName
        : (ch.suggestedAssigneeId == 'UNASSIGNED'
              ? l10n.negSetUnassigned
              : (suggestedAssigneeName ?? l10n.commonCollaborator));

    final checklist = ch.checklist ?? const <String>[];
    final chips = <String>[
      if (ch.dueAt != null)
        l10n.negChipTime(
          formatShortDateTime(ch.dueAt, locale: locale, l10n: l10n),
        ),
      if (ch.timeMode == TimeMode.flexible) l10n.timeModeFlexible,
      if (ch.timeMode == TimeMode.tbd) l10n.timeModeTbd,
      if (ch.durationMinutes != null) l10n.negChipDuration(ch.durationMinutes!),
      if (ch.deliverable != null && ch.deliverable!.isNotEmpty)
        l10n.negChipDeliverable(ch.deliverable!),
      if (assigneeLabel != null && assigneeLabel.isNotEmpty)
        assigneeChipLabelBuilder != null
            ? assigneeChipLabelBuilder!(assigneeLabel)
            : l10n.negChipAssignee(assigneeLabel),
      for (var i = 0; i < checklist.length; i++)
        l10n.negChipStep(i + 1, checklist[i]),
    ];

    final impact = impactSummary;
    final hasImpact =
        impact != null &&
        (impact.hasHardConflict ||
            impact.hasNegotiableConflict ||
            impact.causesCascade);

    if (chips.isEmpty && !hasImpact) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: chips
                .map(
                  (label) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.hair),
                    ),
                    child: Text(
                      label,
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 11, color: c.ink),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        if (hasImpact) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.dangerSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              [
                if (impact.hasHardConflict) l10n.negImpactHardConflict,
                if (impact.hasNegotiableConflict && !impact.hasHardConflict)
                  l10n.rippleNegotiable,
                if (impact.causesCascade)
                  l10n.negImpactCascade(
                    impact.downstreamTitles.isNotEmpty
                        ? impact.downstreamTitles.join(l10n.commonListSeparator)
                        : l10n.negImpactCascadeGeneric,
                  ),
              ].join(' · '),
              style: TextStyle(fontSize: 11, color: c.danger),
            ),
          ),
        ],
      ],
    );
  }
}

class NegotiationLeaderActions extends StatelessWidget {
  const NegotiationLeaderActions({
    super.key,
    required this.replyController,
    required this.isDecline,
    required this.busy,
    required this.candidates,
    required this.selectedTarget,
    required this.onTargetChanged,
    required this.onDecide,
    this.showReassignForProposals = false,
    this.denseInput = false,
  });

  final TextEditingController replyController;
  final bool isDecline;
  final bool busy;
  final List<ScopeMember> candidates;
  final String selectedTarget;
  final ValueChanged<String?> onTargetChanged;
  final void Function(
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
  })
  onDecide;
  final bool showReassignForProposals;
  final bool denseInput;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final showReassign =
        candidates.isNotEmpty && (isDecline || showReassignForProposals);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        TextField(
          controller: replyController,
          decoration: InputDecoration(
            hintText: l10n.negReplyHint,
            isDense: denseInput,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!isDecline) ...[
              FilledButton(
                onPressed: busy
                    ? null
                    : () => onDecide(TaskNegotiationLeaderDecision.accept),
                child: Text(l10n.negAccept),
              ),
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => onDecide(TaskNegotiationLeaderDecision.reject),
                child: Text(l10n.negKeepOriginal),
              ),
            ],
            if (showReassign) ...[
              DropdownButton<String>(
                value: selectedTarget,
                items: candidates
                    .map(
                      (m) => DropdownMenuItem(
                        value: m.userId,
                        child: Text(m.displayName),
                      ),
                    )
                    .toList(),
                onChanged: busy ? null : onTargetChanged,
              ),
              FilledButton.tonal(
                onPressed: busy || selectedTarget.isEmpty
                    ? null
                    : () => onDecide(
                        TaskNegotiationLeaderDecision.reassign,
                        assigneeId: selectedTarget,
                      ),
                child: Text(l10n.negConfirmReassign),
              ),
            ],
            if (isDecline)
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => onDecide(
                        TaskNegotiationLeaderDecision.releaseUnassigned,
                      ),
                child: Text(l10n.negSetUnassigned),
              ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => onDecide(TaskNegotiationLeaderDecision.cancelTask),
              style: TextButton.styleFrom(foregroundColor: c.danger),
              child: Text(l10n.negCancelTask),
            ),
          ],
        ),
      ],
    );
  }
}

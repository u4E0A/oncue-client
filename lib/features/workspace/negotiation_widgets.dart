import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class NegotiationChangesSummary extends StatelessWidget {
  const NegotiationChangesSummary({
    super.key,
    required this.proposedChanges,
    this.impactSummary,
    this.suggestedAssigneeName,
    this.assigneeChipPrefix = '建议转派：',
    this.durationChipPrefix = '预计时长：',
  });

  final TaskNegotiationProposedChanges proposedChanges;
  final TaskNegotiationImpactSummary? impactSummary;
  final String? suggestedAssigneeName;
  final String assigneeChipPrefix;
  final String durationChipPrefix;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final ch = proposedChanges;
    final assigneeLabel = ch.suggestedAssigneeId == null
        ? suggestedAssigneeName
        : (ch.suggestedAssigneeId == 'UNASSIGNED'
              ? '转为待指派'
              : (suggestedAssigneeName ?? '协作者'));

    final checklist = ch.checklist ?? const <String>[];
    final chips = <String>[
      if (ch.dueAt != null) '建议时间：${formatShortDateTime(ch.dueAt)}',
      if (ch.durationMinutes != null)
        '$durationChipPrefix${ch.durationMinutes} 分钟',
      if (ch.deliverable != null && ch.deliverable!.isNotEmpty)
        '交付物：${ch.deliverable}',
      if (assigneeLabel != null && assigneeLabel.isNotEmpty)
        '$assigneeChipPrefix$assigneeLabel',
      for (var i = 0; i < checklist.length; i++) '步骤 ${i + 1}：${checklist[i]}',
    ];

    final impact = impactSummary;
    final hasImpact =
        impact != null && (impact.hasHardConflict || impact.causesCascade);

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
                if (impact.hasHardConflict) '目标时段与已锁定日程冲突',
                if (impact.causesCascade)
                  '将顺延后续任务（${impact.downstreamTitles.isNotEmpty ? impact.downstreamTitles.join('、') : '顺延排期'}）',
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
    final showReassign =
        candidates.isNotEmpty && (isDecline || showReassignForProposals);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        TextField(
          controller: replyController,
          decoration: InputDecoration(
            hintText: '补充说明（选填）',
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
                child: const Text('采纳建议'),
              ),
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => onDecide(TaskNegotiationLeaderDecision.reject),
                child: const Text('维持原安排'),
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
                child: const Text('确认改派'),
              ),
            ],
            if (isDecline)
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => onDecide(
                        TaskNegotiationLeaderDecision.releaseUnassigned,
                      ),
                child: const Text('转为待指派'),
              ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => onDecide(TaskNegotiationLeaderDecision.cancelTask),
              style: TextButton.styleFrom(foregroundColor: c.danger),
              child: const Text('取消任务'),
            ),
          ],
        ),
      ],
    );
  }
}

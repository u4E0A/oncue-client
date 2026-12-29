import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/negotiation_widgets.dart';
import '../workspace/workspace_providers.dart';
import 'task_detail_providers.dart';

String _negStatusLabel(TaskNegotiationStatus status, AppLocalizations l10n) {
  return switch (status) {
    TaskNegotiationStatus.open => l10n.negStatusOpen,
    TaskNegotiationStatus.accepted => l10n.negStatusAccepted,
    TaskNegotiationStatus.countered => l10n.negStatusCountered,
    TaskNegotiationStatus.rejected => l10n.negStatusRejected,
    TaskNegotiationStatus.withdrawn => l10n.negStatusWithdrawn,
  };
}

class TaskNegotiationsSection extends ConsumerStatefulWidget {
  const TaskNegotiationsSection({
    super.key,
    required this.task,
    required this.revision,
    required this.scopeMembers,
    required this.currentUserId,
    required this.isReadOnly,
  });

  final TaskCard task;
  final TaskRevision revision;
  final List<ScopeMember> scopeMembers;
  final String currentUserId;
  final bool isReadOnly;

  @override
  ConsumerState<TaskNegotiationsSection> createState() =>
      _TaskNegotiationsSectionState();
}

class _TaskNegotiationsSectionState
    extends ConsumerState<TaskNegotiationsSection> {
  final Map<String, TextEditingController> _replyCtrls = {};
  final Map<String, String> _reassignTargets = {};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _replyCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrlFor(String negId) =>
      _replyCtrls.putIfAbsent(negId, TextEditingController.new);

  Future<bool> _decide(
    TaskNegotiationItem neg,
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
    NegotiationCounterDraft? counter,
  }) async {
    if (_busy || widget.isReadOnly) return false;
    if (decision == TaskNegotiationLeaderDecision.cancelTask) {
      final l10n = context.l10n;
      final ok = await showConfirmDialog(
        context: context,
        title: l10n.taskCancelTitle,
        message: l10n.taskNegCancelMsg,
        confirmLabel: l10n.taskCancelConfirm,
        destructive: true,
      );
      if (!ok || !mounted) return false;
    }

    final api = ref.read(apiClientProvider);
    if (api == null) return false;
    setState(() => _busy = true);
    try {
      await api.resolveTaskNegotiation(
        neg.taskId,
        neg.negotiationId,
        decision: decision,
        reply: _ctrlFor(neg.negotiationId).text,
        assigneeId: assigneeId,
        dueAt: counter?.dueAt,
        clearDueAt: counter?.clearDueAt ?? false,
        durationMinutes: counter?.durationMinutes,
        timeMode: counter?.timeMode,
        flexWindowEnd: counter?.flexWindowEnd,
        clearFlexWindowEnd: counter?.clearFlexWindowEnd ?? false,
        deliverable: counter?.deliverable,
        checklist: counter?.checklist,
      );
      if (!mounted) return true;
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(widget.task.taskId));
      ref.invalidate(taskNegotiationsProvider(widget.revision));
      ref.invalidate(taskHistoryProvider(widget.revision));
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.inboxNegUpdated)));
      return true;
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final itemsAsync = ref.watch(taskNegotiationsProvider(widget.revision));
    final items = itemsAsync.asData?.value ?? const <TaskNegotiationItem>[];
    if (items.isEmpty) return const SizedBox.shrink();

    final myMember = widget.scopeMembers
        .where((m) => m.userId == widget.currentUserId)
        .firstOrNull;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OnCueSectionCard(
        key: const ValueKey('task-negotiations-card'),
        leading: Icon(Icons.forum_outlined, size: 16, color: c.brand),
        title: l10n.taskNegSectionTitle(items.length),
        headerSpacing: 10,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: items.map((neg) {
            final canDecide =
                !widget.isReadOnly &&
                neg.status == TaskNegotiationStatus.open &&
                (neg.recipientId == widget.currentUserId ||
                    myMember?.role == ScopeRole.owner ||
                    myMember?.role == ScopeRole.admin);
            final isDecline = neg.kind == TaskNegotiationKind.directDecline;
            final candidates = widget.scopeMembers
                .where((m) => m.userId != neg.initiatorId)
                .toList();
            final storedTarget = _reassignTargets[neg.negotiationId];
            final selectedTarget =
                candidates.any((m) => m.userId == storedTarget)
                ? storedTarget!
                : (candidates.firstOrNull?.userId ?? '');
            final showRaw =
                neg.rawMessage.trim().isNotEmpty &&
                neg.rawMessage.trim() != neg.summaryForRecipient.trim();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(OnCueTokens.spaceMd),
              decoration: BoxDecoration(
                color: c.surfaceSubtle,
                borderRadius: BorderRadius.circular(OnCueTokens.radiusMd),
                border: Border.all(color: c.hair),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${neg.initiatorName ?? neg.initiatorId} · ${isDecline ? l10n.taskNegKindDecline : l10n.taskNegKindProposal}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: OnCueTextStyles.headingWeight,
                            color: c.ink,
                          ),
                        ),
                      ),
                      OnCueBadge(
                        label: _negStatusLabel(neg.status, l10n),
                        color: c.inkSec,
                        backgroundColor: c.surface,
                        borderColor: c.hair,
                        fontSize: 10,
                        borderRadius: 5,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                      ),
                    ],
                  ),
                  if (neg.summaryForRecipient.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      neg.summaryForRecipient,
                      style: TextStyle(fontSize: 12, color: c.inkSec),
                    ),
                  ],
                  if (showRaw) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.taskNegRawMessage(neg.rawMessage),
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ],
                  NegotiationChangesSummary(
                    proposedChanges: neg.proposedChanges,
                    impactSummary: neg.impactSummary,
                    suggestedAssigneeName: neg.suggestedAssigneeName,
                    assigneeChipLabelBuilder: l10n.negChipLeaderAssignee,
                  ),
                  if (neg.leaderReply != null &&
                      neg.leaderReply!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.taskNegLeaderReply(neg.leaderReply!),
                      style: TextStyle(fontSize: 11, color: c.inkSec),
                    ),
                  ],
                  if (canDecide)
                    NegotiationLeaderActions(
                      key: ValueKey('neg-actions-${neg.negotiationId}'),
                      negotiation: neg,
                      task: widget.task,
                      replyController: _ctrlFor(neg.negotiationId),
                      isDecline: isDecline,
                      busy: _busy,
                      candidates: candidates,
                      selectedTarget: selectedTarget,
                      proposedChanges: neg.proposedChanges,
                      showReassignForProposals: true,
                      denseInput: true,
                      onTargetChanged: (v) {
                        if (v != null) {
                          setState(
                            () => _reassignTargets[neg.negotiationId] = v,
                          );
                        }
                      },
                      onDecide: (decision, {assigneeId, counter}) => _decide(
                        neg,
                        decision,
                        assigneeId: assigneeId,
                        counter: counter,
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

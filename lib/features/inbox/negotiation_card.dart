import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/negotiation_widgets.dart';
import '../workspace/workspace_providers.dart';

class NegotiationCard extends ConsumerStatefulWidget {
  const NegotiationCard({
    super.key,
    required this.negotiation,
    required this.scopeName,
    required this.members,
    required this.isReadOnly,
  });

  final TaskNegotiationItem negotiation;
  final String scopeName;
  final List<ScopeMember> members;
  final bool isReadOnly;

  @override
  ConsumerState<NegotiationCard> createState() => _NegotiationCardState();
}

class _NegotiationCardState extends ConsumerState<NegotiationCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _reply = TextEditingController();
  String? _selected;
  bool _busy = false;
  bool _showOriginal = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<bool> _resolveNegotiation(
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
    NegotiationCounterDraft? counter,
  }) async {
    if (_busy || widget.isReadOnly) return false;
    final neg = widget.negotiation;
    final api = ref.read(apiClientProvider);
    if (api == null) return false;
    setState(() => _busy = true);
    try {
      await api.resolveTaskNegotiation(
        neg.taskId,
        neg.negotiationId,
        decision: decision,
        reply: _reply.text,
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
    super.build(context);
    final c = context.oncueColors;
    final l10n = context.l10n;
    final neg = widget.negotiation;
    final candidates = widget.members
        .where((member) => member.userId != neg.initiatorId)
        .toList();
    final preferred = _selected ?? neg.proposedChanges.suggestedAssigneeId;
    final selectedTarget = candidates.any((m) => m.userId == preferred)
        ? preferred!
        : (candidates.firstOrNull?.userId ?? '');
    final isDecline = neg.kind == TaskNegotiationKind.directDecline;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OnCueBadge(
                  label: isDecline
                      ? l10n.inboxDeclinePendingBadge
                      : l10n.inboxProposalBadge,
                  color: isDecline ? c.danger : c.brand,
                  backgroundColor: isDecline ? c.dangerSoft : c.brandSoft,
                  borderRadius: 5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                ),
                Text(
                  l10n.inboxFromLine(
                    widget.scopeName,
                    neg.initiatorName ?? neg.initiatorId,
                  ),
                  style: TextStyle(fontSize: 11, color: c.inkMuted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => context.push('/tasks/${neg.taskId}'),
              child: Text(
                neg.taskTitle ?? neg.taskId,
                style: OnCueTextStyles.listTitle(c),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              neg.summaryForRecipient,
              style: TextStyle(fontSize: 12, color: c.inkSec),
            ),
            NegotiationChangesSummary(
              proposedChanges: neg.proposedChanges,
              impactSummary: neg.impactSummary,
              suggestedAssigneeName: neg.suggestedAssigneeName,
            ),
            ...[
              Wrap(
                spacing: 6,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        GoRouter.maybeOf(context)?.push('/tasks/${neg.taskId}'),
                    icon: const Icon(Icons.open_in_new, size: 14),
                    label: Text(l10n.inboxDetails),
                  ),
                  if (neg.rawMessage.trim().isNotEmpty &&
                      neg.rawMessage != neg.summaryForRecipient)
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _showOriginal = !_showOriginal),
                      icon: Icon(
                        _showOriginal ? Icons.expand_less : Icons.expand_more,
                        size: 15,
                      ),
                      label: Text(l10n.taskNegRawLabel),
                    ),
                ],
              ),
              if (_showOriginal && neg.rawMessage != neg.summaryForRecipient)
                SelectableText(
                  neg.rawMessage,
                  style: OnCueTextStyles.bodyMuted(c),
                ),
            ],
            if (!widget.isReadOnly)
              NegotiationLeaderActions(
                key: ValueKey('neg-actions-${neg.negotiationId}'),
                negotiation: neg,
                replyController: _reply,
                isDecline: isDecline,
                busy: _busy,
                candidates: candidates,
                selectedTarget: selectedTarget,
                proposedChanges: neg.proposedChanges,
                showReassignForProposals: true,
                onTargetChanged: (v) => setState(() => _selected = v),
                onDecide: _resolveNegotiation,
              ),
          ],
        ),
      ),
    );
  }
}

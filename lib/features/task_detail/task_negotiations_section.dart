import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/negotiation_widgets.dart';
import '../workspace/workspace_providers.dart';
import 'task_detail_providers.dart';

String _negStatusLabel(TaskNegotiationStatus status) {
  return switch (status) {
    TaskNegotiationStatus.open => '待处理',
    TaskNegotiationStatus.accepted => '已采纳',
    TaskNegotiationStatus.countered => '已提出替代方案',
    TaskNegotiationStatus.rejected => '已驳回',
    TaskNegotiationStatus.withdrawn => '已撤回',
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

  Future<void> _decide(
    TaskNegotiationItem neg,
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
  }) async {
    if (_busy || widget.isReadOnly) return;
    if (decision == TaskNegotiationLeaderDecision.cancelTask) {
      final ok = await showConfirmDialog(
        context: context,
        title: '确认取消此任务？',
        message: '同意取消后，该任务将标记为取消通知状态并移出活跃排期。',
        confirmLabel: '确认取消',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }

    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busy = true);
    try {
      await api.resolveTaskNegotiation(
        neg.taskId,
        neg.negotiationId,
        decision: decision,
        reply: _ctrlFor(neg.negotiationId).text,
        assigneeId: assigneeId,
      );
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      ref.invalidate(taskDetailProvider(widget.task.taskId));
      ref.invalidate(taskNegotiationsProvider(widget.revision));
      ref.invalidate(taskHistoryProvider(widget.revision));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('协商记录已更新')));
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        title: '协商与拒绝记录（${items.length}）',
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
            final selectedTarget =
                _reassignTargets[neg.negotiationId] ??
                candidates.firstOrNull?.userId ??
                '';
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
                          '${neg.initiatorName ?? neg.initiatorId} · ${isDecline ? '直接拒绝' : '协商调整'}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                      ),
                      OnCueBadge(
                        label: _negStatusLabel(neg.status),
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
                      '原始说明：${neg.rawMessage}',
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ],
                  NegotiationChangesSummary(
                    proposedChanges: neg.proposedChanges,
                    impactSummary: neg.impactSummary,
                    suggestedAssigneeName: neg.suggestedAssigneeName,
                    assigneeChipPrefix: '建议负责人：',
                  ),
                  if (neg.leaderReply != null &&
                      neg.leaderReply!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '发起人回复：${neg.leaderReply}',
                      style: TextStyle(fontSize: 11, color: c.inkSec),
                    ),
                  ],
                  if (canDecide)
                    NegotiationLeaderActions(
                      replyController: _ctrlFor(neg.negotiationId),
                      isDecline: isDecline,
                      busy: _busy,
                      candidates: candidates,
                      selectedTarget: selectedTarget,
                      denseInput: true,
                      onTargetChanged: (v) {
                        if (v != null) {
                          setState(
                            () => _reassignTargets[neg.negotiationId] = v,
                          );
                        }
                      },
                      onDecide: (decision, {assigneeId}) =>
                          _decide(neg, decision, assigneeId: assigneeId),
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

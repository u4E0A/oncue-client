import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('协商记录已更新')),
      );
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
      child: Card(
        key: const ValueKey('task-negotiations-card'),
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.forum_outlined, size: 16, color: c.brand),
                const SizedBox(width: 6),
                Text(
                  '协商与拒绝记录（${items.length}）',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map((neg) {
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
              final ch = neg.proposedChanges;
              final showRaw =
                  neg.rawMessage.trim().isNotEmpty &&
                  neg.rawMessage.trim() != neg.summaryForRecipient.trim();

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: c.hair),
                          ),
                          child: Text(
                            _negStatusLabel(neg.status),
                            style: TextStyle(fontSize: 10, color: c.inkSec),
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
                    if (ch.dueAt != null ||
                        ch.durationMinutes != null ||
                        ch.deliverable != null ||
                        neg.suggestedAssigneeName != null) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (ch.dueAt != null)
                            _MetaChip(
                              '建议时间：${formatShortDateTime(ch.dueAt)}',
                            ),
                          if (ch.durationMinutes != null)
                            _MetaChip('预计时长：${ch.durationMinutes} 分钟'),
                          if (ch.deliverable != null &&
                              ch.deliverable!.isNotEmpty)
                            _MetaChip('交付物：${ch.deliverable}'),
                          if (neg.suggestedAssigneeName != null)
                            _MetaChip('建议负责人：${neg.suggestedAssigneeName}'),
                        ],
                      ),
                    ],
                    if (neg.impactSummary.hasHardConflict ||
                        neg.impactSummary.causesCascade) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: c.dangerSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          neg.impactSummary.hasHardConflict
                              ? '目标时段与已锁定日程冲突'
                              : '将顺延后续任务（${neg.impactSummary.downstreamTitles.join('、')})',
                          style: TextStyle(fontSize: 11, color: c.danger),
                        ),
                      ),
                    ],
                    if (neg.leaderReply != null &&
                        neg.leaderReply!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '发起人回复：${neg.leaderReply}',
                        style: TextStyle(fontSize: 11, color: c.inkSec),
                      ),
                    ],
                    if (canDecide) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _ctrlFor(neg.negotiationId),
                        decoration: const InputDecoration(
                          hintText: '补充说明（选填）',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (!isDecline) ...[
                            FilledButton(
                              onPressed: _busy
                                  ? null
                                  : () => _decide(
                                      neg,
                                      TaskNegotiationLeaderDecision.accept,
                                    ),
                              child: const Text('采纳建议'),
                            ),
                            OutlinedButton(
                              onPressed: _busy
                                  ? null
                                  : () => _decide(
                                      neg,
                                      TaskNegotiationLeaderDecision.reject,
                                    ),
                              child: const Text('维持原安排'),
                            ),
                          ],
                          if (isDecline && candidates.isNotEmpty) ...[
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
                              onChanged: _busy
                                  ? null
                                  : (v) {
                                      if (v != null) {
                                        setState(
                                          () =>
                                              _reassignTargets[neg
                                                      .negotiationId] =
                                                  v,
                                        );
                                      }
                                    },
                            ),
                            FilledButton.tonal(
                              onPressed: _busy || selectedTarget.isEmpty
                                  ? null
                                  : () => _decide(
                                      neg,
                                      TaskNegotiationLeaderDecision.reassign,
                                      assigneeId: selectedTarget,
                                    ),
                              child: const Text('确认改派'),
                            ),
                          ],
                          if (isDecline)
                            OutlinedButton(
                              onPressed: _busy
                                  ? null
                                  : () => _decide(
                                      neg,
                                      TaskNegotiationLeaderDecision
                                          .releaseUnassigned,
                                    ),
                              child: const Text('转为待指派'),
                            ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _decide(
                                    neg,
                                    TaskNegotiationLeaderDecision.cancelTask,
                                  ),
                            style: TextButton.styleFrom(
                              foregroundColor: c.danger,
                            ),
                            child: const Text('取消任务'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: c.hair),
      ),
      child: Text(
        text,
        style: OnCueTextStyles.monoNum(TextStyle(fontSize: 11, color: c.ink)),
      ),
    );
  }
}

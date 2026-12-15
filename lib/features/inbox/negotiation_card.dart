import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../billing/quota_limit_dialog.dart';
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

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _resolveNegotiation(
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
  }) async {
    if (_busy || widget.isReadOnly) return;
    final neg = widget.negotiation;
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busy = true);
    try {
      await api.resolveTaskNegotiation(
        neg.taskId,
        neg.negotiationId,
        decision: decision,
        reply: _reply.text,
        assigneeId: assigneeId,
      );
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('协商结果已处理')));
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
    super.build(context);
    final c = context.oncueColors;
    final neg = widget.negotiation;
    final isReadOnly = widget.isReadOnly;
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDecline ? c.dangerSoft : c.brandSoft,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    isDecline ? '直接拒绝 · 待改派' : '协商提案',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDecline ? c.danger : c.brand,
                    ),
                  ),
                ),
                Text(
                  '${widget.scopeName} · 来自 ${neg.initiatorName ?? neg.initiatorId}',
                  style: TextStyle(fontSize: 11, color: c.inkMuted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => context.push('/tasks/${neg.taskId}'),
              child: Text(
                neg.taskTitle ?? neg.taskId,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              neg.summaryForRecipient,
              style: TextStyle(fontSize: 12, color: c.inkSec),
            ),
            if (neg.proposedChanges.dueAt != null ||
                neg.proposedChanges.durationMinutes != null ||
                neg.proposedChanges.deliverable != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (neg.proposedChanges.dueAt != null)
                    _ProposalChip(
                      label:
                          '建议时间：${formatShortDateTime(neg.proposedChanges.dueAt)}',
                    ),
                  if (neg.proposedChanges.durationMinutes != null)
                    _ProposalChip(
                      label: '预计时长：${neg.proposedChanges.durationMinutes} 分钟',
                    ),
                  if (neg.proposedChanges.deliverable != null)
                    _ProposalChip(
                      label: '交付物：${neg.proposedChanges.deliverable}',
                    ),
                ],
              ),
            ],
            if (!isReadOnly) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _reply,
                decoration: const InputDecoration(hintText: '补充说明（选填）'),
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
                          : () => _resolveNegotiation(
                              TaskNegotiationLeaderDecision.accept,
                            ),
                      child: const Text('采纳建议'),
                    ),
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => _resolveNegotiation(
                              TaskNegotiationLeaderDecision.reject,
                            ),
                      child: const Text('维持原安排'),
                    ),
                  ],
                  if (candidates.isNotEmpty) ...[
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
                          : (v) => setState(() => _selected = v),
                    ),
                    FilledButton.tonal(
                      onPressed: _busy || selectedTarget.isEmpty
                          ? null
                          : () => _resolveNegotiation(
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
                          : () => _resolveNegotiation(
                              TaskNegotiationLeaderDecision.releaseUnassigned,
                            ),
                      child: const Text('转为待指派'),
                    ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _resolveNegotiation(
                            TaskNegotiationLeaderDecision.cancelTask,
                          ),
                    style: TextButton.styleFrom(foregroundColor: c.danger),
                    child: const Text('取消任务'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProposalChip extends StatelessWidget {
  const _ProposalChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: OnCueTextStyles.monoNum(TextStyle(fontSize: 11, color: c.ink)),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

class RebalanceCard extends ConsumerStatefulWidget {
  const RebalanceCard({
    super.key,
    required this.request,
    required this.isApproval,
    required this.members,
    required this.isReadOnly,
  });
  final RebalanceItem request;
  final bool isApproval;
  final List<ScopeMember> members;
  final bool isReadOnly;

  @override
  ConsumerState<RebalanceCard> createState() => _RebalanceCardState();
}

class _RebalanceCardState extends ConsumerState<RebalanceCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  String? _target;
  bool _busy = false;
  Future<void> _runRebalance(Future<void> Function() op) async {
    if (_busy || widget.isReadOnly) return;
    setState(() => _busy = true);
    try {
      await op();
      if (mounted) invalidateWorkspaceData(ref);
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
    final rb = widget.request;
    final isReadOnly = widget.isReadOnly;
    final api = ref.watch(apiClientProvider);
    final busy = _busy;
    if (widget.isApproval) {
      return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${rb.teamATaskTitle ?? '关联任务'} → 申请改至 ${formatShortDateTime(rb.proposedNewStartAt)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                rb.sanitizedReason ?? rb.slackSummary,
                style: TextStyle(fontSize: 12, color: c.inkSec),
              ),
              if (!isReadOnly && api != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () => _runRebalance(
                              () => api.rebalanceTeamARespond(
                                rb.rebalanceId,
                                decision: 'approve',
                              ),
                            ),
                      child: const Text('同意新时间'),
                    ),
                    OutlinedButton(
                      onPressed: busy
                          ? null
                          : () => _runRebalance(
                              () => api.rebalanceTeamARespond(
                                rb.rebalanceId,
                                decision: 'reject',
                              ),
                            ),
                      child: const Text('拒绝顺延'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    }
    final scopeMembers = widget.members;
    final selectedTarget = scopeMembers.any((m) => m.userId == _target)
        ? _target!
        : (scopeMembers.firstOrNull?.userId ?? '');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              rb.teamBTitle ?? '跨组协作事项',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '建议将「${rb.teamATaskTitle ?? '原任务'}」顺延至 '
              '${formatShortDateTime(rb.proposedNewStartAt)}（${rb.slackSummary}）',
              style: TextStyle(fontSize: 12, color: c.inkSec),
            ),
            if (!isReadOnly && api != null) ...[
              const SizedBox(height: 10),
              if (rb.status == 'AWAITING_TEAM_A')
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => _runRebalance(
                          () => api.rebalanceWithdraw(rb.rebalanceId),
                        ),
                  child: const Text('撤回顺延建议'),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () => _runRebalance(
                              () => api.rebalanceDecide(
                                rb.rebalanceId,
                                decision: 'defer',
                              ),
                            ),
                      child: const Text('顺延原任务'),
                    ),
                    if (scopeMembers.isNotEmpty) ...[
                      DropdownButton<String>(
                        value: selectedTarget,
                        items: scopeMembers
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.userId,
                                child: Text(m.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: busy
                            ? null
                            : (v) => setState(() => _target = v),
                      ),
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => _runRebalance(
                                () => api.rebalanceDecide(
                                  rb.rebalanceId,
                                  decision: 'handoff',
                                  handoffToUserId: selectedTarget,
                                ),
                              ),
                        child: const Text('转交同事'),
                      ),
                    ],
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => _runRebalance(
                              () => api.rebalanceDecide(
                                rb.rebalanceId,
                                decision: 'decline',
                              ),
                            ),
                      style: TextButton.styleFrom(foregroundColor: c.danger),
                      child: const Text('无法调整'),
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

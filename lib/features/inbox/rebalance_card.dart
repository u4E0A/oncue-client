import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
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
  String _reason = '';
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
    final l10n = context.l10n;
    final locale = context.appLocale;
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
                l10n.inboxRebalanceApprovalTitle(
                  rb.teamATaskTitle ?? l10n.inboxRebalanceFallbackTask,
                  formatShortDateTime(
                    rb.proposedNewStartAt,
                    locale: locale,
                    l10n: l10n,
                  ),
                ),
                style: OnCueTextStyles.listTitle(c),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  if (rb.sanitizedReason?.isNotEmpty == true)
                    rb.sanitizedReason!,
                  rb.slackSummary,
                ].join(' · '),
                style: TextStyle(fontSize: 12, color: c.inkSec),
              ),
              if (!isReadOnly && api != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
                      child: Text(l10n.inboxRebalanceApprove),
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
                      child: Text(l10n.inboxRebalanceReject),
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
              l10n.desktopRound(rb.attemptCount.toString()),
              style: OnCueTextStyles.pillLabel(c.warn),
            ),
            Text(
              rb.teamBTitle ?? l10n.inboxRebalanceCrossTeamTitle,
              style: OnCueTextStyles.listTitle(c),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.inboxRebalanceRequestDesc(
                rb.teamATaskTitle ?? l10n.inboxRebalanceOriginalTask,
                formatShortDateTime(
                  rb.proposedNewStartAt,
                  locale: locale,
                  l10n: l10n,
                ),
                rb.slackSummary,
              ),
              style: TextStyle(fontSize: 12, color: c.inkSec),
            ),
            if (!isReadOnly && api != null) ...[
              const SizedBox(height: 10),
              ...[
                Text(
                  l10n.desktopRebalancePrivacy,
                  style: OnCueTextStyles.bodyMuted(c),
                ),
                if (rb.lastRejectionReason?.isNotEmpty == true)
                  Text(
                    l10n.desktopFeedback(rb.lastRejectionReason!),
                    style: TextStyle(fontSize: 12, color: c.warn),
                  ),
                if (rb.status == 'AWAITING_TEAM_A')
                  Text(
                    l10n.desktopRebalancePending,
                    style: OnCueTextStyles.bodyMuted(c),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextField(
                      enabled: !busy,
                      onChanged: (v) => _reason = v,
                      decoration: InputDecoration(hintText: l10n.desktopReason),
                    ),
                  ),
              ],
              if (rb.status == 'AWAITING_TEAM_A')
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => _runRebalance(
                          () => api.rebalanceWithdraw(rb.rebalanceId),
                        ),
                  child: Text(l10n.inboxRebalanceWithdraw),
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
                      child: Text(l10n.inboxRebalanceDefer),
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
                        child: Text(l10n.inboxRebalanceHandoff),
                      ),
                    ],
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => _runRebalance(
                              () => api.rebalanceDecide(
                                rb.rebalanceId,
                                decision: 'decline',
                                reason: _reason,
                              ),
                            ),
                      style: TextButton.styleFrom(foregroundColor: c.danger),
                      child: Text(l10n.inboxRebalanceDecline),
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

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final Map<String, TextEditingController> _slotCtrls = {};
  final Map<String, TextEditingController> _negReplyCtrls = {};
  final Map<String, String> _negReassign = {};
  final Map<String, String> _rebHandoff = {};
  String? _busyId;

  @override
  void dispose() {
    for (final c in _slotCtrls.values) {
      c.dispose();
    }
    for (final c in _negReplyCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _slotCtrl(String key) =>
      _slotCtrls.putIfAbsent(key, TextEditingController.new);

  TextEditingController _negReplyCtrl(String id) =>
      _negReplyCtrls.putIfAbsent(id, TextEditingController.new);

  Future<void> _showDeclineSheet(TaskCard task) async {
    final ctrl = TextEditingController();
    final confirmed = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '拒绝「${task.title}」',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kQuickDeclineReasons
                      .map(
                        (r) => ActionChip(
                          label: Text(r, style: const TextStyle(fontSize: 11)),
                          onPressed: () => setModalState(() => ctrl.text = r),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(
                    labelText: '拒绝原因（选填，任务将退回发起人）',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: ctx.oncueColors.danger,
                  ),
                  onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
                  child: const Text('确认直接拒绝'),
                ),
              ],
            ),
          ),
        );
      },
    );
    ctrl.dispose();
    if (confirmed == null || !mounted) return;
    await performTaskActionWithFeedback(
      context: context,
      ref: ref,
      task: task,
      action: TaskAction.decline,
      payload: {'reason': confirmed},
    );
  }

  Future<void> _resolveNegotiation(
    TaskNegotiationItem neg,
    TaskNegotiationLeaderDecision decision, {
    String? assigneeId,
  }) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyId = neg.negotiationId);
    try {
      await api.resolveTaskNegotiation(
        neg.taskId,
        neg.negotiationId,
        decision: decision,
        reply: _negReplyCtrl(neg.negotiationId).text,
        assigneeId: assigneeId,
      );
      invalidateWorkspaceData(ref);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('协商结果已处理')),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _runRebalance(Future<void> Function() op, String id) async {
    setState(() => _busyId = id);
    try {
      await op();
      invalidateWorkspaceData(ref);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth.user?.userId ?? '';
    final inboxAsync = ref.watch(myInboxProvider);
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};
    final membersByScope =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    final membersMap = <String, ScopeMember>{
      for (final list in membersByScope.values)
        for (final m in list) m.userId: m,
    };

    String memberName(String uid) =>
        uid == currentUserId ? '我' : (membersMap[uid]?.displayName ?? uid);

    return RefreshIndicator(
      onRefresh: () async {
        invalidateWorkspaceData(ref);
        await ref.read(myInboxProvider.future);
      },
      child: inboxAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorRetryCard(
              message: formatFriendlyError(
                err,
                fallback: '加载待处理列表失败，请稍后重试',
              ),
              onRetry: () => ref.invalidate(myInboxProvider),
            ),
          ),
        ),
        data: (cached) {
          final inbox = cached.data;
          final isReadOnly = cached.isFromOfflineCache;
          final total =
              inbox.cancelledNotices.length +
              inbox.conflicts.length +
              inbox.pendingConfirm.length +
              inbox.slotRequests.length +
              inbox.myRebalances.length +
              inbox.teamAApprovals.length +
              inbox.taskNegotiations.length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              if (isReadOnly)
                OfflineCacheBanner(
                  cachedAt: cached.cachedAt,
                  onRetry: () => invalidateWorkspaceData(ref),
                ),
              if (total == 0)
                const EmptyStateCard(
                  icon: Icons.inbox_outlined,
                  title: '暂无待处理事项',
                  subtitle: '所有待确认与协作请求均已处理',
                )
              else ...[
                if (inbox.taskNegotiations.isNotEmpty) ...[
                  _SectionHeader(
                    icon: Icons.forum_outlined,
                    title: '协商与拒绝（${inbox.taskNegotiations.length}）',
                    color: c.brand,
                  ),
                  ...inbox.taskNegotiations.map((neg) {
                    final isDecline =
                        neg.kind == TaskNegotiationKind.directDecline;
                    final candidates =
                        (membersByScope[neg.scopeId] ?? const <ScopeMember>[])
                            .where((m) => m.userId != neg.initiatorId)
                            .toList();
                    final defaultTarget =
                        (neg.proposedChanges.suggestedAssigneeId != null &&
                            neg.proposedChanges.suggestedAssigneeId !=
                                'UNASSIGNED')
                        ? neg.proposedChanges.suggestedAssigneeId!
                        : (candidates.isNotEmpty
                              ? candidates.first.userId
                              : '');
                    final selectedTarget =
                        _negReassign[neg.negotiationId] ?? defaultTarget;
                    final busy = _busyId == neg.negotiationId;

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
                                    color: isDecline
                                        ? c.dangerSoft
                                        : c.brandSoft,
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
                                  '${scopesById[neg.scopeId]?.name ?? neg.scopeId} · 来自 ${neg.initiatorName ?? neg.initiatorId}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: c.inkMuted,
                                  ),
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
                                  if (neg.proposedChanges.durationMinutes !=
                                      null)
                                    _ProposalChip(
                                      label:
                                          '预计时长：${neg.proposedChanges.durationMinutes} 分钟',
                                    ),
                                  if (neg.proposedChanges.deliverable != null)
                                    _ProposalChip(
                                      label:
                                          '交付物：${neg.proposedChanges.deliverable}',
                                    ),
                                ],
                              ),
                            ],
                            if (!isReadOnly) ...[
                              const SizedBox(height: 10),
                              TextField(
                                controller: _negReplyCtrl(neg.negotiationId),
                                decoration: const InputDecoration(
                                  hintText: '补充说明（选填）',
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
                                          : () => _resolveNegotiation(
                                              neg,
                                              TaskNegotiationLeaderDecision
                                                  .accept,
                                            ),
                                      child: const Text('采纳建议'),
                                    ),
                                    OutlinedButton(
                                      onPressed: busy
                                          ? null
                                          : () => _resolveNegotiation(
                                              neg,
                                              TaskNegotiationLeaderDecision
                                                  .reject,
                                            ),
                                      child: const Text('维持原安排'),
                                    ),
                                  ],
                                  if (candidates.isNotEmpty) ...[
                                    DropdownButton<String>(
                                      value:
                                          candidates.any(
                                            (m) => m.userId == selectedTarget,
                                          )
                                          ? selectedTarget
                                          : candidates.first.userId,
                                      items: candidates
                                          .map(
                                            (m) => DropdownMenuItem(
                                              value: m.userId,
                                              child: Text(m.displayName),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(
                                            () =>
                                                _negReassign[neg.negotiationId] =
                                                    v,
                                          );
                                        }
                                      },
                                    ),
                                    FilledButton.tonal(
                                      onPressed:
                                          busy || selectedTarget.isEmpty
                                          ? null
                                          : () => _resolveNegotiation(
                                              neg,
                                              TaskNegotiationLeaderDecision
                                                  .reassign,
                                              assigneeId: selectedTarget,
                                            ),
                                      child: const Text('确认改派'),
                                    ),
                                  ],
                                  if (isDecline)
                                    OutlinedButton(
                                      onPressed: busy
                                          ? null
                                          : () => _resolveNegotiation(
                                              neg,
                                              TaskNegotiationLeaderDecision
                                                  .releaseUnassigned,
                                            ),
                                      child: const Text('转为待指派'),
                                    ),
                                  TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => _resolveNegotiation(
                                            neg,
                                            TaskNegotiationLeaderDecision
                                                .cancelTask,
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
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
                if (inbox.cancelledNotices.isNotEmpty) ...[
                  _SectionHeader(
                    icon: Icons.cancel_outlined,
                    title: '任务取消通知（${inbox.cancelledNotices.length}）',
                    color: c.danger,
                  ),
                  ...inbox.cancelledNotices.map(
                    (t) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(t.title),
                        subtitle: Text(
                          t.upstreamCancelled
                              ? '前置任务已取消，请知晓后移出或查看详情'
                              : '该任务已取消，请知晓后移出',
                        ),
                        onTap: () => context.push('/tasks/${t.taskId}'),
                        trailing: isReadOnly
                            ? null
                            : FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.danger,
                                ),
                                onPressed: () => performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: t,
                                  action: TaskAction.ackCancel,
                                ),
                                child: const Text('知晓并移出'),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (inbox.myRebalances.isNotEmpty ||
                    inbox.conflicts.isNotEmpty) ...[
                  _SectionHeader(
                    icon: Icons.warning_amber_rounded,
                    title:
                        '冲突与协调（${inbox.myRebalances.length + inbox.conflicts.length}）',
                    color: c.warn,
                  ),
                  ...inbox.myRebalances.map((rb) {
                    final api = ref.read(apiClientProvider);
                    final scopeMembers = rb.teamAScopeId != null
                        ? (membersByScope[rb.teamAScopeId!] ?? const [])
                              .where((m) => m.userId != currentUserId)
                              .toList()
                        : const <ScopeMember>[];
                    final selectedTarget =
                        _rebHandoff[rb.rebalanceId] ??
                        (scopeMembers.isNotEmpty
                            ? scopeMembers.first.userId
                            : '');
                    final busy = _busyId == rb.rebalanceId;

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
                                          () => api.rebalanceWithdraw(
                                            rb.rebalanceId,
                                          ),
                                          rb.rebalanceId,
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
                                              rb.rebalanceId,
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
                                        onChanged: (v) {
                                          if (v != null) {
                                            setState(
                                              () =>
                                                  _rebHandoff[rb.rebalanceId] =
                                                      v,
                                            );
                                          }
                                        },
                                      ),
                                      OutlinedButton(
                                        onPressed: busy
                                            ? null
                                            : () => _runRebalance(
                                                () => api.rebalanceDecide(
                                                  rb.rebalanceId,
                                                  decision: 'handoff',
                                                  handoffToUserId:
                                                      selectedTarget,
                                                ),
                                                rb.rebalanceId,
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
                                              rb.rebalanceId,
                                            ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: c.danger,
                                      ),
                                      child: const Text('无法调整'),
                                    ),
                                  ],
                                ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                  ...inbox.conflicts.map(
                    (t) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formatShortDateTime(t.dueAt)} · ${t.durationMinutes} 分钟 · ${scopesById[t.scopeId]?.name ?? t.scopeId}',
                              style: OnCueTextStyles.monoNum(
                                TextStyle(fontSize: 12, color: c.inkMuted),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: () =>
                                      context.push('/tasks/${t.taskId}'),
                                  child: const Text('查看并改期'),
                                ),
                                if (!isReadOnly &&
                                    (t.permissions?.canDirectDecline ?? true))
                                  OutlinedButton(
                                    onPressed: () => _showDeclineSheet(t),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: c.danger,
                                    ),
                                    child: const Text('拒绝'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (inbox.teamAApprovals.isNotEmpty ||
                    inbox.pendingConfirm.isNotEmpty) ...[
                  _SectionHeader(
                    icon: Icons.how_to_reg_outlined,
                    title:
                        '待确认事项（${inbox.teamAApprovals.length + inbox.pendingConfirm.length}）',
                    color: c.confirm,
                  ),
                  ...inbox.teamAApprovals.map((rb) {
                    final api = ref.read(apiClientProvider);
                    final busy = _busyId == rb.rebalanceId;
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
                                            rb.rebalanceId,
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
                                            rb.rebalanceId,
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
                  }),
                  ...inbox.pendingConfirm.map((t) {
                    final canDecline = t.permissions?.canDirectDecline ?? true;
                    final isIncomingHandoff = t.pendingHandoffTo == currentUserId;
                    final acceptLabel = isIncomingHandoff
                        ? '接受转派'
                        : (t.pendingDiff.isNotEmpty ? '确认变更' : '接受');
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${scopesById[t.scopeId]?.name ?? t.scopeId} · 负责人：${memberName(t.assigneeId)}',
                              style: TextStyle(fontSize: 11, color: c.inkMuted),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () => context.push('/tasks/${t.taskId}'),
                              child: Text(
                                t.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formatShortDateTime(t.dueAt)} · ${t.durationMinutes} 分钟',
                              style: OnCueTextStyles.monoNum(
                                TextStyle(fontSize: 12, color: c.inkMuted),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () =>
                                      context.push('/tasks/${t.taskId}'),
                                  child: const Text('详情'),
                                ),
                                if (!isReadOnly && canDecline)
                                  OutlinedButton(
                                    onPressed: () => _showDeclineSheet(t),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: c.danger,
                                    ),
                                    child: const Text('拒绝'),
                                  ),
                                if (!isReadOnly)
                                  FilledButton(
                                    onPressed: () =>
                                        performTaskActionWithFeedback(
                                          context: context,
                                          ref: ref,
                                          task: t,
                                          action: TaskAction.accept,
                                        ),
                                    child: Text(acceptLabel),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
                if (inbox.slotRequests.isNotEmpty) ...[
                  _SectionHeader(
                    icon: Icons.edit_note_outlined,
                    title: '待补充信息（${inbox.slotRequests.length}）',
                    color: c.inkSec,
                  ),
                  ...inbox.slotRequests.map((t) {
                    final requested = t.missingSlots
                        .where((s) => s.requested)
                        .toList();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.push('/tasks/${t.taskId}'),
                                  child: const Text('打开详情'),
                                ),
                              ],
                            ),
                            ...requested.map((slot) {
                              final ctrl = _slotCtrl(
                                '${t.taskId}_${slot.slotId}',
                              );
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: ctrl,
                                        enabled: !isReadOnly,
                                        decoration: InputDecoration(
                                          labelText: slot.label,
                                          hintText: '请输入${slot.label}',
                                        ),
                                      ),
                                    ),
                                    if (!isReadOnly) ...[
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        onPressed: () async {
                                          final val = ctrl.text.trim();
                                          if (val.isEmpty) return;
                                          await performTaskActionWithFeedback(
                                            context: context,
                                            ref: ref,
                                            task: t,
                                            action: TaskAction.fillSlot,
                                            payload: {
                                              'slot_id': slot.slotId,
                                              'value': val,
                                              'save_as_fact':
                                                  !t.scopeId.startsWith(
                                                    'personal/',
                                                  ),
                                            },
                                          );
                                        },
                                        child: const Text('提交'),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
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
        style: OnCueTextStyles.monoNum(
          TextStyle(fontSize: 11, color: c.ink),
        ),
      ),
    );
  }
}

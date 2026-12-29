import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../ingest/review_panel.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

import 'inbox_task_cards.dart';
import 'negotiation_card.dart';
import 'rebalance_card.dart';
import 'slot_request_card.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final currentUserId = ref.watch(
      authControllerProvider.select((s) => s.user?.userId ?? ''),
    );
    final inboxAsync = ref.watch(myInboxProvider);
    final invites = ref.watch(myInvitesProvider).valueOrNull ??
        const MyInvitesResponse();
    final pendingRuns =
        ref.watch(pendingRunsProvider).valueOrNull ?? const <IngestRun>[];
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};
    final membersByScope =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    final inFlightIds = ref.watch(inFlightTaskActionsProvider);
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    Future<void> runInviteAction(Future<void> Function(OnCueApiClient) op) async {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      try {
        await op(api);
        invalidateWorkspaceData(ref);
      } on ApiProblemException catch (e) {
        if (context.mounted) {
          await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
        }
      }
    }

    Future<void> openRunReview(IngestRun run) async {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      final limits =
          ref.read(authControllerProvider).capabilities?.limits ??
          const InstanceLimits();
      final members =
          membersByScope[run.scopeId] ?? const <ScopeMember>[];
      final names = {for (final m in members) m.userId: m.displayName};
      final selection = ReviewSelection(run);
      final approved = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setLocal) {
            final isCompact = MediaQuery.sizeOf(ctx).width < 640;
            final content = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.ingestReview,
                          style: OnCueTextStyles.cardTitle(c),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ReviewPanel(
                    selection: selection,
                    names: names,
                    limits: limits,
                    changed: () => setLocal(() {}),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: selection.valid(limits)
                            ? () => Navigator.pop(ctx, true)
                            : null,
                        child: Text(l10n.ingestCommit),
                      ),
                    ],
                  ),
                ),
              ],
            );
            return isCompact
                ? Dialog.fullscreen(child: SafeArea(child: content))
                : Dialog(
                    insetPadding: const EdgeInsets.all(24),
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox(width: 820, height: 560, child: content),
                  );
          },
        ),
      );
      if (approved != true || !context.mounted) return;
      await runInviteAction((api) async {
        await api.approveRun(
          run.id,
          tasks: selection.selectedTasks,
          facts: selection.selectedFacts,
          draftHash: run.draftHash,
        );
      });
    }
    String memberName(TaskCard task) => task.assigneeId == currentUserId
        ? l10n.commonMe
        : membersByScope[task.scopeId]
                  ?.where((m) => m.userId == task.assigneeId)
                  .firstOrNull
                  ?.displayName ??
              l10n.commonUnknown;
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
              message: formatLocalizedError(
                err,
                l10n,
                fallback: l10n.inboxLoadFailed,
              ),
              onRetry: () => ref.invalidate(myInboxProvider),
            ),
          ),
        ),
        data: (cached) {
          final inbox = cached.data;
          final isReadOnly = cached.isFromOfflineCache || isOfflineSession;
          final mySchedule = isReadOnly
              ? (ref.exists(myScheduleProvider)
                    ? ref.read(myScheduleProvider).valueOrNull?.data
                    : null)
              : ref.watch(myScheduleProvider).valueOrNull?.data;
          final tasksById = <String, TaskCard>{
            for (final t in mySchedule?.scheduledTasks ?? const <TaskCard>[])
              t.taskId: t,
            for (final t in mySchedule?.flexTasks ?? const <TaskCard>[])
              t.taskId: t,
            for (final t in inbox.conflicts) t.taskId: t,
            for (final t in inbox.pendingConfirm) t.taskId: t,
            for (final t in inbox.slotRequests) t.taskId: t,
            for (final t in inbox.cancelledNotices) t.taskId: t,
          };
          final pendingScopeInvites = invites.scopeInvites
              .where((i) => i.status == 'pending')
              .toList();
          final pendingOrgInvites = invites.orgInvites
              .where((i) => i.status == 'pending')
              .toList();
          final invitesCount =
              pendingScopeInvites.length + pendingOrgInvites.length;
          final total = inbox.totalCount + invitesCount + pendingRuns.length;

          return ListView(
            padding: OnCueTextStyles.isDesktop
                ? const EdgeInsets.fromLTRB(24, 18, 24, 32)
                : const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              OnCueContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (cached.isFromOfflineCache)
                      OfflineCacheBanner(
                        cachedAt: cached.cachedAt,
                        onRetry: () => invalidateWorkspaceData(ref),
                      ),
                    if (total == 0)
                      EmptyStateCard(
                        icon: Icons.inbox_outlined,
                        title: l10n.inboxEmptyTitle,
                        subtitle: l10n.inboxEmptySubtitle,
                      )
                    else ...[
                      if (invitesCount > 0) ...[
                        _SectionHeader(
                          icon: Icons.mail_outline,
                          title: l10n.inboxSectionInvites(invitesCount),
                          color: c.brand,
                        ),
                        for (final inv in pendingScopeInvites)
                          Card(
                            key: ValueKey('scope-invite-${inv.inviteId}'),
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                l10n.inboxInviteScopeTitle(
                                  inv.scopeName.isNotEmpty
                                      ? inv.scopeName
                                      : inv.scopeId,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  l10n.inboxInviteFrom(inv.inviterName),
                                  if (inv.shadowDisplayName != null &&
                                      inv.shadowDisplayName!.isNotEmpty)
                                    inv.shadowTaskCount > 0
                                        ? l10n.inboxInviteShadowWithTasks(
                                            inv.shadowDisplayName!,
                                            inv.shadowTaskCount,
                                          )
                                        : l10n.inboxInviteShadowSeat(
                                            inv.shadowDisplayName!,
                                          ),
                                ].join('\n'),
                              ),
                              trailing: isReadOnly
                                  ? null
                                  : Wrap(
                                      spacing: 6,
                                      children: [
                                        TextButton(
                                          onPressed: () => runInviteAction(
                                            (api) => api.declineTargetedInvite(
                                              inv.inviteId,
                                            ),
                                          ),
                                          child: Text(l10n.inboxDeclineBtn),
                                        ),
                                        FilledButton(
                                          onPressed: () => runInviteAction(
                                            (api) => api.acceptTargetedInvite(
                                              inv.inviteId,
                                            ),
                                          ),
                                          child: Text(l10n.inboxAcceptBtn),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        for (final inv in pendingOrgInvites)
                          Card(
                            key: ValueKey('org-invite-${inv.inviteId}'),
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                l10n.inboxInviteOrgTitle(
                                  inv.orgName ?? inv.orgId,
                                ),
                              ),
                              subtitle: Text(
                                l10n.inboxInviteFrom(inv.inviterName ?? ''),
                              ),
                              trailing: isReadOnly
                                  ? null
                                  : Wrap(
                                      spacing: 6,
                                      children: [
                                        TextButton(
                                          onPressed: () => runInviteAction(
                                            (api) => api.declineOrgInvite(
                                              inv.inviteId,
                                            ),
                                          ),
                                          child: Text(l10n.inboxDeclineBtn),
                                        ),
                                        FilledButton(
                                          onPressed: () => runInviteAction(
                                            (api) => api.acceptOrgInvite(
                                              inv.inviteId,
                                            ),
                                          ),
                                          child: Text(l10n.inboxAcceptBtn),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (pendingRuns.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.smart_toy_outlined,
                          title: l10n.inboxSectionPendingRuns(
                            pendingRuns.length,
                          ),
                          color: c.confirm,
                        ),
                        for (final run in pendingRuns)
                          Card(
                            key: ValueKey('pending-run-${run.id}'),
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                run.initiatorBotKind == 'personal'
                                    ? l10n.inboxRunBotBadge
                                    : l10n.inboxRunAiBadge,
                              ),
                              subtitle: Text(
                                '${run.scopeId ?? ''} · ${run.stage}',
                              ),
                              trailing: isReadOnly
                                  ? null
                                  : Wrap(
                                      spacing: 6,
                                      children: [
                                        TextButton(
                                          onPressed: () => runInviteAction(
                                            (api) => api.cancelRun(run.id),
                                          ),
                                          child: Text(
                                            l10n.inboxRunCancelBtn,
                                            style: TextStyle(color: c.danger),
                                          ),
                                        ),
                                        FilledButton.tonal(
                                          onPressed: () => openRunReview(run),
                                          child: Text(l10n.inboxRunReviewBtn),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (inbox.taskNegotiations.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.forum_outlined,
                          title: l10n.inboxSectionNeg(
                            inbox.taskNegotiations.length,
                          ),
                          color: c.brand,
                        ),
                        for (final neg in inbox.taskNegotiations)
                          NegotiationCard(
                            key: ValueKey(neg.negotiationId),
                            negotiation: neg,
                            scopeName:
                                scopesById[neg.scopeId]?.name ?? neg.scopeId,
                            members: membersByScope[neg.scopeId] ?? const [],
                            isReadOnly: isReadOnly,
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (inbox.cancelledNotices.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.cancel_outlined,
                          title: l10n.inboxSectionCancelled(
                            inbox.cancelledNotices.length,
                          ),
                          color: c.danger,
                        ),
                        ...inbox.cancelledNotices.map(
                          (t) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(t.title),
                              leading: OnCueTextStyles.isDesktop
                                  ? Icon(
                                      Icons.cancel_outlined,
                                      color: c.danger,
                                      size: 16,
                                    )
                                  : null,
                              subtitle: Text(
                                [
                                  if (OnCueTextStyles.isDesktop)
                                    scopesById[t.scopeId]?.name ?? t.scopeId,
                                  t.upstreamCancelled
                                      ? l10n.inboxUpstreamCancelledHint
                                      : l10n.inboxTaskCancelledHint,
                                ].join(' · '),
                              ),
                              onTap: () =>
                                  GoRouter.maybeOf(context)
                                      ?.push('/tasks/${t.taskId}'),
                              trailing: isReadOnly
                                  ? null
                                  : FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: c.danger,
                                      ),
                                      onPressed: inFlightIds.contains(t.taskId)
                                          ? null
                                          : () => performTaskActionWithFeedback(
                                              context: context,
                                              ref: ref,
                                              task: t,
                                              action: TaskAction.ackCancel,
                                            ),
                                      child: Text(l10n.schedAckCancel),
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
                          title: l10n.inboxSectionConflicts(
                            inbox.myRebalances.length + inbox.conflicts.length,
                          ),
                          color: c.warn,
                        ),
                        for (final rb in inbox.myRebalances)
                          RebalanceCard(
                            key: ValueKey(('request', rb.rebalanceId)),
                            request: rb,
                            isApproval: false,
                            members:
                                (membersByScope[rb.teamAScopeId] ??
                                        const <ScopeMember>[])
                                    .where((m) => m.userId != currentUserId)
                                    .toList(),
                            isReadOnly: isReadOnly,
                          ),
                        for (final task in inbox.conflicts)
                          ConflictCard(
                            currentUserId: currentUserId,
                            members: membersByScope[task.scopeId] ?? const [],
                            tasksById: tasksById,
                            task: task,
                            scopeName:
                                scopesById[task.scopeId]?.name ?? task.scopeId,
                            isReadOnly: isReadOnly,
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (inbox.teamAApprovals.isNotEmpty ||
                          inbox.pendingConfirm.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.how_to_reg_outlined,
                          title: l10n.inboxSectionConfirm(
                            inbox.teamAApprovals.length +
                                inbox.pendingConfirm.length,
                          ),
                          color: c.confirm,
                        ),
                        for (final rb in inbox.teamAApprovals)
                          RebalanceCard(
                            key: ValueKey(('approval', rb.rebalanceId)),
                            request: rb,
                            isApproval: true,
                            members: const [],
                            isReadOnly: isReadOnly,
                          ),
                        for (final task in inbox.pendingConfirm)
                          PendingTaskCard(
                            members: membersByScope[task.scopeId] ?? const [],
                            tasksById: tasksById,
                            task: task,
                            scopeName:
                                scopesById[task.scopeId]?.name ?? task.scopeId,
                            currentUserId: currentUserId,
                            assigneeName: memberName(task),
                            isReadOnly: isReadOnly,
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (inbox.slotRequests.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.edit_note_outlined,
                          title: l10n.inboxSectionSlots(
                            inbox.slotRequests.length,
                          ),
                          color: c.inkSec,
                        ),
                        for (final task in inbox.slotRequests)
                          SlotRequestCard(
                            key: ValueKey(('slots', task.taskId)),
                            task: task,
                            isReadOnly: isReadOnly,
                          ),
                      ],
                    ],
                  ],
                ),
              ),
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
              fontWeight: OnCueTextStyles.headingWeight,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

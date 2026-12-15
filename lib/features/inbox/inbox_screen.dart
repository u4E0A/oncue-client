import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../workspace/shared_widgets.dart';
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
    final inFlightIds = ref.watch(inFlightTaskActionsProvider);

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
              message: formatFriendlyError(err, fallback: '加载待处理列表失败，请稍后重试'),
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
              OnCueContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                              onTap: () => GoRouter.maybeOf(
                                context,
                              )?.push('/tasks/${t.taskId}'),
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
                          title:
                              '待确认事项（${inbox.teamAApprovals.length + inbox.pendingConfirm.length}）',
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
                            task: task,
                            scopeName:
                                scopesById[task.scopeId]?.name ?? task.scopeId,
                            currentUserId: currentUserId,
                            assigneeName: memberName(task.assigneeId),
                            isReadOnly: isReadOnly,
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (inbox.slotRequests.isNotEmpty) ...[
                        _SectionHeader(
                          icon: Icons.edit_note_outlined,
                          title: '待补充信息（${inbox.slotRequests.length}）',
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
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../task_detail/task_action_dialogs.dart';
import '../task_detail/task_negotiate_dialog.dart';
import '../task_detail/task_pending_diff_card.dart';
import '../workspace/workspace_providers.dart';

class ConflictCard extends ConsumerWidget {
  final String currentUserId;
  const ConflictCard({
    this.currentUserId = '',
    super.key,
    required this.task,
    required this.isReadOnly,
    required this.scopeName,
    this.members = const [],
    this.tasksById = const {},
  });
  final TaskCard task;
  final bool isReadOnly;
  final String scopeName;
  final List<ScopeMember> members;
  final Map<String, TaskCard> tasksById;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final t = task;
    final membersById = {for (final m in members) m.userId: m};
    final canNegotiate =
        !isReadOnly &&
        !t.scopeId.startsWith('personal/') &&
        (t.permissions?.canNegotiate ??
            (currentUserId.isNotEmpty && t.creatorId != currentUserId));
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(t.taskId)),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: _InboxRow(
          summary: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(scopeName, style: OnCueTextStyles.bodyMuted(c)),
              Text(t.title, style: OnCueTextStyles.listTitle(c)),
              const SizedBox(height: 4),
              Text(
                '${formatShortDateTime(t.dueAt, locale: locale, l10n: l10n)} · ${l10n.commonMinutesShort(t.durationMinutes)}',
                style: OnCueTextStyles.monoNum(
                  TextStyle(fontSize: 12, color: c.inkMuted),
                ),
              ),
            ],
          ),
          changes: t.pendingDiff.isNotEmpty
              ? TaskPendingDiffCard(
                  pendingDiff: t.pendingDiff,
                  membersById: membersById,
                  tasksById: tasksById,
                )
              : null,
          actions: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () =>
                    GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                child: Text(l10n.inboxConflictReview),
              ),
              if (canNegotiate)
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => showTaskNegotiateDialog(
                          context: context,
                          task: t,
                          scopeMembers: members,
                          currentUserId: currentUserId,
                        ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 14),
                  label: Text(l10n.taskActionNegotiate),
                ),
              if (!isReadOnly && t.permissions?.canDirectDecline == false)
                Tooltip(
                  message:
                      t.permissions?.declineBlockReason ??
                      l10n.taskDeclineBlockedDefault,
                  child: OutlinedButton(
                    onPressed: null,
                    child: Text(l10n.taskActionCannotDecline),
                  ),
                ),
              if (!isReadOnly && (t.permissions?.canDirectDecline ?? true))
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => showDeclineDialog(context, ref, t),
                  style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                  child: Text(l10n.inboxDecline),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class PendingTaskCard extends ConsumerWidget {
  const PendingTaskCard({
    super.key,
    required this.task,
    required this.isReadOnly,
    required this.scopeName,
    this.members = const [],
    this.tasksById = const {},
    required this.currentUserId,
    required this.assigneeName,
  });
  final TaskCard task;
  final bool isReadOnly;
  final String scopeName;
  final List<ScopeMember> members;
  final Map<String, TaskCard> tasksById;
  final String currentUserId;
  final String assigneeName;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final t = task;
    final membersById = {for (final m in members) m.userId: m};
    final canNegotiate =
        !isReadOnly &&
        !t.scopeId.startsWith('personal/') &&
        (t.permissions?.canNegotiate ??
            (currentUserId.isNotEmpty && t.creatorId != currentUserId));
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(t.taskId)),
    );
    final canDecline = t.permissions?.canDirectDecline ?? true;
    final isIncomingHandoff = t.pendingHandoffTo == currentUserId;
    final acceptLabel = isIncomingHandoff
        ? l10n.inboxAcceptHandoff
        : (t.pendingDiff.isNotEmpty
              ? l10n.inboxConfirmChanges
              : l10n.schedAccept);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: _InboxRow(
          summary: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isIncomingHandoff
                    ? '$scopeName · ${l10n.desktopHandoffFrom(assigneeName)}'
                    : [
                        l10n.inboxAssigneeLine(scopeName, assigneeName),
                        if (t.creatorId != currentUserId &&
                            membersById.containsKey(t.creatorId))
                          l10n.desktopAssignedBy(
                            membersById[t.creatorId]!.displayName,
                          ),
                      ].join(' · '),
                style: TextStyle(fontSize: 11, color: c.inkMuted),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: () =>
                    GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                child: Text(t.title, style: OnCueTextStyles.listTitle(c)),
              ),
              const SizedBox(height: 4),
              Text(
                '${formatShortDateTime(t.dueAt, locale: locale, l10n: l10n)} · ${l10n.commonMinutesShort(t.durationMinutes)}',
                style: OnCueTextStyles.monoNum(
                  TextStyle(fontSize: 12, color: c.inkMuted),
                ),
              ),
            ],
          ),
          changes: t.pendingDiff.isNotEmpty
              ? TaskPendingDiffCard(
                  pendingDiff: t.pendingDiff,
                  membersById: membersById,
                  tasksById: tasksById,
                )
              : null,
          actions: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () =>
                    GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                child: Text(l10n.inboxDetails),
              ),
              if (canNegotiate)
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => showTaskNegotiateDialog(
                          context: context,
                          task: t,
                          scopeMembers: members,
                          currentUserId: currentUserId,
                        ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 14),
                  label: Text(l10n.taskActionNegotiate),
                ),
              if (!isReadOnly && t.permissions?.canDirectDecline == false)
                Tooltip(
                  message:
                      t.permissions?.declineBlockReason ??
                      l10n.taskDeclineBlockedDefault,
                  child: OutlinedButton(
                    onPressed: null,
                    child: Text(l10n.taskActionCannotDecline),
                  ),
                ),
              if (!isReadOnly && canDecline)
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => showDeclineDialog(context, ref, t),
                  style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                  child: Text(l10n.inboxDecline),
                ),
              if (!isReadOnly)
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => performTaskActionWithFeedback(
                          context: context,
                          ref: ref,
                          task: t,
                          action: TaskAction.accept,
                        ),
                  child: Text(acceptLabel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({required this.summary, required this.actions, this.changes});
  final Widget summary, actions;
  final Widget? changes;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            OnCueTextStyles.isDesktopLayout(context) && box.maxWidth >= 660;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: summary),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: Align(alignment: Alignment.topRight, child: actions),
                  ),
                ],
              )
            else ...[
              summary,
              const SizedBox(height: 10),
              actions,
            ],
            if (changes != null) ...[
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: changes),
            ],
          ],
        );
      },
    );
  }
}

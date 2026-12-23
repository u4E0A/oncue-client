import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/workspace_providers.dart';

import 'task_action_dialogs.dart';
import 'task_negotiate_dialog.dart';

class TaskActionsCard extends ConsumerWidget {
  const TaskActionsCard({
    super.key,
    required this.task,
    required this.currentUserId,
    required this.scopeMembers,
  });
  final TaskCard task;
  final String currentUserId;
  final List<ScopeMember> scopeMembers;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final membersMap = {for (final m in scopeMembers) m.userId: m};
    final isPersonal = task.scopeId.startsWith('personal/');
    final isAssignee = task.assigneeId == currentUserId;
    final canAccept = canAcceptTask(task, currentUserId, membersMap);
    final isActionBusy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(task.taskId)),
    );
    final canNegotiate =
        !isPersonal &&
        (task.permissions?.canNegotiate ?? false) &&
        (task.state == TaskState.pendingConfirm ||
            task.state == TaskState.ready ||
            task.state == TaskState.waiting ||
            task.state == TaskState.conflict);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (task.state == TaskState.ready)
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: c.ready),
                onPressed: isActionBusy
                    ? null
                    : () => performTaskActionWithFeedback(
                        context: context,
                        ref: ref,
                        task: task,
                        action: TaskAction.complete,
                      ),
                icon: const Icon(Icons.check, size: 16),
                label: Text(l10n.taskActionComplete),
              ),
            if (task.state == TaskState.done)
              OutlinedButton.icon(
                onPressed: isActionBusy
                    ? null
                    : () => performTaskActionWithFeedback(
                        context: context,
                        ref: ref,
                        task: task,
                        action: TaskAction.undoComplete,
                      ),
                icon: const Icon(Icons.undo, size: 16),
                label: Text(l10n.taskActionUndoComplete),
              ),
            if (task.state == TaskState.pendingConfirm && canAccept)
              FilledButton(
                onPressed: isActionBusy
                    ? null
                    : () => performTaskActionWithFeedback(
                        context: context,
                        ref: ref,
                        task: task,
                        action: TaskAction.accept,
                      ),
                child: Text(
                  task.pendingHandoffTo == currentUserId
                      ? l10n.inboxAcceptHandoff
                      : (task.pendingDiff.isNotEmpty
                            ? l10n.inboxConfirmChanges
                            : l10n.schedAccept),
                ),
              ),
            if (canNegotiate)
              OutlinedButton.icon(
                key: const ValueKey('task-negotiate-btn'),
                onPressed: isActionBusy
                    ? null
                    : () => showTaskNegotiateDialog(
                        context: context,
                        task: task,
                        scopeMembers: scopeMembers,
                        currentUserId: currentUserId,
                      ),
                icon: const Icon(Icons.chat_bubble_outline, size: 15),
                label: Text(l10n.taskActionNegotiate),
              ),
            if (task.state == TaskState.pendingConfirm ||
                task.state == TaskState.conflict)
              (task.permissions?.canDirectDecline ??
                      (isAssignee || task.pendingHandoffTo == currentUserId))
                  ? OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.danger,
                      ),
                      onPressed: isActionBusy
                          ? null
                          : () => showDeclineDialog(context, ref, task),
                      icon: const Icon(Icons.block, size: 15),
                      label: Text(l10n.inboxDecline),
                    )
                  : Tooltip(
                      message:
                          task.permissions?.declineBlockReason ??
                          l10n.taskDeclineBlockedDefault,
                      child: OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.block, size: 15),
                        label: Text(l10n.taskActionCannotDecline),
                      ),
                    ),
            if (task.state == TaskState.cancelledNotice)
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: c.warn),
                onPressed: isActionBusy
                    ? null
                    : () => performTaskActionWithFeedback(
                        context: context,
                        ref: ref,
                        task: task,
                        action: TaskAction.ackCancel,
                      ),
                child: Text(l10n.schedAckCancel),
              ),
            if ((isAssignee || isPersonal) &&
                task.state != TaskState.done &&
                task.state != TaskState.cancelledNotice)
              OutlinedButton.icon(
                onPressed: isActionBusy
                    ? null
                    : () => performTaskActionWithFeedback(
                        context: context,
                        ref: ref,
                        task: task,
                        action: TaskAction.toggleRigidity,
                      ),
                icon: Icon(
                  task.rigidity == Rigidity.hardLock
                      ? Icons.lock
                      : Icons.lock_open_outlined,
                  size: 15,
                ),
                label: Text(
                  task.rigidity == Rigidity.hardLock
                      ? l10n.rigidityLocked
                      : l10n.rigidityNegotiable,
                ),
              ),
            if (!isPersonal &&
                (task.state == TaskState.pendingConfirm ||
                    task.state == TaskState.ready ||
                    task.state == TaskState.waiting))
              OutlinedButton(
                onPressed: isActionBusy
                    ? null
                    : () => showTextInputActionDialog(
                        context: context,
                        ref: ref,
                        task: task,
                        action: TaskAction.requestReschedule,
                        title: l10n.taskActionReschedule,
                        hint: l10n.taskRescheduleHint,
                        fieldKey: 'reason',
                      ),
                child: Text(l10n.taskActionReschedule),
              ),
            if (task.state == TaskState.ready &&
                !isPersonal &&
                scopeMembers.isNotEmpty)
              OutlinedButton(
                onPressed: isActionBusy
                    ? null
                    : () => showCompleteAndRelayDialog(
                        context,
                        ref,
                        task,
                        scopeMembers,
                      ),
                child: Text(l10n.taskActionRelay),
              ),
            if (task.state != TaskState.done &&
                task.state != TaskState.cancelledNotice &&
                (task.permissions?.canCancel ?? true))
              TextButton(
                style: TextButton.styleFrom(foregroundColor: c.danger),
                onPressed: isActionBusy
                    ? null
                    : () async {
                        final ok = await showConfirmDialog(
                          context: context,
                          title: l10n.taskCancelTitle,
                          message: l10n.taskCancelMsg,
                          confirmLabel: l10n.taskCancelConfirm,
                          cancelLabel: l10n.taskCancelKeep,
                          destructive: true,
                        );
                        if (ok && context.mounted) {
                          await performTaskActionWithFeedback(
                            context: context,
                            ref: ref,
                            task: task,
                            action: TaskAction.cancel,
                          );
                        }
                      },
                child: Text(l10n.taskActionCancel),
              ),
          ],
        ),
      ),
    );
  }
}

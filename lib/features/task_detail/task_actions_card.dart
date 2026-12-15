import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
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
                label: const Text('标记完成'),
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
                label: const Text('撤销完成'),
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
                      ? '接受转派'
                      : (task.pendingDiff.isNotEmpty ? '确认变更' : '接受'),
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
                label: const Text('协商调整'),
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
                      label: const Text('拒绝'),
                    )
                  : Tooltip(
                      message:
                          task.permissions?.declineBlockReason ??
                          '当前权限设置不允许直接拒绝',
                      child: OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.block, size: 15),
                        label: const Text('不可拒绝'),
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
                child: const Text('知晓并移出'),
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
                label: Text(task.rigidity == Rigidity.hardLock ? '已锁定' : '可协商'),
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
                        title: '申请改期',
                        hint: '请说明冲突或延后原因…',
                        fieldKey: 'reason',
                      ),
                child: const Text('申请改期'),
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
                child: const Text('完成并交接'),
              ),
            if (task.state != TaskState.done &&
                task.state != TaskState.cancelledNotice &&
                (task.permissions?.canCancel ?? true))
              TextButton(
                style: TextButton.styleFrom(foregroundColor: c.danger),
                onPressed: isActionBusy
                    ? null
                    : () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('确认取消此任务？'),
                            content: const Text('取消后将通知当前负责人并移出活跃排期'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('暂不取消'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: ctx.oncueColors.danger,
                                ),
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('确认取消'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true && context.mounted) {
                          await performTaskActionWithFeedback(
                            context: context,
                            ref: ref,
                            task: task,
                            action: TaskAction.cancel,
                          );
                        }
                      },
                child: const Text('取消任务'),
              ),
          ],
        ),
      ),
    );
  }
}

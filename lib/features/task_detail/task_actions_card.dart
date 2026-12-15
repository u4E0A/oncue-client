import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/workspace_providers.dart';

import 'task_action_dialogs.dart';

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
                onPressed: () => performTaskActionWithFeedback(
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
                onPressed: () => performTaskActionWithFeedback(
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
                onPressed: () => performTaskActionWithFeedback(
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
            if (task.state == TaskState.pendingConfirm ||
                task.state == TaskState.conflict)
              (task.permissions?.canDirectDecline ??
                      (isAssignee || task.pendingHandoffTo == currentUserId))
                  ? OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.danger,
                      ),
                      onPressed: () => showDeclineDialog(context, ref, task),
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
                onPressed: () => performTaskActionWithFeedback(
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
                onPressed: () => performTaskActionWithFeedback(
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
                onPressed: () => showTextInputActionDialog(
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
                onPressed: () => showCompleteAndRelayDialog(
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
                onPressed: () async {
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

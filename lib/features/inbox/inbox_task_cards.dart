import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/workspace_providers.dart';

Future<void> _showDeclineSheet(
  BuildContext context,
  WidgetRef ref,
  TaskCard task,
) async {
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
  if (confirmed == null || !context.mounted) return;
  await performTaskActionWithFeedback(
    context: context,
    ref: ref,
    task: task,
    action: TaskAction.decline,
    payload: {'reason': confirmed},
  );
}

class ConflictCard extends ConsumerWidget {
  const ConflictCard({
    super.key,
    required this.task,
    required this.isReadOnly,
    required this.scopeName,
  });
  final TaskCard task;
  final bool isReadOnly;
  final String scopeName;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final t = task;
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(t.taskId)),
    );
    return Card(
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
              '${formatShortDateTime(t.dueAt)} · ${t.durationMinutes} 分钟 · $scopeName',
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
                      GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                  child: const Text('查看并改期'),
                ),
                if (!isReadOnly && (t.permissions?.canDirectDecline ?? true))
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => _showDeclineSheet(context, ref, t),
                    style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                    child: const Text('拒绝'),
                  ),
              ],
            ),
          ],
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
    required this.currentUserId,
    required this.assigneeName,
  });
  final TaskCard task;
  final bool isReadOnly;
  final String scopeName;
  final String currentUserId;
  final String assigneeName;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final t = task;
    final busy = ref.watch(
      inFlightTaskActionsProvider.select((s) => s.contains(t.taskId)),
    );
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
              '$scopeName · 负责人：$assigneeName',
              style: TextStyle(fontSize: 11, color: c.inkMuted),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () =>
                  GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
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
                      GoRouter.maybeOf(context)?.push('/tasks/${t.taskId}'),
                  child: const Text('详情'),
                ),
                if (!isReadOnly && canDecline)
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => _showDeclineSheet(context, ref, t),
                    style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                    child: const Text('拒绝'),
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
          ],
        ),
      ),
    );
  }
}

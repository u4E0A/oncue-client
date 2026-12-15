import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/workspace_providers.dart';

class MissingSlotsSection extends ConsumerWidget {
  const MissingSlotsSection({
    super.key,
    required this.task,
    required this.isReadOnly,
  });
  final TaskCard task;
  final bool isReadOnly;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final isPersonal = task.scopeId.startsWith('personal/');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '待补充信息',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 8),
            ...task.missingSlots.map(
              (slot) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(slot.label),
                subtitle: Text(slot.requested ? '已向发起人请求补充' : '尚缺该信息'),
                trailing: isReadOnly
                    ? null
                    : Wrap(
                        spacing: 6,
                        children: [
                          if (!isPersonal)
                            TextButton(
                              onPressed: () => performTaskActionWithFeedback(
                                context: context,
                                ref: ref,
                                task: task,
                                action: TaskAction.requestSlotFill,
                                payload: {'slot_id': slot.slotId},
                              ),
                              child: const Text('请发起人补充'),
                            ),
                          FilledButton(
                            onPressed: () async {
                              final ctrl = TextEditingController();
                              final val = await showDialog<String?>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text('补全：${slot.label}'),
                                  content: TextField(controller: ctrl),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('取消'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(ctx)
                                              .pop(ctrl.text.trim()),
                                      child: const Text('填入'),
                                    ),
                                  ],
                                ),
                              );
                              ctrl.dispose();
                              if (val != null &&
                                  val.isNotEmpty &&
                                  context.mounted) {
                                await performTaskActionWithFeedback(
                                  context: context,
                                  ref: ref,
                                  task: task,
                                  action: TaskAction.fillSlot,
                                  payload: {
                                    'slot_id': slot.slotId,
                                    'value': val,
                                    'save_as_fact': !isPersonal,
                                  },
                                );
                              }
                            },
                            child: const Text('补全'),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LinkedFactsSection extends ConsumerWidget {
  const LinkedFactsSection({
    super.key,
    required this.task,
    required this.isReadOnly,
  });
  final TaskCard task;
  final bool isReadOnly;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '关联项目资料',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 8),
            ...task.linkedFacts.map((f) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: f.semanticChangePending ? c.warnSoft : c.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: f.semanticChangePending
                        ? c.warn.withValues(alpha: 0.4)
                        : c.hair,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${f.label} (v${f.version})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: c.ink,
                            ),
                          ),
                        ),
                        if (f.semanticChangePending && !isReadOnly)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.warn,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                            ),
                            onPressed: () async {
                              final api = ref.read(apiClientProvider);
                              if (api == null) return;
                              try {
                                await api.ackFactSemantic(
                                  task.taskId,
                                  f.factId,
                                );
                                if (!context.mounted) return;
                                invalidateWorkspaceData(ref);
                                ref.invalidate(taskDetailProvider(task.taskId));
                              } on ApiProblemException catch (e) {
                                if (context.mounted) {
                                  await showApiErrorOrQuotaDialog(
                                    context: context,
                                    ref: ref,
                                    error: e,
                                  );
                                }
                              }
                            },
                            child: const Text(
                              '确认已核对',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      f.value,
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 12, color: c.ink),
                      ),
                    ),
                    Text(
                      f.definition,
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

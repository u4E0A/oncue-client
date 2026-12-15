import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import 'task_detail_providers.dart';

String _auditActionLabel(String action) {
  return switch (action) {
    'create' => '创建任务',
    'patch' => '编辑详情',
    'accept' => '接受任务',
    'decline' => '直接拒绝',
    'request_reschedule' => '申请改期',
    'complete' => '标记完成',
    'undo_complete' => '撤销完成',
    'handoff' => '转派他人',
    'complete_and_relay' => '完成并交接',
    'toggle_rigidity' => '切换锁定状态',
    'cancel' => '取消任务',
    'ack_cancel' => '知晓取消通知',
    'unassign_member_removed' => '成员移除自动取消指派',
    'fill_slot' => '补充待定信息',
    'request_slot_fill' => '请求补充信息',
    'negotiation_submitted' => '发起协商',
    'negotiation_accept' => '采纳协商建议',
    'negotiation_counter' => '提出替代方案',
    'negotiation_reject' => '维持原安排',
    'negotiation_reassign' => '协商转派',
    'negotiation_release_unassigned' => '转为待指派',
    'negotiation_cancel_task' => '同意取消任务',
    'attachment_added' => '上传附件',
    'attachment_removed' => '删除附件',
    _ => action,
  };
}

class TaskHistorySection extends ConsumerWidget {
  const TaskHistorySection({
    super.key,
    required this.revision,
    required this.sourceText,
  });

  final TaskRevision revision;
  final String? sourceText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final history = ref.watch(taskHistoryProvider(revision));
    final audits = history.asData?.value ?? const <TaskAuditItem>[];
    return Card(
      child: ExpansionTile(
        title: const Text(
          '原始记录与操作日志',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              sourceText ?? '手动创建',
              style: TextStyle(fontSize: 12, color: c.inkSec),
            ),
          ),
          const SizedBox(height: 10),
          ...audits
              .take(10)
              .map(
                (a) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _auditActionLabel(a.action),
                        style: TextStyle(fontSize: 11, color: c.inkMuted),
                      ),
                      Text(
                        formatShortDateTime(a.createdAt),
                        style: OnCueTextStyles.monoNum(
                          TextStyle(fontSize: 11, color: c.inkFaint),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

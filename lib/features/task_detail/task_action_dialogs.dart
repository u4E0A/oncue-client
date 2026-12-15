import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/text_width.dart';
import '../workspace/workspace_providers.dart';

Future<void> showDeclineDialog(
  BuildContext context,
  WidgetRef ref,
  TaskCard task,
) async {
  final ctrl = TextEditingController();
  final reason = await showDialog<String?>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateDialog) => AlertDialog(
        title: const Text('直接拒绝此任务'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: kQuickDeclineReasons
                    .map(
                      (r) => ActionChip(
                        label: Text(r, style: const TextStyle(fontSize: 11)),
                        onPressed: () => setStateDialog(() => ctrl.text = r),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(labelText: '拒绝原因（选填）'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.oncueColors.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('确认拒绝'),
          ),
        ],
      ),
    ),
  );
  ctrl.dispose();
  if (reason == null || !context.mounted) return;
  await performTaskActionWithFeedback(
    context: context,
    ref: ref,
    task: task,
    action: TaskAction.decline,
    payload: {'reason': reason},
  );
}

Future<void> showTextInputActionDialog({
  required BuildContext context,
  required WidgetRef ref,
  required TaskCard task,
  required TaskAction action,
  required String title,
  required String hint,
  required String fieldKey,
}) async {
  final ctrl = TextEditingController();
  final val = await showDialog<String?>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
          child: const Text('提交'),
        ),
      ],
    ),
  );
  ctrl.dispose();
  if (val == null || !context.mounted) return;
  await performTaskActionWithFeedback(
    context: context,
    ref: ref,
    task: task,
    action: action,
    payload: {fieldKey: val.isEmpty ? hint : val},
  );
}

Future<void> showCompleteAndRelayDialog(
  BuildContext context,
  WidgetRef ref,
  TaskCard task,
  List<ScopeMember> members,
) async {
  if (members.isEmpty) return;
  var nextAssignee = members.first.userId;
  final titleCtrl = TextEditingController();
  String? relayError;
  final confirmed = await showDialog<({String assignee, String title})?>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateDialog) {
        final units = visualWidth(titleCtrl.text.trim());
        return AlertDialog(
          title: const Text('完成并交接下一步'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: nextAssignee,
                decoration: const InputDecoration(labelText: '交接给成员'),
                items: members
                    .map(
                      (m) => DropdownMenuItem(
                        value: m.userId,
                        child: Text(m.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setStateDialog(() => nextAssignee = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                maxLength: 30,
                onChanged: (_) => setStateDialog(() => relayError = null),
                decoration: InputDecoration(
                  labelText: '后续任务标题',
                  counterText: '$units/$kMaxTitleVisualUnits',
                ),
              ),
              if (relayError != null) ...[
                const SizedBox(height: 6),
                Text(
                  relayError!,
                  style: TextStyle(fontSize: 12, color: ctx.oncueColors.danger),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final t = titleCtrl.text.trim();
                if (t.isEmpty) {
                  setStateDialog(() => relayError = '请输入后续任务标题');
                  return;
                }
                if (visualWidth(t) > kMaxTitleVisualUnits) {
                  setStateDialog(
                    () => relayError =
                        '标题视觉长度不可超过 $kMaxTitleVisualUnits 单位（约 15 个汉字）',
                  );
                  return;
                }
                Navigator.of(ctx).pop((assignee: nextAssignee, title: t));
              },
              child: const Text('确认交接'),
            ),
          ],
        );
      },
    ),
  );
  titleCtrl.dispose();
  if (confirmed == null || !context.mounted) return;
  await performTaskActionWithFeedback(
    context: context,
    ref: ref,
    task: task,
    action: TaskAction.completeAndRelay,
    payload: {
      'next_assignee_id': confirmed.assignee,
      'next_title': confirmed.title,
    },
  );
}

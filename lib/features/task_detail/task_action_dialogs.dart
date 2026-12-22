import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/text_width.dart';
import '../workspace/workspace_providers.dart';

/// Prompts the user to decline a task with optional quick reasons, and executes
/// [TaskAction.decline] when confirmed.
Future<void> showDeclineDialog(
  BuildContext context,
  WidgetRef ref,
  TaskCard task,
) async {
  final reason = await showDialog<String?>(
    context: context,
    builder: (_) => _DeclineTaskDialog(taskTitle: task.title),
  );
  if (reason == null || !context.mounted) return;
  await performTaskActionWithFeedback(
    context: context,
    ref: ref,
    task: task,
    action: TaskAction.decline,
    payload: {'reason': reason},
  );
}

class _DeclineTaskDialog extends StatefulWidget {
  const _DeclineTaskDialog({required this.taskTitle});

  final String taskTitle;

  @override
  State<_DeclineTaskDialog> createState() => _DeclineTaskDialogState();
}

class _DeclineTaskDialogState extends State<_DeclineTaskDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return AlertDialog(
      title: Text('拒绝「${widget.taskTitle}」'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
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
                        onPressed: () => setState(() => _ctrl.text = r),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ctrl,
                decoration: const InputDecoration(
                  labelText: '拒绝原因（选填，任务将退回发起人）',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: const Text('确认拒绝'),
        ),
      ],
    );
  }
}

/// Prompts for a single-field reason/note and invokes [action] on [task].
Future<void> showTextInputActionDialog({
  required BuildContext context,
  required WidgetRef ref,
  required TaskCard task,
  required TaskAction action,
  required String title,
  required String hint,
  required String fieldKey,
}) async {
  final val = await showDialog<String?>(
    context: context,
    builder: (_) => _TextInputActionDialog(title: title, hint: hint),
  );
  if (val == null || !context.mounted) return;
  await performTaskActionWithFeedback(
    context: context,
    ref: ref,
    task: task,
    action: action,
    payload: {fieldKey: val.isEmpty ? hint : val},
  );
}

class _TextInputActionDialog extends StatefulWidget {
  const _TextInputActionDialog({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  State<_TextInputActionDialog> createState() => _TextInputActionDialogState();
}

class _TextInputActionDialogState extends State<_TextInputActionDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: TextField(
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(hintText: widget.hint),
            onSubmitted: (_) => Navigator.of(context).pop(_ctrl.text.trim()),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: const Text('提交'),
        ),
      ],
    );
  }
}

/// Prompts the user to pick the next assignee and title when completing and
/// relaying a task ([TaskAction.completeAndRelay]).
Future<void> showCompleteAndRelayDialog(
  BuildContext context,
  WidgetRef ref,
  TaskCard task,
  List<ScopeMember> members,
) async {
  if (members.isEmpty) return;
  final confirmed = await showDialog<({String assignee, String title})?>(
    context: context,
    builder: (_) => _CompleteAndRelayDialog(members: members),
  );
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

class _CompleteAndRelayDialog extends StatefulWidget {
  const _CompleteAndRelayDialog({required this.members});

  final List<ScopeMember> members;

  @override
  State<_CompleteAndRelayDialog> createState() =>
      _CompleteAndRelayDialogState();
}

class _CompleteAndRelayDialogState extends State<_CompleteAndRelayDialog> {
  final _titleCtrl = TextEditingController();
  late String _nextAssignee;
  String? _relayError;

  @override
  void initState() {
    super.initState();
    _nextAssignee = widget.members.first.userId;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final t = _titleCtrl.text.trim();
    if (t.isEmpty) {
      setState(() => _relayError = '请输入后续任务标题');
      return;
    }
    if (visualWidth(t) > kMaxTitleVisualUnits) {
      setState(
        () => _relayError = '标题视觉长度不可超过 $kMaxTitleVisualUnits 单位（约 15 个汉字）',
      );
      return;
    }
    Navigator.of(context).pop((assignee: _nextAssignee, title: t));
  }

  @override
  Widget build(BuildContext context) {
    final units = visualWidth(_titleCtrl.text.trim());
    return AlertDialog(
      title: const Text('完成并交接下一步'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _nextAssignee,
                decoration: const InputDecoration(labelText: '交接给成员'),
                items: widget.members
                    .map(
                      (m) => DropdownMenuItem(
                        value: m.userId,
                        child: Text(
                          m.displayName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _nextAssignee = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                autofocus: true,
                maxLength: 30,
                onChanged: (_) => setState(() => _relayError = null),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: '后续任务标题',
                  counterText: '$units/$kMaxTitleVisualUnits',
                ),
              ),
              if (_relayError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _relayError!,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.oncueColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _submit, child: const Text('确认交接')),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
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
    final l10n = context.l10n;
    final c = context.oncueColors;
    return AlertDialog(
      title: Text(l10n.taskDeclineTitle(widget.taskTitle)),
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
                children: localizedQuickDeclineReasons(l10n)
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
                decoration: InputDecoration(
                  labelText: l10n.taskDeclineReasonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: c.danger),
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: Text(l10n.taskDeclineConfirm),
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
    final l10n = context.l10n;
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: Text(l10n.commonSubmit),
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
    final l10n = context.l10n;
    final t = _titleCtrl.text.trim();
    if (t.isEmpty) {
      setState(() => _relayError = l10n.taskRelayTitleEmpty);
      return;
    }
    if (visualWidth(t) > kMaxTitleVisualUnits) {
      setState(() => _relayError = l10n.qcTitleTooLong(kMaxTitleVisualUnits));
      return;
    }
    Navigator.of(context).pop((assignee: _nextAssignee, title: t));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final units = visualWidth(_titleCtrl.text.trim());
    return AlertDialog(
      title: Text(l10n.taskRelayTitle),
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
                decoration: InputDecoration(
                  labelText: l10n.taskRelayAssigneeLabel,
                ),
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
                  labelText: l10n.taskRelayNextTitleLabel,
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.taskRelayConfirm)),
      ],
    );
  }
}

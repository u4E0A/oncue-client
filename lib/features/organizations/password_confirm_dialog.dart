import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';

/// Prompts once for `current_password` before high-risk org operations.
Future<String?> showPasswordConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  bool destructive = false,
}) async {
  return showDialog<String>(
    context: context,
    builder: (_) => _PasswordConfirmDialog(
      title: title,
      message: message,
      destructive: destructive,
    ),
  );
}

class _PasswordConfirmDialog extends StatefulWidget {
  const _PasswordConfirmDialog({
    required this.title,
    required this.message,
    required this.destructive,
  });

  final String title;
  final String message;
  final bool destructive;

  @override
  State<_PasswordConfirmDialog> createState() => _PasswordConfirmDialogState();
}

class _PasswordConfirmDialogState extends State<_PasswordConfirmDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_ctrl.text.isEmpty) return;
    Navigator.of(context).pop(_ctrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.message, style: OnCueTextStyles.bodyMuted(c)),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('org-confirm-password-input'),
              controller: _ctrl,
              obscureText: true,
              autofocus: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.orgPasswordLabel),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('org-confirm-password-submit'),
          style: widget.destructive
              ? FilledButton.styleFrom(backgroundColor: c.danger)
              : null,
          onPressed: _ctrl.text.isEmpty ? null : _submit,
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}

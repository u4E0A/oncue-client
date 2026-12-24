import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';

/// Prompts the user to enter an email verification token and validates it.
class VerifyEmailTokenDialog extends ConsumerStatefulWidget {
  const VerifyEmailTokenDialog({super.key});

  @override
  ConsumerState<VerifyEmailTokenDialog> createState() =>
      _VerifyEmailTokenDialogState();
}

class _VerifyEmailTokenDialogState
    extends ConsumerState<VerifyEmailTokenDialog> {
  final _tokenCtrl = TextEditingController();
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _tokenCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final tok = _tokenCtrl.text.trim();
    if (tok.isEmpty) {
      setState(() => _errorText = context.l10n.authVerifyDialogEmpty);
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      final res = await api.verifyEmail(tok);
      if (mounted) Navigator.of(context).pop(res);
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = localizeApiProblem(e, context.l10n);
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.authVerifyDialogTitle),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _tokenCtrl,
                autofocus: true,
                enabled: !_submitting,
                decoration: InputDecoration(
                  hintText: l10n.authVerifyDialogHint,
                ),
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                onSubmitted: (_) => _submitting ? null : _submit(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: TextStyle(fontSize: 12, color: c.danger),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(
            _submitting
                ? l10n.authVerifyDialogSubmitting
                : l10n.authVerifyDialogConfirm,
          ),
        ),
      ],
    );
  }
}

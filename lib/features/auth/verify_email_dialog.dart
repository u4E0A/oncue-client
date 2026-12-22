import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
      setState(() => _errorText = '请输入邮箱中的验证令牌');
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
          _errorText = e.userMessage;
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return AlertDialog(
      title: const Text('输入邮箱验证令牌'),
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
                decoration: const InputDecoration(hintText: '粘贴邮件中的验证码'),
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
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_submitting ? '验证中…' : '确认验证'),
        ),
      ],
    );
  }
}

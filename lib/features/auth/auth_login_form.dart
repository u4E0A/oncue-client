import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import 'auth_password_reset_views.dart';

class AuthLoginForm extends StatelessWidget {
  const AuthLoginForm({
    super.key,
    required this.usernameController,
    required this.passwordController,
    required this.inviteController,
    required this.obscurePassword,
    required this.submitting,
    required this.onToggleObscure,
    required this.onInviteChanged,
    required this.onForgotPassword,
    required this.onSubmit,
    this.invitePreview,
    this.inviteError,
  });

  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController inviteController;
  final bool obscurePassword;
  final bool submitting;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onInviteChanged;
  final VoidCallback onForgotPassword;
  final VoidCallback onSubmit;
  final InvitePreview? invitePreview;
  final String? inviteError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('auth-username-input'),
          controller: usernameController,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.authUsernameOrEmailLabel,
            prefixIcon: const Icon(Icons.person_outline, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('auth-password-input'),
          controller: passwordController,
          obscureText: obscurePassword,
          decoration: InputDecoration(
            labelText: l10n.authPasswordLabel,
            prefixIcon: const Icon(Icons.lock_outline, size: 18),
            suffixIcon: IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
              ),
            ),
          ),
          onSubmitted: (_) {
            if (!submitting) onSubmit();
          },
        ),
        const SizedBox(height: 12),
        AuthInviteSection(
          controller: inviteController,
          requiredForRegister: false,
          onChanged: onInviteChanged,
          preview: invitePreview,
          inviteError: inviteError,
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: const ValueKey('auth-forgot-password-btn'),
            onPressed: onForgotPassword,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            child: Text(l10n.authForgotPassword),
          ),
        ),
      ],
    );
  }
}

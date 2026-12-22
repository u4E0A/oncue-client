import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import 'auth_password_reset_views.dart';

({String label, Color color, double pct}) _passwordStrength(
  String pw,
  OnCueColors c,
) {
  if (pw.isEmpty) {
    return (label: '', color: c.hair, pct: 0);
  }
  var score = 0;
  if (pw.length >= 6) score += 1;
  if (pw.length >= 10) score += 1;
  if (RegExp(r'[A-Z]').hasMatch(pw) && RegExp(r'[a-z]').hasMatch(pw)) {
    score += 1;
  }
  if (RegExp(r'\d').hasMatch(pw)) score += 1;
  if (RegExp(r'[^a-zA-Z0-9]').hasMatch(pw)) score += 1;
  if (score <= 2) return (label: '弱', color: c.warn, pct: 0.33);
  if (score <= 3) return (label: '中', color: c.brand, pct: 0.66);
  return (label: '强', color: c.ready, pct: 1.0);
}

class AuthRegisterForm extends StatelessWidget {
  const AuthRegisterForm({
    super.key,
    required this.usernameController,
    required this.displayNameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmController,
    required this.inviteController,
    required this.obscurePassword,
    required this.inviteOnly,
    required this.onToggleObscure,
    required this.onPasswordChanged,
    required this.onInviteChanged,
    this.invitePreview,
    this.inviteError,
  });

  final TextEditingController usernameController;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final TextEditingController inviteController;
  final bool obscurePassword;
  final bool inviteOnly;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<String> onInviteChanged;
  final InvitePreview? invitePreview;
  final String? inviteError;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final strength = _passwordStrength(passwordController.text, c);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('auth-username-input'),
          controller: usernameController,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: '账号 ID（@handle，选填）',
            prefixIcon: Icon(Icons.person_outline, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('auth-displayname-input'),
          controller: displayNameController,
          decoration: const InputDecoration(
            labelText: '显示昵称',
            prefixIcon: Icon(Icons.badge_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('auth-email-input'),
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: '绑定邮箱',
            prefixIcon: Icon(Icons.email_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('auth-password-input'),
          controller: passwordController,
          obscureText: obscurePassword,
          onChanged: onPasswordChanged,
          decoration: InputDecoration(
            labelText: '密码',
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
        ),
        if (strength.pct > 0) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: strength.pct,
                    minHeight: 4,
                    color: strength.color,
                    backgroundColor: c.hair,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '密码强度：${strength.label}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: strength.color,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('auth-confirm-input'),
          controller: confirmController,
          obscureText: obscurePassword,
          decoration: const InputDecoration(
            labelText: '确认密码',
            prefixIcon: Icon(Icons.lock_outline, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        AuthInviteSection(
          controller: inviteController,
          requiredForRegister: inviteOnly,
          onChanged: onInviteChanged,
          preview: invitePreview,
          inviteError: inviteError,
        ),
      ],
    );
  }
}

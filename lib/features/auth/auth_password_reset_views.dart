import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({
    super.key,
    required this.message,
    this.isRateLimitError = false,
  });

  final String message;
  final bool isRateLimitError;

  @override
  Widget build(BuildContext context) {
    return OnCueBanner(
      icon: isRateLimitError ? Icons.schedule_outlined : Icons.error_outline,
      tone: isRateLimitError ? OnCueBannerTone.warn : OnCueBannerTone.danger,
      message: message,
      padding: const EdgeInsets.all(10),
    );
  }
}

class AuthInviteSection extends StatelessWidget {
  const AuthInviteSection({
    super.key,
    required this.controller,
    required this.requiredForRegister,
    required this.onChanged,
    this.preview,
    this.inviteError,
  });

  final TextEditingController controller;
  final bool requiredForRegister;
  final ValueChanged<String> onChanged;
  final InvitePreview? preview;
  final String? inviteError;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('auth-invite-input'),
          controller: controller,
          autocorrect: false,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: requiredForRegister ? '团队邀请码（必填）' : '团队邀请码（选填）',
            prefixIcon: const Icon(Icons.link, size: 18),
          ),
        ),
        if (preview != null) ...[
          const SizedBox(height: 8),
          OnCueBanner(
            icon: Icons.group_add_outlined,
            tone: OnCueBannerTone.ready,
            padding: const EdgeInsets.all(10),
            message:
                '将加入团队「${preview!.scopeName}」（由 ${preview!.inviterName} 邀请'
                '${preview!.shadowTaskCount > 0 ? '，可认领 ${preview!.shadowTaskCount} 条任务' : ''}）',
          ),
        ] else if (inviteError != null) ...[
          const SizedBox(height: 8),
          Text(inviteError!, style: TextStyle(fontSize: 11, color: c.danger)),
        ],
      ],
    );
  }
}

class AuthForgotPasswordView extends StatelessWidget {
  const AuthForgotPasswordView({
    super.key,
    required this.smtpConfigured,
    required this.identController,
    required this.submitting,
    required this.isRateLimitError,
    this.forgotResult,
    this.errorText,
    required this.onSubmit,
    required this.onOpenResetView,
    required this.onBackToAuth,
  });

  final bool smtpConfigured;
  final TextEditingController identController;
  final bool submitting;
  final bool isRateLimitError;
  final String? forgotResult;
  final String? errorText;
  final VoidCallback onSubmit;
  final VoidCallback onOpenResetView;
  final VoidCallback onBackToAuth;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text('找回密码', style: OnCueTextStyles.cardTitle(c)),
        const SizedBox(height: 4),
        Text(
          !smtpConfigured
              ? '若站点尚未配置邮件服务，请联系管理员协助重置密码。'
              : '输入你的账号 ID 或绑定邮箱，系统将发送一次性的重置令牌邮件（1 小时内有效）。',
          style: OnCueTextStyles.bodyMuted(c),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('forgot-ident-input'),
          controller: identController,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: '账号 ID 或绑定邮箱',
            prefixIcon: Icon(Icons.person_outline, size: 18),
          ),
          onSubmitted: (_) {
            if (!submitting) onSubmit();
          },
        ),
        if (forgotResult != null) ...[
          const SizedBox(height: 12),
          OnCueBanner(
            icon: Icons.mark_email_read_outlined,
            tone: OnCueBannerTone.ready,
            padding: const EdgeInsets.all(10),
            message: forgotResult!,
          ),
        ],
        if (errorText != null) ...[
          const SizedBox(height: 12),
          AuthErrorBanner(
            message: errorText!,
            isRateLimitError: isRateLimitError,
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('forgot-submit-btn'),
          onPressed: submitting ? null : onSubmit,
          child: Text(submitting ? '发送中…' : '发送重置邮件'),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              key: const ValueKey('forgot-to-reset-btn'),
              onPressed: onOpenResetView,
              child: const Text('输入重置令牌'),
            ),
            TextButton(onPressed: onBackToAuth, child: const Text('返回登录')),
          ],
        ),
      ],
    );
  }
}

class AuthResetPasswordView extends StatelessWidget {
  const AuthResetPasswordView({
    super.key,
    required this.tokenController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.obscurePassword,
    required this.submitting,
    required this.isRateLimitError,
    this.errorText,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onBackToAuth,
  });

  final TextEditingController tokenController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final bool obscurePassword;
  final bool submitting;
  final bool isRateLimitError;
  final String? errorText;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onBackToAuth;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text('重设密码', style: OnCueTextStyles.cardTitle(c)),
        const SizedBox(height: 4),
        Text(
          '粘贴邮件中的重置令牌并设置新密码，重设后其他设备会话会自动失效。',
          style: OnCueTextStyles.bodyMuted(c),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('reset-token-input'),
          controller: tokenController,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: '重置令牌',
            prefixIcon: Icon(Icons.vpn_key_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('reset-password-input'),
          controller: newPasswordController,
          obscureText: obscurePassword,
          decoration: InputDecoration(
            labelText: '新密码（至少 6 位）',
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
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('reset-confirm-input'),
          controller: confirmPasswordController,
          obscureText: obscurePassword,
          decoration: const InputDecoration(
            labelText: '确认新密码',
            prefixIcon: Icon(Icons.lock_outline, size: 18),
          ),
          onSubmitted: (_) {
            if (!submitting) onSubmit();
          },
        ),
        if (errorText != null) ...[
          const SizedBox(height: 12),
          AuthErrorBanner(
            message: errorText!,
            isRateLimitError: isRateLimitError,
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('reset-submit-btn'),
          onPressed: submitting ? null : onSubmit,
          child: Text(submitting ? '提交中…' : '确认重置密码'),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: onBackToAuth, child: const Text('返回登录')),
        ),
      ],
    );
  }
}

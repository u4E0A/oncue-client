import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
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
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('auth-invite-input'),
          controller: controller,
          autocorrect: false,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: requiredForRegister
                ? l10n.authInviteRequired
                : l10n.authInviteOptional,
            prefixIcon: const Icon(Icons.link, size: 18),
          ),
        ),
        if (preview != null) ...[
          const SizedBox(height: 8),
          OnCueBanner(
            icon: Icons.group_add_outlined,
            tone: OnCueBannerTone.ready,
            padding: const EdgeInsets.all(10),
            message: preview!.shadowTaskCount > 0
                ? l10n.authInvitePreviewWithTasks(
                    preview!.scopeName,
                    preview!.inviterName,
                    preview!.shadowTaskCount,
                  )
                : l10n.authInvitePreview(
                    preview!.scopeName,
                    preview!.inviterName,
                  ),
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
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(l10n.authForgotTitle, style: OnCueTextStyles.cardTitle(c)),
        const SizedBox(height: 4),
        Text(
          !smtpConfigured
              ? l10n.authForgotDescNoSmtp
              : l10n.authForgotDescSmtp,
          style: OnCueTextStyles.bodyMuted(c),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('forgot-ident-input'),
          controller: identController,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.authUsernameOrEmailLabel,
            prefixIcon: const Icon(Icons.person_outline, size: 18),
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
          child: Text(submitting ? l10n.authSendingReset : l10n.authSendResetBtn),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              key: const ValueKey('forgot-to-reset-btn'),
              onPressed: onOpenResetView,
              child: Text(l10n.authEnterResetToken),
            ),
            TextButton(
              onPressed: onBackToAuth,
              child: Text(l10n.authBackToSignIn),
            ),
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
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(l10n.authResetTitle, style: OnCueTextStyles.cardTitle(c)),
        const SizedBox(height: 4),
        Text(l10n.authResetDesc, style: OnCueTextStyles.bodyMuted(c)),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('reset-token-input'),
          controller: tokenController,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.authResetTokenLabel,
            prefixIcon: const Icon(Icons.vpn_key_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('reset-password-input'),
          controller: newPasswordController,
          obscureText: obscurePassword,
          decoration: InputDecoration(
            labelText: l10n.authNewPasswordMinLabel,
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
          decoration: InputDecoration(
            labelText: l10n.settingsPwConfirm,
            prefixIcon: const Icon(Icons.lock_outline, size: 18),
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
          child: Text(
            submitting ? l10n.commonSubmitting : l10n.authConfirmResetBtn,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onBackToAuth,
            child: Text(l10n.authBackToSignIn),
          ),
        ),
      ],
    );
  }
}

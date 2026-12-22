import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import 'auth_controller.dart';
import 'auth_login_form.dart';
import 'auth_password_reset_views.dart';
import 'auth_register_form.dart';
import 'verify_email_dialog.dart';

enum _AuthView { auth, forgot, reset }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.initialResetToken});

  final String? initialResetToken;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  _AuthView _view = _AuthView.auth;
  bool _isRegister = false;
  bool _userToggledMode = false;
  bool _obscurePassword = true;
  bool _obscureResetPassword = true;
  bool _submitting = false;
  bool _resendingVerify = false;

  final _usernameCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _inviteCtrl = TextEditingController();

  final _forgotIdentCtrl = TextEditingController();
  final _resetTokenCtrl = TextEditingController();
  final _resetNewPasswordCtrl = TextEditingController();
  final _resetConfirmCtrl = TextEditingController();

  String? _errorText;
  bool _isRateLimitError = false;
  String? _infoBanner;
  String? _forgotResult;
  String? _pendingVerifyIdent;
  String? _pendingVerifyMessage;
  InvitePreview? _invitePreview;
  String? _inviteError;
  Timer? _inviteDebounce;

  @override
  void initState() {
    super.initState();
    final tok = widget.initialResetToken?.trim() ?? '';
    if (tok.isNotEmpty) {
      _view = _AuthView.reset;
      _resetTokenCtrl.text = tok;
    }
  }

  @override
  void didUpdateWidget(AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextTok = widget.initialResetToken?.trim() ?? '';
    if (nextTok.isNotEmpty &&
        nextTok != (oldWidget.initialResetToken?.trim() ?? '')) {
      setState(() {
        _view = _AuthView.reset;
        _resetTokenCtrl.text = nextTok;
        _errorText = null;
      });
    }
  }

  @override
  void dispose() {
    _inviteDebounce?.cancel();
    _usernameCtrl.dispose();
    _displayNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _inviteCtrl.dispose();
    _forgotIdentCtrl.dispose();
    _resetTokenCtrl.dispose();
    _resetNewPasswordCtrl.dispose();
    _resetConfirmCtrl.dispose();
    super.dispose();
  }

  void _onInviteChanged(String raw) {
    _inviteDebounce?.cancel();
    final code = raw.trim();
    if (code.length < 6) {
      setState(() {
        _invitePreview = null;
        _inviteError = null;
      });
      return;
    }
    _inviteDebounce = Timer(const Duration(milliseconds: 250), () async {
      final api = ref.read(apiClientProvider);
      if (api == null) return;
      try {
        final preview = await api.previewInvite(code);
        if (!mounted) return;
        setState(() {
          _invitePreview = preview;
          _inviteError = null;
          if (_displayNameCtrl.text.trim().isEmpty &&
              preview.shadowDisplayName != null) {
            _displayNameCtrl.text = preview.shadowDisplayName!;
          }
        });
      } on ApiProblemException catch (e) {
        if (!mounted) return;
        setState(() {
          _invitePreview = null;
          _inviteError = e.userMessage;
        });
      }
    });
  }

  bool _effectiveRegisterMode({bool? initializedOverride}) {
    final initialized =
        initializedOverride ??
        ref.read(authControllerProvider).capabilities?.initialized ??
        true;
    return !_userToggledMode && !initialized ? true : _isRegister;
  }

  Future<void> _submit() async {
    setState(() {
      _errorText = null;
      _isRateLimitError = false;
      _infoBanner = null;
    });

    final ident = _usernameCtrl.text.trim();
    final pw = _passwordCtrl.text;
    final isRegister = _effectiveRegisterMode();

    if (!isRegister) {
      if (ident.isEmpty || pw.isEmpty) {
        setState(() => _errorText = '请输入账号/邮箱与密码');
        return;
      }
    } else {
      final email = _emailCtrl.text.trim();
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        setState(() => _errorText = '请输入有效的绑定邮箱地址');
        return;
      }
      if (pw.length < 6) {
        setState(() => _errorText = '密码至少需要 6 位');
        return;
      }
      if (pw != _confirmCtrl.text) {
        setState(() => _errorText = '两次输入的密码不一致');
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      final auth = ref.read(authControllerProvider.notifier);
      final invite = _inviteCtrl.text.trim().isEmpty
          ? null
          : _inviteCtrl.text.trim();
      if (!isRegister) {
        await auth.login(
          usernameOrEmail: ident,
          password: pw,
          inviteCode: invite,
        );
        if (!mounted) return;
        GoRouter.maybeOf(context)?.go('/schedule');
      } else {
        final email = _emailCtrl.text.trim();
        final displayName = _displayNameCtrl.text.trim().isNotEmpty
            ? _displayNameCtrl.text.trim()
            : (ident.isNotEmpty ? ident : email.split('@').first);
        final res = await auth.register(
          username: ident.isEmpty ? null : ident,
          displayName: displayName,
          password: pw,
          confirmPassword: _confirmCtrl.text,
          email: email,
          inviteCode: invite,
        );
        if (!mounted) return;
        if (res.verificationRequired ||
            res.sessionToken == null ||
            res.sessionToken!.isEmpty) {
          setState(() {
            _pendingVerifyIdent = res.user.username;
            _pendingVerifyMessage = res.message ?? '账号已创建，请先完成邮箱验证后再登录。';
            _userToggledMode = true;
            _isRegister = false;
            _usernameCtrl.text = res.user.username;
          });
          return;
        }
        GoRouter.maybeOf(context)?.go('/schedule');
      }
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      if (e.code == 'EMAIL_NOT_VERIFIED') {
        setState(() {
          _isRateLimitError = false;
          _pendingVerifyIdent = ident;
          _pendingVerifyMessage = e.userMessage;
        });
      } else {
        setState(() {
          _isRateLimitError = e.isRateLimited;
          _errorText = e.userMessage;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isRateLimitError = false;
        _errorText = formatFriendlyError(e);
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitForgotPassword() async {
    final ident = _forgotIdentCtrl.text.trim();
    if (ident.isEmpty) {
      setState(() => _errorText = '请输入账号 ID 或绑定邮箱');
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _submitting = true;
      _errorText = null;
      _isRateLimitError = false;
      _forgotResult = null;
    });
    try {
      final res = await api.forgotPassword(ident);
      if (!mounted) return;
      setState(() => _forgotResult = res.message);
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() {
        _isRateLimitError = e.isRateLimited;
        _errorText = e.userMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = formatFriendlyError(e, fallback: '发送重置邮件失败'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitResetPassword() async {
    final tok = _resetTokenCtrl.text.trim();
    final newPw = _resetNewPasswordCtrl.text;
    final confirmPw = _resetConfirmCtrl.text;
    if (tok.isEmpty) {
      setState(() => _errorText = '请输入密码重置令牌');
      return;
    }
    if (newPw.length < 6) {
      setState(() => _errorText = '新密码至少需要 6 位');
      return;
    }
    if (newPw != confirmPw) {
      setState(() => _errorText = '两次输入的新密码不一致');
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _submitting = true;
      _errorText = null;
      _isRateLimitError = false;
    });
    try {
      final res = await api.resetPassword(token: tok, newPassword: newPw);
      if (!mounted) return;
      setState(() {
        _resetTokenCtrl.clear();
        _resetNewPasswordCtrl.clear();
        _resetConfirmCtrl.clear();
        _passwordCtrl.clear();
        _confirmCtrl.clear();
        _view = _AuthView.auth;
        _userToggledMode = true;
        _isRegister = false;
        _usernameCtrl.text = res.username;
        _infoBanner = '账号 @${res.username} 密码已重置，请使用新密码登录。';
      });
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() {
        _isRateLimitError = e.isRateLimited;
        _errorText = e.userMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _errorText = formatFriendlyError(e, fallback: '重设密码失败，请检查令牌是否有效'),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resendVerification() async {
    final api = ref.read(apiClientProvider);
    if (api == null || _pendingVerifyIdent == null) return;
    setState(() => _resendingVerify = true);
    try {
      final r = await api.resendVerification(_pendingVerifyIdent!);
      if (!mounted) return;
      setState(() => _pendingVerifyMessage = r.message);
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() {
        _isRateLimitError = e.isRateLimited;
        _errorText = e.userMessage;
      });
    } finally {
      if (mounted) setState(() => _resendingVerify = false);
    }
  }

  Future<void> _openVerifyTokenDialog() async {
    final verified = await showDialog<VerifyEmailResponse>(
      context: context,
      builder: (_) => const VerifyEmailTokenDialog(),
    );
    if (verified != null && mounted) {
      setState(() {
        _pendingVerifyIdent = null;
        _pendingVerifyMessage = null;
        _isRegister = false;
        _userToggledMode = true;
        _usernameCtrl.text = verified.username;
        _infoBanner = '账号 @${verified.username} 的邮箱已完成验证，请输入密码登录。';
      });
    }
  }

  Widget _buildAuthHeader(
    BuildContext context, {
    required String siteName,
    required String siteSubtitle,
    required String? customUrl,
  }) {
    final c = context.oncueColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const CueMark(size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    siteName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  Text(
                    siteSubtitle,
                    style: TextStyle(fontSize: 11, color: c.inkMuted),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () => GoRouter.maybeOf(context)?.go('/instances'),
              icon: const Icon(Icons.swap_horiz, size: 16),
              label: const Text('切换服务器'),
            ),
            const LanguageSwitcherButton(),
          ],
        ),
        if (customUrl != null) ...[
          const SizedBox(height: 6),
          Text(
            customUrl,
            style: OnCueTextStyles.monoNum(
              TextStyle(fontSize: 11, color: c.inkFaint),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final authState = ref.watch(authControllerProvider);
    final defaultServer = ref.watch(defaultServerConfigProvider);
    final activeInstance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final caps = authState.capabilities;
    final initialized = caps?.initialized ?? true;
    final regMode = caps?.registrationMode ?? 'open';
    final effectiveRegister = _effectiveRegisterMode(
      initializedOverride: initialized,
    );
    final regBlocked =
        initialized &&
        effectiveRegister &&
        (regMode == 'closed' ||
            (regMode == 'invite_only' && _inviteCtrl.text.trim().isEmpty));

    final siteName = caps?.site?.siteName.trim().isNotEmpty == true
        ? caps!.site!.siteName.trim()
        : (activeInstance?.displayLabel ?? 'OnCue');
    final siteSubtitle = caps?.site?.siteSubtitle.trim().isNotEmpty == true
        ? caps!.site!.siteSubtitle.trim()
        : '团队协作与日程协调系统';
    final banner = caps?.site?.announcementBanner.trim() ?? '';
    final customUrl =
        (activeInstance != null && activeInstance.baseUrl != defaultServer?.url)
        ? activeInstance.baseUrl
        : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAuthHeader(
                        context,
                        siteName: siteName,
                        siteSubtitle: siteSubtitle,
                        customUrl: customUrl,
                      ),
                      if (banner.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        OnCueBanner(
                          icon: Icons.campaign_outlined,
                          tone: OnCueBannerTone.brand,
                          padding: const EdgeInsets.all(10),
                          message: banner,
                        ),
                      ],
                      if (_view == _AuthView.forgot)
                        AuthForgotPasswordView(
                          smtpConfigured: caps?.smtpConfigured ?? true,
                          identController: _forgotIdentCtrl,
                          submitting: _submitting,
                          isRateLimitError: _isRateLimitError,
                          forgotResult: _forgotResult,
                          errorText: _errorText,
                          onSubmit: _submitForgotPassword,
                          onOpenResetView: () => setState(() {
                            _view = _AuthView.reset;
                            _errorText = null;
                          }),
                          onBackToAuth: () => setState(() {
                            _view = _AuthView.auth;
                            _errorText = null;
                          }),
                        )
                      else if (_view == _AuthView.reset)
                        AuthResetPasswordView(
                          tokenController: _resetTokenCtrl,
                          newPasswordController: _resetNewPasswordCtrl,
                          confirmPasswordController: _resetConfirmCtrl,
                          obscurePassword: _obscureResetPassword,
                          submitting: _submitting,
                          isRateLimitError: _isRateLimitError,
                          errorText: _errorText,
                          onToggleObscure: () => setState(
                            () =>
                                _obscureResetPassword = !_obscureResetPassword,
                          ),
                          onSubmit: _submitResetPassword,
                          onBackToAuth: () => setState(() {
                            _view = _AuthView.auth;
                            _errorText = null;
                          }),
                        )
                      else ...[
                        if (!initialized) ...[
                          const SizedBox(height: 12),
                          const OnCueBanner(
                            icon: Icons.admin_panel_settings_outlined,
                            tone: OnCueBannerTone.brand,
                            padding: EdgeInsets.all(10),
                            message: '首次使用：请注册首个系统管理员账号',
                          ),
                        ],
                        if (_infoBanner != null) ...[
                          const SizedBox(height: 12),
                          OnCueBanner(
                            icon: Icons.check_circle_outline,
                            tone: OnCueBannerTone.ready,
                            padding: const EdgeInsets.all(10),
                            message: _infoBanner!,
                          ),
                        ],
                        if (_pendingVerifyMessage != null) ...[
                          const SizedBox(height: 12),
                          _PendingVerificationBox(
                            message: _pendingVerifyMessage!,
                            resending: _resendingVerify,
                            onResend: _resendVerification,
                            onOpenVerifyDialog: _openVerifyTokenDialog,
                          ),
                        ],
                        const SizedBox(height: 16),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('登录'),
                            ),
                            ButtonSegment<bool>(value: true, label: Text('注册')),
                          ],
                          selected: {effectiveRegister},
                          onSelectionChanged: (sel) {
                            setState(() {
                              _userToggledMode = true;
                              _isRegister = sel.first;
                              _errorText = null;
                              _isRateLimitError = false;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        if (effectiveRegister)
                          AuthRegisterForm(
                            usernameController: _usernameCtrl,
                            displayNameController: _displayNameCtrl,
                            emailController: _emailCtrl,
                            passwordController: _passwordCtrl,
                            confirmController: _confirmCtrl,
                            inviteController: _inviteCtrl,
                            obscurePassword: _obscurePassword,
                            inviteOnly: regMode == 'invite_only',
                            onToggleObscure: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            onPasswordChanged: (_) => setState(() {}),
                            onInviteChanged: _onInviteChanged,
                            invitePreview: _invitePreview,
                            inviteError: _inviteError,
                          )
                        else
                          AuthLoginForm(
                            usernameController: _usernameCtrl,
                            passwordController: _passwordCtrl,
                            inviteController: _inviteCtrl,
                            obscurePassword: _obscurePassword,
                            submitting: _submitting,
                            onToggleObscure: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            onInviteChanged: _onInviteChanged,
                            invitePreview: _invitePreview,
                            inviteError: _inviteError,
                            onForgotPassword: () => setState(() {
                              _forgotIdentCtrl.text = _usernameCtrl.text.trim();
                              _forgotResult = null;
                              _errorText = null;
                              _view = _AuthView.forgot;
                            }),
                            onSubmit: _submit,
                          ),
                        if (authState.errorMessage != null &&
                            _errorText == null) ...[
                          const SizedBox(height: 12),
                          Text(
                            authState.errorMessage!,
                            style: TextStyle(fontSize: 12, color: c.warn),
                          ),
                        ],
                        if (_errorText != null) ...[
                          const SizedBox(height: 12),
                          AuthErrorBanner(
                            message: _errorText!,
                            isRateLimitError: _isRateLimitError,
                          ),
                        ],
                        if (regBlocked) ...[
                          const SizedBox(height: 10),
                          Text(
                            regMode == 'closed'
                                ? '当前服务器已关闭注册，请联系管理员'
                                : '当前服务器仅支持凭邀请码注册',
                            style: TextStyle(fontSize: 12, color: c.warn),
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          key: const ValueKey('auth-submit-btn'),
                          onPressed: (_submitting || regBlocked)
                              ? null
                              : _submit,
                          child: Text(
                            _submitting
                                ? '提交中…'
                                : (effectiveRegister ? '创建账号' : '立即登录'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingVerificationBox extends StatelessWidget {
  const _PendingVerificationBox({
    required this.message,
    required this.resending,
    required this.onResend,
    required this.onOpenVerifyDialog,
  });

  final String message;
  final bool resending;
  final VoidCallback onResend;
  final VoidCallback onOpenVerifyDialog;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.warnSoft,
        borderRadius: BorderRadius.circular(OnCueTokens.radiusMd),
        border: Border.all(color: c.warnBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '等待邮箱验证',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.warn,
            ),
          ),
          const SizedBox(height: 4),
          Text(message, style: TextStyle(fontSize: 12, color: c.warn)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: resending ? null : onResend,
                child: Text(resending ? '重发中…' : '重发验证邮件'),
              ),
              TextButton(
                onPressed: onOpenVerifyDialog,
                child: const Text('输入验证令牌'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

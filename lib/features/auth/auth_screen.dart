import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import 'auth_controller.dart';

enum _AuthView { auth, forgot, reset }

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
            _pendingVerifyMessage =
                res.message ?? '账号已创建，请先完成邮箱验证后再登录。';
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
      setState(() {
        _forgotResult = res.message;
      });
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

  Future<void> _openVerifyTokenDialog() async {
    final tokenCtrl = TextEditingController();
    final verified = await showDialog<VerifyEmailResponse>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('输入邮箱验证令牌'),
        content: TextField(
          controller: tokenCtrl,
          decoration: const InputDecoration(hintText: '粘贴邮件中的验证码'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              final tok = tokenCtrl.text.trim();
              if (tok.isEmpty) return;
              final api = ref.read(apiClientProvider);
              if (api == null) return;
              try {
                final res = await api.verifyEmail(tok);
                if (ctx.mounted) Navigator.of(ctx).pop(res);
              } on ApiProblemException catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(e.userMessage)),
                  );
                }
              }
            },
            child: const Text('确认验证'),
          ),
        ],
      ),
    );
    tokenCtrl.dispose();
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

  Widget _buildErrorBox(OnCueColors c, String message) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _isRateLimitError ? c.warnSoft : c.dangerSoft,
        borderRadius: BorderRadius.circular(10),
        border: _isRateLimitError
            ? Border.all(color: c.warn.withValues(alpha: 0.35))
            : null,
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 12,
          color: _isRateLimitError ? c.warn : c.danger,
        ),
      ),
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
    final strength = effectiveRegister
        ? _passwordStrength(_passwordCtrl.text, c)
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
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: c.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                GoRouter.maybeOf(context)?.go('/instances'),
                            icon: const Icon(Icons.swap_horiz, size: 16),
                            label: const Text('切换服务器'),
                          ),
                        ],
                      ),
                      if (activeInstance != null &&
                          activeInstance.baseUrl != defaultServer?.url) ...[
                        const SizedBox(height: 6),
                        Text(
                          activeInstance.baseUrl,
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 11, color: c.inkFaint),
                          ),
                        ),
                      ],
                      if (banner.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: c.brandSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.brandBorder),
                          ),
                          child: Text(
                            banner,
                            style: TextStyle(fontSize: 12, color: c.brandHover),
                          ),
                        ),
                      ],
                      if (_view == _AuthView.forgot) ...[
                        const SizedBox(height: 16),
                        Text(
                          '找回密码',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          caps != null && !caps.smtpConfigured
                              ? '若站点尚未配置邮件服务，请联系管理员协助重置密码。'
                              : '输入你的账号 ID 或绑定邮箱，系统将发送一次性的重置令牌邮件（1 小时内有效）。',
                          style: TextStyle(fontSize: 12, color: c.inkMuted),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const ValueKey('forgot-ident-input'),
                          controller: _forgotIdentCtrl,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: '账号 ID 或绑定邮箱',
                            prefixIcon: Icon(Icons.person_outline, size: 18),
                          ),
                          onSubmitted: (_) {
                            if (!_submitting) _submitForgotPassword();
                          },
                        ),
                        if (_forgotResult != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: c.readySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _forgotResult!,
                              style: TextStyle(fontSize: 12, color: c.ready),
                            ),
                          ),
                        ],
                        if (_errorText != null) ...[
                          const SizedBox(height: 12),
                          _buildErrorBox(c, _errorText!),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          key: const ValueKey('forgot-submit-btn'),
                          onPressed:
                              _submitting ? null : _submitForgotPassword,
                          child: Text(_submitting ? '发送中…' : '发送重置邮件'),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              key: const ValueKey('forgot-to-reset-btn'),
                              onPressed: () => setState(() {
                                _view = _AuthView.reset;
                                _errorText = null;
                              }),
                              child: const Text('输入重置令牌'),
                            ),
                            TextButton(
                              onPressed: () => setState(() {
                                _view = _AuthView.auth;
                                _errorText = null;
                              }),
                              child: const Text('返回登录'),
                            ),
                          ],
                        ),
                      ] else if (_view == _AuthView.reset) ...[
                        const SizedBox(height: 16),
                        Text(
                          '重设密码',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '粘贴邮件中的重置令牌并设置新密码，重设后其他设备会话会自动失效。',
                          style: TextStyle(fontSize: 12, color: c.inkMuted),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const ValueKey('reset-token-input'),
                          controller: _resetTokenCtrl,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: '重置令牌',
                            prefixIcon: Icon(Icons.vpn_key_outlined, size: 18),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('reset-password-input'),
                          controller: _resetNewPasswordCtrl,
                          obscureText: _obscureResetPassword,
                          decoration: InputDecoration(
                            labelText: '新密码（至少 6 位）',
                            prefixIcon: const Icon(Icons.lock_outline, size: 18),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscureResetPassword =
                                    !_obscureResetPassword,
                              ),
                              icon: Icon(
                                _obscureResetPassword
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
                          controller: _resetConfirmCtrl,
                          obscureText: _obscureResetPassword,
                          decoration: const InputDecoration(
                            labelText: '确认新密码',
                            prefixIcon: Icon(Icons.lock_outline, size: 18),
                          ),
                          onSubmitted: (_) {
                            if (!_submitting) _submitResetPassword();
                          },
                        ),
                        if (_errorText != null) ...[
                          const SizedBox(height: 12),
                          _buildErrorBox(c, _errorText!),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          key: const ValueKey('reset-submit-btn'),
                          onPressed:
                              _submitting ? null : _submitResetPassword,
                          child: Text(_submitting ? '提交中…' : '确认重置密码'),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => setState(() {
                              _view = _AuthView.auth;
                              _errorText = null;
                            }),
                            child: const Text('返回登录'),
                          ),
                        ),
                      ] else ...[
                        if (!initialized) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: c.brandSoft,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: c.brandBorder),
                            ),
                            child: Text(
                              '首次使用：请注册首个系统管理员账号',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.brandHover,
                              ),
                            ),
                          ),
                        ],
                        if (_infoBanner != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: c.readySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _infoBanner!,
                              style: TextStyle(fontSize: 12, color: c.ready),
                            ),
                          ),
                        ],
                        if (_pendingVerifyMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: c.warnSoft,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: c.warn.withValues(alpha: 0.35),
                              ),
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
                                Text(
                                  _pendingVerifyMessage!,
                                  style: TextStyle(fontSize: 12, color: c.warn),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    TextButton(
                                      onPressed: _resendingVerify
                                          ? null
                                          : () async {
                                              final api = ref.read(
                                                apiClientProvider,
                                              );
                                              if (api == null ||
                                                  _pendingVerifyIdent == null) {
                                                return;
                                              }
                                              setState(
                                                () => _resendingVerify = true,
                                              );
                                              try {
                                                final r = await api
                                                    .resendVerification(
                                                      _pendingVerifyIdent!,
                                                    );
                                                if (!mounted) return;
                                                setState(
                                                  () => _pendingVerifyMessage =
                                                      r.message,
                                                );
                                              } on ApiProblemException catch (
                                                e
                                              ) {
                                                if (!mounted) return;
                                                setState(() {
                                                  _isRateLimitError =
                                                      e.isRateLimited;
                                                  _errorText = e.userMessage;
                                                });
                                              } finally {
                                                if (mounted) {
                                                  setState(
                                                    () => _resendingVerify =
                                                        false,
                                                  );
                                                }
                                              }
                                            },
                                      child: Text(
                                        _resendingVerify ? '重发中…' : '重发验证邮件',
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _openVerifyTokenDialog,
                                      child: const Text('输入验证令牌'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('登录'),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('注册'),
                            ),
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
                        TextField(
                          key: const ValueKey('auth-username-input'),
                          controller: _usernameCtrl,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: effectiveRegister
                                ? '账号 ID（@handle，选填）'
                                : '账号 ID 或绑定邮箱',
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              size: 18,
                            ),
                          ),
                        ),
                        if (effectiveRegister) ...[
                          const SizedBox(height: 12),
                          TextField(
                            key: const ValueKey('auth-displayname-input'),
                            controller: _displayNameCtrl,
                            decoration: const InputDecoration(
                              labelText: '显示昵称',
                              prefixIcon: Icon(Icons.badge_outlined, size: 18),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            key: const ValueKey('auth-email-input'),
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: '绑定邮箱',
                              prefixIcon: Icon(Icons.email_outlined, size: 18),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('auth-password-input'),
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          onChanged: effectiveRegister
                              ? (_) => setState(() {})
                              : null,
                          decoration: InputDecoration(
                            labelText: '密码',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              size: 18,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18,
                              ),
                            ),
                          ),
                          onSubmitted: (_) {
                            if (!effectiveRegister && !_submitting) {
                              _submit();
                            }
                          },
                        ),
                        if (effectiveRegister &&
                            strength != null &&
                            strength.pct > 0) ...[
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
                        if (effectiveRegister) ...[
                          const SizedBox(height: 12),
                          TextField(
                            key: const ValueKey('auth-confirm-input'),
                            controller: _confirmCtrl,
                            obscureText: _obscurePassword,
                            decoration: const InputDecoration(
                              labelText: '确认密码',
                              prefixIcon: Icon(Icons.lock_outline, size: 18),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('auth-invite-input'),
                          controller: _inviteCtrl,
                          autocorrect: false,
                          onChanged: _onInviteChanged,
                          decoration: InputDecoration(
                            labelText:
                                regMode == 'invite_only' && effectiveRegister
                                ? '团队邀请码（必填）'
                                : '团队邀请码（选填）',
                            prefixIcon: const Icon(Icons.link, size: 18),
                          ),
                        ),
                        if (_invitePreview != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: c.readySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '将加入团队「${_invitePreview!.scopeName}」（由 ${_invitePreview!.inviterName} 邀请'
                              '${_invitePreview!.shadowTaskCount > 0 ? '，可认领 ${_invitePreview!.shadowTaskCount} 条任务' : ''}）',
                              style: TextStyle(fontSize: 12, color: c.ready),
                            ),
                          ),
                        ] else if (_inviteError != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _inviteError!,
                            style: TextStyle(fontSize: 11, color: c.danger),
                          ),
                        ],
                        if (!effectiveRegister) ...[
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: const ValueKey('auth-forgot-password-btn'),
                              onPressed: () => setState(() {
                                _forgotIdentCtrl.text =
                                    _usernameCtrl.text.trim();
                                _forgotResult = null;
                                _errorText = null;
                                _view = _AuthView.forgot;
                              }),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                              ),
                              child: const Text('忘记密码？'),
                            ),
                          ),
                        ],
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
                          _buildErrorBox(c, _errorText!),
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
                          onPressed:
                              (_submitting || regBlocked) ? null : _submit,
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

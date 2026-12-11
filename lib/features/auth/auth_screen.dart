import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import 'auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isRegister = false;
  bool _userToggledMode = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _resendingVerify = false;

  final _usernameCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _inviteCtrl = TextEditingController();

  String? _errorText;
  bool _isRateLimitError = false;
  String? _infoBanner;
  String? _pendingVerifyIdent;
  String? _pendingVerifyMessage;
  InvitePreview? _invitePreview;
  String? _inviteError;
  Timer? _inviteDebounce;

  @override
  void dispose() {
    _inviteDebounce?.cancel();
    _usernameCtrl.dispose();
    _displayNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _inviteCtrl.dispose();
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
        context.go('/schedule');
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
        context.go('/schedule');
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
                            onPressed: () => context.go('/instances'),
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
                                            } on ApiProblemException catch (e) {
                                              if (!mounted) return;
                                              setState(() {
                                                _isRateLimitError =
                                                    e.isRateLimited;
                                                _errorText = e.userMessage;
                                              });
                                            } finally {
                                              if (mounted) {
                                                setState(
                                                  () => _resendingVerify = false,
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
                          ButtonSegment<bool>(value: false, label: Text('登录')),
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
                        decoration: InputDecoration(
                          labelText: '密码',
                          prefixIcon: const Icon(Icons.lock_outline, size: 18),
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
                          labelText: regMode == 'invite_only' && effectiveRegister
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
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _isRateLimitError ? c.warnSoft : c.dangerSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: _isRateLimitError
                                ? Border.all(
                                    color: c.warn.withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                          child: Text(
                            _errorText!,
                            style: TextStyle(
                              fontSize: 12,
                              color: _isRateLimitError ? c.warn : c.danger,
                            ),
                          ),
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
                      const SizedBox(height: 18),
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

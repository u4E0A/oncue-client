import 'package:material_ui/material_ui.dart';

import '../../core/theme/oncue_theme.dart';

class SecurityPasswordSection extends StatefulWidget {
  const SecurityPasswordSection({
    super.key,
    required this.currentPasswordController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.isOffline,
    required this.changingPassword,
    required this.expanded,
    required this.revokeOtherSessions,
    required this.onToggleExpanded,
    required this.onRevokeOtherSessionsChanged,
    required this.onSubmit,
  });

  final TextEditingController currentPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final bool isOffline;
  final bool changingPassword;
  final bool expanded;
  final bool revokeOtherSessions;
  final VoidCallback onToggleExpanded;
  final ValueChanged<bool> onRevokeOtherSessionsChanged;
  final VoidCallback onSubmit;

  @override
  State<SecurityPasswordSection> createState() =>
      _SecurityPasswordSectionState();
}

class _SecurityPasswordSectionState extends State<SecurityPasswordSection> {
  bool _obscureCurrentPw = true;
  bool _obscureNewPw = true;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final disabled = widget.isOffline || widget.changingPassword;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const ValueKey('toggle-change-password-btn'),
          borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
          onTap: widget.isOffline ? null : widget.onToggleExpanded,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(Icons.lock_outline, size: 16, color: c.inkSec),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '修改登录密码',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                ),
                Icon(
                  widget.expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: c.inkMuted,
                ),
              ],
            ),
          ),
        ),
        if (widget.expanded) ...[
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('current-password-input'),
            controller: widget.currentPasswordController,
            enabled: !disabled,
            obscureText: _obscureCurrentPw,
            decoration: InputDecoration(
              labelText: '当前密码',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureCurrentPw
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                ),
                onPressed: () =>
                    setState(() => _obscureCurrentPw = !_obscureCurrentPw),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('new-password-input'),
            controller: widget.newPasswordController,
            enabled: !disabled,
            obscureText: _obscureNewPw,
            decoration: InputDecoration(
              labelText: '新密码（至少 6 位）',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNewPw
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                ),
                onPressed: () => setState(() => _obscureNewPw = !_obscureNewPw),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('confirm-new-password-input'),
            controller: widget.confirmPasswordController,
            enabled: !disabled,
            obscureText: _obscureNewPw,
            decoration: const InputDecoration(labelText: '确认新密码'),
          ),
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: widget.revokeOtherSessions,
            onChanged: disabled
                ? null
                : (v) => widget.onRevokeOtherSessionsChanged(v ?? true),
            title: const Text('修改后同时注销其他设备会话', style: TextStyle(fontSize: 12)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              key: const ValueKey('submit-change-password-btn'),
              onPressed: disabled ? null : widget.onSubmit,
              child: Text(widget.changingPassword ? '提交中…' : '确认修改密码'),
            ),
          ),
        ],
      ],
    );
  }
}

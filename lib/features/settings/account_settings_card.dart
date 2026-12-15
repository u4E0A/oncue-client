import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../billing/quota_limit_dialog.dart';
import 'session_settings_card.dart';

String _formatMinutes(int minutes) {
  final clamped = minutes.clamp(0, 1439);
  final h = (clamped ~/ 60).toString().padLeft(2, '0');
  final m = (clamped % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

class AccountSettingsCard extends ConsumerStatefulWidget {
  const AccountSettingsCard({super.key});

  @override
  ConsumerState<AccountSettingsCard> createState() =>
      _AccountSettingsCardState();
}

class _AccountSettingsCardState extends ConsumerState<AccountSettingsCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _displayNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  final _currentPwCtrl = TextEditingController();
  final _newPwCtrl = TextEditingController();
  final _confirmPwCtrl = TextEditingController();

  bool _showPasswordForm = false;
  bool _obscureCurrentPw = true;
  bool _obscureNewPw = true;
  bool _revokeOtherSessions = true;

  bool _savingProfile = false;
  bool _changingPassword = false;
  bool _savingPrefs = false;

  bool _profileDirty = false;
  bool _prefsDirty = false;
  String? _lastSyncedSig;

  String _workPreset = 'STANDARD_9_18';
  int _workStartMin = 540;
  int _workEndMin = 1080;
  bool _quietHoursEnabled = false;
  int _quietStartMin = 22 * 60;
  int _quietEndMin = 8 * 60;
  int _cooldownMinutes = 240;
  String _timezone = 'Asia/Shanghai';

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    if (user != null) {
      _syncFromUser(user, force: true);
    }
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _currentPwCtrl.dispose();
    _newPwCtrl.dispose();
    _confirmPwCtrl.dispose();
    super.dispose();
  }

  String _signatureFor(User user) {
    final p = user.preferences;
    return [
      user.userId,
      user.username,
      user.displayName,
      user.email ?? '',
      p.workPreset,
      p.workStartMin,
      p.workEndMin,
      p.quietStartMin,
      p.quietEndMin,
      p.cooldownMinutes,
      p.timezone,
    ].join('|');
  }

  void _syncFromUser(User user, {bool force = false}) {
    final sig = _signatureFor(user);
    if (!force && sig == _lastSyncedSig) return;
    _lastSyncedSig = sig;
    if (force || !_profileDirty) {
      _displayNameCtrl.text = user.displayName;
      _usernameCtrl.text = user.username;
      _emailCtrl.text = user.email ?? '';
    }
    if (force || !_prefsDirty) {
      final p = user.preferences;
      _workPreset = p.workPreset;
      _workStartMin = p.workStartMin;
      _workEndMin = p.workEndMin;
      _quietHoursEnabled = p.quietStartMin != null && p.quietEndMin != null;
      _quietStartMin = p.quietStartMin ?? 22 * 60;
      _quietEndMin = p.quietEndMin ?? 8 * 60;
      _cooldownMinutes = p.cooldownMinutes;
      _timezone = p.timezone;
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveProfile(User user) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final displayName = _displayNameCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (displayName.isEmpty || displayName.length > 40) {
      _showSnack('显示名称需为 1–40 个字符');
      return;
    }
    if (username.isEmpty || username.length > 32) {
      _showSnack('用户名需为 1–32 个字符');
      return;
    }
    final hadEmail = (user.email ?? '').trim().isNotEmpty;
    setState(() => _savingProfile = true);
    try {
      final updated = await api.updateProfile(
        displayName: displayName,
        username: username,
        email: email.isEmpty ? null : email,
        clearEmail: hadEmail && email.isEmpty,
      );
      _profileDirty = false;
      ref.read(authControllerProvider.notifier).updateUser(updated);
      _showSnack('个人资料已保存');
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _submitChangePassword() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final currentPw = _currentPwCtrl.text;
    final newPw = _newPwCtrl.text;
    final confirmPw = _confirmPwCtrl.text;
    if (currentPw.isEmpty) {
      _showSnack('请输入当前密码');
      return;
    }
    if (newPw.length < 6) {
      _showSnack('新密码至少需要 6 位字符');
      return;
    }
    if (newPw != confirmPw) {
      _showSnack('两次输入的新密码不一致');
      return;
    }
    setState(() => _changingPassword = true);
    try {
      final revoked = await api.changePassword(
        currentPassword: currentPw,
        newPassword: newPw,
        revokeOtherSessions: _revokeOtherSessions,
      );
      _currentPwCtrl.clear();
      _newPwCtrl.clear();
      _confirmPwCtrl.clear();
      ref.invalidate(sessionsProvider);
      if (mounted) {
        setState(() => _showPasswordForm = false);
      }
      _showSnack(
        revoked > 0 ? '密码已更新，并已注销 $revoked 个其他设备会话' : '密码已更新',
      );
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _changingPassword = false);
    }
  }

  Future<void> _pickMinutes({
    required int currentMinutes,
    required ValueChanged<int> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (currentMinutes ~/ 60).clamp(0, 23),
        minute: (currentMinutes % 60).clamp(0, 59),
      ),
    );
    if (picked == null || !mounted) return;
    onPicked(picked.hour * 60 + picked.minute);
  }

  Future<void> _savePreferences() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    if (_workEndMin <= _workStartMin) {
      _showSnack('工作结束时间需晚于开始时间');
      return;
    }
    setState(() => _savingPrefs = true);
    try {
      final payload = <String, dynamic>{
        'work_preset': _workPreset,
        'work_start_min': _workStartMin,
        'work_end_min': _workEndMin,
        'cooldown_minutes': _cooldownMinutes,
        'timezone': _timezone,
        if (_quietHoursEnabled) ...{
          'quiet_start_min': _quietStartMin,
          'quiet_end_min': _quietEndMin,
          'clear_quiet_hours': false,
        } else
          'clear_quiet_hours': true,
      };
      final updated = await api.patchPreferences(payload);
      _prefsDirty = false;
      ref.read(authControllerProvider.notifier).updateUser(updated);
      _showSnack('作息与排期偏好已保存');
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _savingPrefs = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    if (user == null) {
      return const SizedBox.shrink();
    }
    _syncFromUser(user);
    final isOffline = auth.isOfflineSession;

    final cooldownOptions = <int>{60, 120, 240, 480, _cooldownMinutes}.toList()
      ..sort();
    final timezoneOptions = <String>[
      if (!kIanaTimezoneOptions.contains(_timezone)) _timezone,
      ...kIanaTimezoneOptions,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '账号资料与排期偏好',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const Spacer(),
                if (isOffline)
                  Text(
                    '离线模式只读',
                    style: TextStyle(fontSize: 11, color: c.warn),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('profile-display-name-input'),
              controller: _displayNameCtrl,
              enabled: !isOffline && !_savingProfile,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: '显示名称',
                counterText: '',
              ),
              onChanged: (_) => _profileDirty = true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('profile-username-input'),
                    controller: _usernameCtrl,
                    enabled: !isOffline && !_savingProfile,
                    maxLength: 32,
                    decoration: const InputDecoration(
                      labelText: '用户名',
                      counterText: '',
                    ),
                    onChanged: (_) => _profileDirty = true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const ValueKey('profile-email-input'),
                    controller: _emailCtrl,
                    enabled: !isOffline && !_savingProfile,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: '邮箱（可选）',
                      hintText: '留空可移除绑定',
                    ),
                    onChanged: (_) => _profileDirty = true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                key: const ValueKey('save-profile-btn'),
                onPressed: isOffline || _savingProfile
                    ? null
                    : () => _saveProfile(user),
                child: Text(_savingProfile ? '保存中…' : '保存个人资料'),
              ),
            ),
            Divider(height: 24, color: c.hair),
            InkWell(
              key: const ValueKey('toggle-change-password-btn'),
              borderRadius: BorderRadius.circular(8),
              onTap: isOffline
                  ? null
                  : () => setState(
                        () => _showPasswordForm = !_showPasswordForm,
                      ),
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
                      _showPasswordForm
                          ? Icons.expand_less
                          : Icons.expand_more,
                      size: 18,
                      color: c.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
            if (_showPasswordForm) ...[
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('current-password-input'),
                controller: _currentPwCtrl,
                enabled: !isOffline && !_changingPassword,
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
                    onPressed: () => setState(
                      () => _obscureCurrentPw = !_obscureCurrentPw,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('new-password-input'),
                controller: _newPwCtrl,
                enabled: !isOffline && !_changingPassword,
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
                    onPressed: () => setState(
                      () => _obscureNewPw = !_obscureNewPw,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('confirm-new-password-input'),
                controller: _confirmPwCtrl,
                enabled: !isOffline && !_changingPassword,
                obscureText: _obscureNewPw,
                decoration: const InputDecoration(labelText: '确认新密码'),
              ),
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: _revokeOtherSessions,
                onChanged: isOffline || _changingPassword
                    ? null
                    : (v) => setState(() => _revokeOtherSessions = v ?? true),
                title: const Text(
                  '修改后同时注销其他设备会话',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  key: const ValueKey('submit-change-password-btn'),
                  onPressed: isOffline || _changingPassword
                      ? null
                      : _submitChangePassword,
                  child: Text(_changingPassword ? '提交中…' : '确认修改密码'),
                ),
              ),
            ],
            Divider(height: 24, color: c.hair),
            Text(
              '工作时段与作息偏好',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('标准 (09:00–18:00)'),
                  selected: _workPreset == 'STANDARD_9_18',
                  onSelected: isOffline || _savingPrefs
                      ? null
                      : (_) => setState(() {
                            _prefsDirty = true;
                            _workPreset = 'STANDARD_9_18';
                            _workStartMin = 540;
                            _workEndMin = 1080;
                          }),
                ),
                ChoiceChip(
                  label: const Text('研发 (10:00–20:00)'),
                  selected: _workPreset == 'DEV_10_20',
                  onSelected: isOffline || _savingPrefs
                      ? null
                      : (_) => setState(() {
                            _prefsDirty = true;
                            _workPreset = 'DEV_10_20';
                            _workStartMin = 600;
                            _workEndMin = 1200;
                          }),
                ),
                ChoiceChip(
                  label: const Text('自定义'),
                  selected: _workPreset == 'CUSTOM',
                  onSelected: isOffline || _savingPrefs
                      ? null
                      : (_) => setState(() {
                            _prefsDirty = true;
                            _workPreset = 'CUSTOM';
                          }),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('work-start-time-btn'),
                    onPressed: isOffline || _savingPrefs
                        ? null
                        : () => _pickMinutes(
                              currentMinutes: _workStartMin,
                              onPicked: (m) => setState(() {
                                _prefsDirty = true;
                                _workPreset = 'CUSTOM';
                                _workStartMin = m;
                              }),
                            ),
                    icon: const Icon(Icons.wb_sunny_outlined, size: 15),
                    label: Text('开始 ${_formatMinutes(_workStartMin)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('work-end-time-btn'),
                    onPressed: isOffline || _savingPrefs
                        ? null
                        : () => _pickMinutes(
                              currentMinutes: _workEndMin,
                              onPicked: (m) => setState(() {
                                _prefsDirty = true;
                                _workPreset = 'CUSTOM';
                                _workEndMin = m;
                              }),
                            ),
                    icon: const Icon(Icons.nights_stay_outlined, size: 15),
                    label: Text('结束 ${_formatMinutes(_workEndMin)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              key: const ValueKey('quiet-hours-switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('启用夜间免打扰时段', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                _quietHoursEnabled
                    ? '免打扰时段内仅记录消息，避免高频提醒'
                    : '未设置免打扰，按工作时段与常规策略提醒',
                style: TextStyle(fontSize: 12, color: c.inkMuted),
              ),
              value: _quietHoursEnabled,
              onChanged: isOffline || _savingPrefs
                  ? null
                  : (v) => setState(() {
                        _prefsDirty = true;
                        _quietHoursEnabled = v;
                      }),
            ),
            if (_quietHoursEnabled) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('quiet-start-time-btn'),
                      onPressed: isOffline || _savingPrefs
                          ? null
                          : () => _pickMinutes(
                                currentMinutes: _quietStartMin,
                                onPicked: (m) => setState(() {
                                  _prefsDirty = true;
                                  _quietStartMin = m;
                                }),
                              ),
                      icon: const Icon(Icons.bedtime_outlined, size: 15),
                      label: Text('免打扰起 ${_formatMinutes(_quietStartMin)}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('quiet-end-time-btn'),
                      onPressed: isOffline || _savingPrefs
                          ? null
                          : () => _pickMinutes(
                                currentMinutes: _quietEndMin,
                                onPicked: (m) => setState(() {
                                  _prefsDirty = true;
                                  _quietEndMin = m;
                                }),
                              ),
                      icon: const Icon(Icons.alarm_outlined, size: 15),
                      label: Text('免打扰止 ${_formatMinutes(_quietEndMin)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              key: ValueKey('cooldown-$_cooldownMinutes'),
              isExpanded: true,
              initialValue: _cooldownMinutes,
              decoration: const InputDecoration(labelText: '日程变更冷静期'),
              items: cooldownOptions.map((mins) {
                final label = switch (mins) {
                  0 => '不限制 (0 分钟)',
                  60 => '60 分钟（1 小时）',
                  120 => '120 分钟（2 小时）',
                  240 => '240 分钟（4 小时）',
                  480 => '480 分钟（8 小时）',
                  _ => '$mins 分钟',
                };
                return DropdownMenuItem<int>(value: mins, child: Text(label));
              }).toList(),
              onChanged: isOffline || _savingPrefs
                  ? null
                  : (v) {
                      if (v == null) return;
                      setState(() {
                        _prefsDirty = true;
                        _cooldownMinutes = v;
                      });
                    },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('tz-$_timezone'),
              isExpanded: true,
              initialValue: _timezone,
              decoration: const InputDecoration(labelText: '默认时区'),
              items: timezoneOptions
                  .map(
                    (tz) => DropdownMenuItem<String>(
                      value: tz,
                      child: Text(tz),
                    ),
                  )
                  .toList(),
              onChanged: isOffline || _savingPrefs
                  ? null
                  : (v) {
                      if (v == null) return;
                      setState(() {
                        _prefsDirty = true;
                        _timezone = v;
                      });
                    },
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                key: const ValueKey('save-preferences-btn'),
                onPressed: isOffline || _savingPrefs
                    ? null
                    : _savePreferences,
                child: Text(_savingPrefs ? '保存中…' : '保存偏好设置'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/desktop_navigation.dart';
import '../workspace/workspace_providers.dart';
import 'profile_editor_section.dart';
import 'security_password_section.dart';
import 'session_settings_card.dart';
import 'setting_toggle.dart';

class AccountSettingsCard extends ConsumerStatefulWidget {
  const AccountSettingsCard({super.key, this.section});
  final DesktopSettingsTab? section;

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
  bool _revokeOtherSessions = true;

  bool _resending = false;
  Future<void> _resend(String username) async {
    final api = ref.read(apiClientProvider);
    if (api == null || _resending) return;
    setState(() => _resending = true);
    try {
      final result = await api.resendVerification(username);
      if (mounted) _showSnack(result.message);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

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
  String _searchVisibility = 'exact_username';
  String _directAddPolicy = 'confirm_always';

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
      p.searchVisibility,
      p.directAddPolicy,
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
      _searchVisibility = p.searchVisibility;
      _directAddPolicy = p.directAddPolicy;
    }
  }

  void _showSnack(String message) {
    showOnCueSnackBar(context, message);
  }

  Future<void> _saveProfile(User user) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final displayName = _displayNameCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (displayName.isEmpty || displayName.length > 40) {
      _showSnack(context.l10n.settingsProfileNameErr);
      return;
    }
    if (username.isEmpty || username.length > 32) {
      _showSnack(context.l10n.settingsProfileUsernameErr);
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
      if (mounted) _showSnack(context.l10n.settingsProfileSaved);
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
      _showSnack(context.l10n.settingsPwCurrentReq);
      return;
    }
    if (newPw.length < 6) {
      _showSnack(context.l10n.settingsPwNewMin);
      return;
    }
    if (newPw != confirmPw) {
      _showSnack(context.l10n.settingsPwMismatch);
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
        _showSnack(
          revoked > 0
              ? context.l10n.settingsPwUpdatedRevoked(revoked)
              : context.l10n.settingsPwUpdated,
        );
      }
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
      _showSnack(context.l10n.settingsWorkEndErr);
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
        'search_visibility': _searchVisibility,
        'direct_add_policy': _directAddPolicy,
        if (_quietHoursEnabled) ...{
          'quiet_start_min': _quietStartMin,
          'quiet_end_min': _quietEndMin,
          'clear_quiet_hours': false,
        } else
          'clear_quiet_hours': true,
      };
      final updated = await api.patchPreferences(payload);
      if (!mounted || !identical(ref.read(apiClientProvider), api)) return;
      _prefsDirty = false;
      ref.read(authControllerProvider.notifier).updateUser(updated);
      final sched = ref.read(myScheduleProvider).valueOrNull?.data;
      if (sched != null) {
        final prefs = updated.preferences;
        await ref.read(reminderServiceProvider).syncDueReminders(
          [...sched.scheduledTasks, ...sched.flexTasks],
          instanceId: ref.read(instanceRegistryProvider).activeInstanceId,
          dueSoonMinutes: prefs.dueSoonMinutes,
          quietStartMin: prefs.quietStartMin,
          quietEndMin: prefs.quietEndMin,
          workStartMin: prefs.workStartMin,
          timezone: prefs.timezone,
          workPreset: prefs.workPreset,
          workEndMin: prefs.workEndMin,
        );
      }
      if (mounted) _showSnack(context.l10n.settingsPrefsSaved);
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
    final l10n = context.l10n;
    final c = context.oncueColors;
    final user = ref.watch(authControllerProvider.select((s) => s.user));
    if (user == null) return const SizedBox.shrink();
    _syncFromUser(user);
    final isOffline = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );

    final cooldownOptions = <int>{60, 120, 240, 480, _cooldownMinutes}.toList()
      ..sort();
    final timezoneOptions = <String>[
      if (!kIanaTimezoneOptions.contains(_timezone)) _timezone,
      ...kIanaTimezoneOptions,
    ];

    return OnCueSectionCard(
      title: switch (widget.section) {
        DesktopSettingsTab.account => l10n.desktopProfile,
        DesktopSettingsTab.preferences => l10n.desktopPrefs,
        _ => l10n.settingsAccountCardTitle,
      },
      trailing: isOffline
          ? OnCueBadge(
              label: l10n.commonOfflineReadOnlyBadge,
              color: c.warn,
              backgroundColor: c.warnSoft,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.section != DesktopSettingsTab.preferences) ...[
            if (widget.section == DesktopSettingsTab.account &&
                user.email?.isNotEmpty == true)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    OnCueBadge(
                      label: user.emailVerified
                          ? l10n.desktopVerified
                          : l10n.desktopUnverified,
                      color: user.emailVerified ? c.ready : c.warn,
                      backgroundColor: user.emailVerified
                          ? c.readySoft
                          : c.warnSoft,
                    ),
                    if (!user.emailVerified && !isOffline)
                      TextButton(
                        onPressed: _resending
                            ? null
                            : () => _resend(user.username),
                        child: Text(
                          _resending
                              ? l10n.authResendingVerify
                              : l10n.authResendVerifyBtn,
                        ),
                      ),
                  ],
                ),
              ),
            ProfileEditorSection(
              displayNameController: _displayNameCtrl,
              usernameController: _usernameCtrl,
              emailController: _emailCtrl,
              isOffline: isOffline,
              saving: _savingProfile,
              onChanged: () => _profileDirty = true,
              onSave: () => _saveProfile(user),
            ),
            Divider(height: 24, color: c.hair),
            SecurityPasswordSection(
              currentPasswordController: _currentPwCtrl,
              newPasswordController: _newPwCtrl,
              confirmPasswordController: _confirmPwCtrl,
              isOffline: isOffline,
              changingPassword: _changingPassword,
              expanded: _showPasswordForm,
              revokeOtherSessions: _revokeOtherSessions,
              onToggleExpanded: () =>
                  setState(() => _showPasswordForm = !_showPasswordForm),
              onRevokeOtherSessionsChanged: (v) =>
                  setState(() => _revokeOtherSessions = v),
              onSubmit: _submitChangePassword,
            ),
          ],
          if (widget.section == null) Divider(height: 24, color: c.hair),
          if (widget.section != DesktopSettingsTab.account) ...[
            Text(
              l10n.settingsWorkHoursTitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: OnCueTextStyles.emphasisWeight,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.settingsPresetStandard),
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
                  label: Text(l10n.settingsPresetDev),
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
                  label: Text(l10n.settingsPresetCustom),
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
                    label: Text(
                      l10n.settingsWorkStart(formatMinutesOfDay(_workStartMin)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
                    label: Text(
                      l10n.settingsWorkEnd(formatMinutesOfDay(_workEndMin)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SettingToggle(
              key: const ValueKey('quiet-hours-switch'),
              title: Text(
                l10n.settingsQuietTitle,
                style: const TextStyle(fontSize: 13),
              ),
              subtitle: Text(
                _quietHoursEnabled
                    ? l10n.settingsQuietSubOn
                    : l10n.settingsQuietSubOff,
                style: OnCueTextStyles.bodyMuted(c),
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
                      label: Text(
                        l10n.settingsQuietStart(
                          formatMinutesOfDay(_quietStartMin),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
                      label: Text(
                        l10n.settingsQuietEnd(formatMinutesOfDay(_quietEndMin)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
              style: Theme.of(context).textTheme.bodyLarge,
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: c.inkMuted,
              ),
              dropdownColor: c.surface,
              decoration: InputDecoration(
                labelText: l10n.settingsCooldownLabel,
              ),
              items: cooldownOptions.map((mins) {
                final label = switch (mins) {
                  0 => l10n.settingsCooldownNone,
                  60 => l10n.settingsCooldown60,
                  120 => l10n.settingsCooldown120,
                  240 => l10n.settingsCooldown240,
                  480 => l10n.settingsCooldown480,
                  _ => l10n.settingsCooldownOther(mins),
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
              style: Theme.of(context).textTheme.bodyLarge,
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: c.inkMuted,
              ),
              dropdownColor: c.surface,
              decoration: InputDecoration(
                labelText: l10n.settingsTimezoneLabel,
              ),
              items: timezoneOptions
                  .map(
                    (tz) =>
                        DropdownMenuItem<String>(value: tz, child: Text(tz)),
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
            Text(
              l10n.privacyHeading,
              style: TextStyle(
                fontSize: 13,
                fontWeight: OnCueTextStyles.emphasisWeight,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(l10n.privacyHint, style: OnCueTextStyles.bodyMuted(c)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('search-vis-$_searchVisibility'),
              isExpanded: true,
              initialValue: const {
                'public',
                'exact_username',
                'shared_scope_only',
                'hidden',
              }.contains(_searchVisibility)
                  ? _searchVisibility
                  : 'exact_username',
              decoration: InputDecoration(labelText: l10n.privacySearchLabel),
              items: [
                DropdownMenuItem(
                  value: 'exact_username',
                  child: Text(l10n.privacySearchExact),
                ),
                DropdownMenuItem(
                  value: 'public',
                  child: Text(l10n.privacySearchPublic),
                ),
                DropdownMenuItem(
                  value: 'shared_scope_only',
                  child: Text(l10n.privacySearchShared),
                ),
                DropdownMenuItem(
                  value: 'hidden',
                  child: Text(l10n.privacySearchHidden),
                ),
              ],
              onChanged: isOffline || _savingPrefs
                  ? null
                  : (v) {
                      if (v == null) return;
                      setState(() {
                        _prefsDirty = true;
                        _searchVisibility = v;
                      });
                    },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('direct-add-$_directAddPolicy'),
              isExpanded: true,
              initialValue: const {
                'anyone',
                'shared_scope_only',
                'confirm_always',
                'self_join_only',
              }.contains(_directAddPolicy)
                  ? _directAddPolicy
                  : 'confirm_always',
              decoration: InputDecoration(
                labelText: l10n.privacyDirectAddLabel,
              ),
              items: [
                DropdownMenuItem(
                  value: 'confirm_always',
                  child: Text(l10n.privacyDirectAddConfirm),
                ),
                DropdownMenuItem(
                  value: 'shared_scope_only',
                  child: Text(l10n.privacyDirectAddShared),
                ),
                DropdownMenuItem(
                  value: 'anyone',
                  child: Text(l10n.privacyDirectAddAnyone),
                ),
                DropdownMenuItem(
                  value: 'self_join_only',
                  child: Text(l10n.privacyDirectAddSelfOnly),
                ),
              ],
              onChanged: isOffline || _savingPrefs
                  ? null
                  : (v) {
                      if (v == null) return;
                      setState(() {
                        _prefsDirty = true;
                        _directAddPolicy = v;
                      });
                    },
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                key: const ValueKey('save-preferences-btn'),
                onPressed: isOffline || _savingPrefs ? null : _savePreferences,
                child: Text(
                  _savingPrefs ? l10n.commonSaving : l10n.settingsPrefsSaveBtn,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'setting_toggle.dart';

class ReminderSettingsCard extends ConsumerStatefulWidget {
  const ReminderSettingsCard({super.key});

  @override
  ConsumerState<ReminderSettingsCard> createState() =>
      _ReminderSettingsCardState();
}

class _ReminderSettingsCardState extends ConsumerState<ReminderSettingsCard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _savingPrefs = false;

  Future<void> _updateDueSoon(int minutes) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _savingPrefs = true);
    try {
      final updatedUser = await api.patchPreferences({
        'due_soon_minutes': minutes,
      });
      if (!mounted || !identical(ref.read(apiClientProvider), api)) return;
      ref.read(authControllerProvider.notifier).updateUser(updatedUser);
      final sched = ref.read(myScheduleProvider).valueOrNull?.data;
      if (sched != null) {
        final prefs = updatedUser.preferences;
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
      if (mounted) {
        showOnCueSnackBar(context, context.l10n.settingsDueSoonSaved);
      }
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
    final dueSoon = ref.watch(
      authControllerProvider.select(
        (s) => s.user?.preferences.dueSoonMinutes ?? 120,
      ),
    );
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final themeMode = ref.watch(themeModeProvider);
    final suppressForeground = ref.watch(
      suppressForegroundNotificationsProvider,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsAppearanceTitle,
              style: OnCueTextStyles.sectionTitle(c),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.canvas,
                borderRadius: BorderRadius.circular(OnCueTokens.radiusMd),
                border: Border.all(color: c.hair),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final segmented = OnCueSegmented<ThemeMode>(
                    value: themeMode,
                    compact: true,
                    options: [
                      OnCueSegmentedOption(
                        value: ThemeMode.light,
                        label: l10n.themeLight,
                      ),
                      OnCueSegmentedOption(
                        value: ThemeMode.dark,
                        label: l10n.themeDark,
                      ),
                      OnCueSegmentedOption(
                        value: ThemeMode.system,
                        label: l10n.themeSystem,
                      ),
                    ],
                    onChanged: (next) =>
                        ref.read(themeModeProvider.notifier).setThemeMode(next),
                  );
                  final labelBlock = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.navThemeLabel,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: OnCueTextStyles.emphasisWeight,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.settingsThemeDesc,
                        style: TextStyle(fontSize: 11, color: c.inkMuted),
                      ),
                    ],
                  );
                  if (constraints.maxWidth < 460) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        labelBlock,
                        const SizedBox(height: 10),
                        segmented,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: labelBlock),
                      const SizedBox(width: 12),
                      segmented,
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            LanguageSwitcherField(
              onLocaleSynced: isOfflineSession
                  ? null
                  : (effectiveTag) async {
                      final api = ref.read(apiClientProvider);
                      if (api == null) return;
                      try {
                        final updatedUser = await api.patchPreferences({
                          'locale': effectiveTag,
                        });
                        if (mounted &&
                            identical(ref.read(apiClientProvider), api)) {
                          ref
                              .read(authControllerProvider.notifier)
                              .updateUser(updatedUser);
                        }
                      } catch (_) {
                        // Local preference already persisted; ignore offline sync error.
                      }
                    },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              key: ValueKey('due-soon-$dueSoon'),
              isExpanded: true,
              initialValue: const [0, 15, 30, 60, 120, 240].contains(dueSoon)
                  ? dueSoon
                  : 120,
              style: Theme.of(context).textTheme.bodyLarge,
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: c.inkMuted,
              ),
              dropdownColor: c.surface,
              decoration: InputDecoration(labelText: l10n.settingsDueSoonLabel),
              items: [
                DropdownMenuItem(
                  value: 0,
                  child: Text(l10n.settingsDueSoonOff),
                ),
                DropdownMenuItem(
                  value: 15,
                  child: Text(l10n.settingsDueSoon15),
                ),
                DropdownMenuItem(
                  value: 30,
                  child: Text(l10n.settingsDueSoon30),
                ),
                DropdownMenuItem(
                  value: 60,
                  child: Text(l10n.settingsDueSoon60),
                ),
                DropdownMenuItem(
                  value: 120,
                  child: Text(l10n.settingsDueSoon120),
                ),
                DropdownMenuItem(
                  value: 240,
                  child: Text(l10n.settingsDueSoon240),
                ),
              ],
              onChanged: _savingPrefs || isOfflineSession
                  ? null
                  : (v) {
                      if (v != null) _updateDueSoon(v);
                    },
            ),
            const SizedBox(height: 8),
            SettingToggle(
              key: const ValueKey('suppress-fg-notif-switch'),
              dense: true,
              title: Text(
                l10n.settingsSuppressFgTitle,
                style: const TextStyle(fontSize: 13),
              ),
              subtitle: Text(
                l10n.settingsSuppressFgSub,
                style: TextStyle(fontSize: 11, color: c.inkMuted),
              ),
              value: suppressForeground,
              onChanged: (v) => ref
                  .read(suppressForegroundNotificationsProvider.notifier)
                  .setEnabled(v),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';

class AndroidSyncSettings extends ConsumerStatefulWidget {
  const AndroidSyncSettings({super.key});

  @override
  ConsumerState<AndroidSyncSettings> createState() =>
      _AndroidSyncSettingsState();
}

class _AndroidSyncSettingsState extends ConsumerState<AndroidSyncSettings>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _androidFgSync = false;
  bool _androidWorkManager = true;
  bool _ignoringBatteryOpt = false;
  bool _exactAlarmAllowed = true;

  @override
  void initState() {
    super.initState();
    final store = ref.read(instanceRegistryStoreProvider);
    _androidFgSync = store.loadAndroidForegroundSyncEnabled();
    _androidWorkManager = store.loadAndroidPeriodicCatchupEnabled();
    _loadPlatformStatus();
  }

  Future<void> _loadPlatformStatus() async {
    if (!mounted) return;
    final android = ref.read(androidKeepAliveServiceProvider);
    final reminders = ref.read(reminderServiceProvider);
    final exact = await reminders.canScheduleExactAlarms();
    var battery = false;
    var fgRunning = _androidFgSync;
    if (android.isSupported) {
      final st = await android.loadStatus();
      battery = st.ignoringBatteryOptimizations;
      fgRunning = st.foregroundSyncRunning || _androidFgSync;
    }
    if (!mounted) return;
    setState(() {
      _exactAlarmAllowed = exact;
      _ignoringBatteryOpt = battery;
      _androidFgSync = fgRunning;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final c = context.oncueColors;
    final androidKeepAlive = ref.watch(androidKeepAliveServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 20),
        SwitchListTile(
          key: const ValueKey('android-fg-sync-switch'),
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.settingsAndroidFgTitle,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            l10n.settingsAndroidFgSub,
            style: TextStyle(fontSize: 11, color: c.inkMuted),
          ),
          value: _androidFgSync,
          onChanged: (val) async {
            setState(() => _androidFgSync = val);
            await ref
                .read(instanceRegistryStoreProvider)
                .saveAndroidForegroundSyncEnabled(val);
            if (val) {
              await androidKeepAlive.startForegroundSync(
                title: 'OnCue',
                text: l10n.androidSyncForegroundText,
              );
            } else {
              await androidKeepAlive.stopForegroundSync();
            }
          },
        ),
        SwitchListTile(
          key: const ValueKey('android-workmanager-switch'),
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.settingsAndroidPeriodicTitle,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            l10n.settingsAndroidPeriodicSub,
            style: TextStyle(fontSize: 11, color: c.inkMuted),
          ),
          value: _androidWorkManager,
          onChanged: (val) async {
            setState(() => _androidWorkManager = val);
            await ref
                .read(instanceRegistryStoreProvider)
                .saveAndroidPeriodicCatchupEnabled(val);
            if (val) {
              await androidKeepAlive.schedulePeriodicCatchup();
            } else {
              await androidKeepAlive.cancelPeriodicCatchup();
            }
          },
        ),
        const SizedBox(height: 8),
        _AndroidPermissionGrid(
          items: [
            _AndroidPermissionItem(
              buttonKey: const ValueKey('android-perm-battery-btn'),
              icon: _ignoringBatteryOpt
                  ? Icons.battery_saver
                  : Icons.battery_alert_outlined,
              label: _ignoringBatteryOpt
                  ? l10n.settingsAndroidBatteryOn
                  : l10n.settingsAndroidBatteryOff,
              onPressed: () async {
                await androidKeepAlive.openBatteryOptimizationSettings();
                await _loadPlatformStatus();
              },
            ),
            _AndroidPermissionItem(
              buttonKey: const ValueKey('android-perm-autostart-btn'),
              icon: Icons.bolt_outlined,
              label: l10n.settingsAndroidAutostart,
              onPressed: androidKeepAlive.openAutostartSettings,
            ),
            _AndroidPermissionItem(
              buttonKey: const ValueKey('android-perm-alarm-btn'),
              icon: _exactAlarmAllowed
                  ? Icons.alarm_on_outlined
                  : Icons.alarm_add_outlined,
              label: _exactAlarmAllowed
                  ? l10n.settingsAndroidExactOn
                  : l10n.settingsAndroidExactOff,
              onPressed: () async {
                await ref
                    .read(reminderServiceProvider)
                    .requestExactAlarmPermission();
                await _loadPlatformStatus();
              },
            ),
            _AndroidPermissionItem(
              buttonKey: const ValueKey('android-perm-notif-btn'),
              icon: Icons.notifications_active_outlined,
              label: l10n.settingsAndroidNotifSettings,
              onPressed: androidKeepAlive.openAppNotificationSettings,
            ),
          ],
        ),
      ],
    );
  }
}

class _AndroidPermissionItem {
  const _AndroidPermissionItem({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final ValueKey<String> buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// Responsive equal-width grid for Android system keep-alive & alarm shortcuts.
class _AndroidPermissionGrid extends StatelessWidget {
  const _AndroidPermissionGrid({required this.items});

  final List<_AndroidPermissionItem> items;

  @override
  Widget build(BuildContext context) {
    final permBtnStyle = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      minimumSize: const Size(0, 42),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    final buttons = items
        .map(
          (item) => OutlinedButton.icon(
            key: item.buttonKey,
            style: permBtnStyle,
            onPressed: item.onPressed,
            icon: Icon(item.icon, size: 15),
            label: Text(
              item.label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(growable: false);

    return LayoutBuilder(
      key: const ValueKey('android-permission-grid'),
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: buttons[i]),
              ],
            ],
          );
        }
        if (constraints.maxWidth < 260) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                buttons[i],
              ],
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: buttons[0]),
                const SizedBox(width: 8),
                Expanded(child: buttons[1]),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: buttons[2]),
                const SizedBox(width: 8),
                Expanded(child: buttons[3]),
              ],
            ),
          ],
        );
      },
    );
  }
}

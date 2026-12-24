import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';

class DesktopTraySettings extends ConsumerStatefulWidget {
  const DesktopTraySettings({super.key});

  @override
  ConsumerState<DesktopTraySettings> createState() =>
      _DesktopTraySettingsState();
}

class _DesktopTraySettingsState extends ConsumerState<DesktopTraySettings>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _desktopMinToTray = true;
  bool _desktopAutostart = false;

  @override
  void initState() {
    super.initState();
    final store = ref.read(instanceRegistryStoreProvider);
    _desktopMinToTray = store.loadDesktopMinimizeToTray();
    _desktopAutostart = store.loadDesktopAutostartEnabled();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final c = context.oncueColors;
    final desktopTray = ref.watch(desktopTrayServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 16, color: c.hair),
        SwitchListTile(
          key: const ValueKey('desktop-tray-switch'),
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.settingsTrayMinimizeTitle,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            l10n.settingsTrayMinimizeSub,
            style: TextStyle(fontSize: 11, color: c.inkMuted),
          ),
          value: _desktopMinToTray,
          onChanged: (val) async {
            setState(() => _desktopMinToTray = val);
            await ref
                .read(instanceRegistryStoreProvider)
                .saveDesktopMinimizeToTray(val);
            desktopTray.setMinimizeToTray(val);
          },
        ),
        if (desktopTray.isAutostartSupported)
          SwitchListTile(
            key: const ValueKey('desktop-autostart-switch'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.settingsTrayAutostartTitle,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            value: _desktopAutostart,
            onChanged: (val) async {
              setState(() => _desktopAutostart = val);
              await ref
                  .read(instanceRegistryStoreProvider)
                  .saveDesktopAutostartEnabled(val);
              await desktopTray.setAutostartEnabled(val);
            },
          ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_screen.dart';
import '../workspace/desktop_navigation.dart';
import 'ai_service_settings.dart';
import 'developer_settings.dart';
import 'workspaces_screen.dart';

class DesktopSettings extends ConsumerWidget {
  const DesktopSettings({
    super.key,
    required this.account,
    required this.preferences,
    required this.device,
    required this.billingEnabled,
  });
  final List<Widget> account, preferences, device;
  final bool billingEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.oncueColors;
    final offline = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final tabs = <DesktopSettingsTab, String>{
      DesktopSettingsTab.account: l.desktopAccount,
      DesktopSettingsTab.preferences: l.desktopPrefs,
      DesktopSettingsTab.ai:
          billingEnabled &&
              ref
                      .watch(authControllerProvider)
                      .capabilities
                      ?.quotaEnforcementEnabled ==
                  true
          ? l.desktopAIQuota
          : l.desktopAI,
      if (billingEnabled) DesktopSettingsTab.billing: l.settingsBillingTitle,
      DesktopSettingsTab.workspaces: l.settingsWorkspacesTitle,
      DesktopSettingsTab.developer: l.desktopDeveloper,
      DesktopSettingsTab.device: l.desktopDevice,
    };
    final selection = ref.watch(desktopSettingsTabProvider);
    final current = tabs.containsKey(selection)
        ? selection
        : DesktopSettingsTab.account;
    Widget list(List<Widget> children) => ListView.separated(
      primary: false,
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 28),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) => children[i],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: OnCueContentContainer(
        maxWidth: 980,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: c.hair),
              ),
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Wrap(
                  spacing: 3,
                  runSpacing: 3,
                  children: [
                    for (final tab in tabs.entries)
                      Semantics(
                        selected: current == tab.key,
                        child: TextButton(
                          key: ValueKey('settings-${tab.key.name}-entry'),
                          style: TextButton.styleFrom(
                            backgroundColor: current == tab.key ? c.ink : null,
                            foregroundColor: current == tab.key
                                ? c.surface
                                : c.inkSec,
                          ),
                          onPressed: () =>
                              ref
                                      .read(desktopSettingsTabProvider.notifier)
                                      .state =
                                  tab.key,
                          child: Text(tab.value),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: tabs.keys.toList().indexOf(current),
                sizing: StackFit.expand,
                children: [
                  // Keep editable preferences and account drafts when switching tabs.
                  for (final tab in tabs.keys)
                    TickerMode(
                      enabled: tab == current,
                      child: switch (tab) {
                        DesktopSettingsTab.account => list(account),
                        DesktopSettingsTab.preferences => list(preferences),
                        _ when current != tab => const SizedBox.shrink(),
                        DesktopSettingsTab.device => list(device),
                        DesktopSettingsTab.workspaces =>
                          const WorkspacesSettingsScreen(embedded: true),
                        _ when offline => Center(
                          child: Text(l.commonOfflineReadOnlyBadge),
                        ),
                        DesktopSettingsTab.billing => const BillingScreen(
                          embedded: true,
                        ),
                        DesktopSettingsTab.developer =>
                          const DeveloperSettings(),
                        DesktopSettingsTab.ai => const AiServiceSettings(),
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

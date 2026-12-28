import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../billing/billing_screen.dart';
import '../workspace/desktop_navigation.dart';
import 'account_settings_card.dart';
import 'ai_service_settings.dart';
import 'desktop_settings.dart';
import 'developer_settings.dart';
import 'reminder_settings_card.dart';
import 'session_settings_card.dart';
import 'sync_settings_card.dart';
import 'workspaces_screen.dart';

export 'session_settings_card.dart' show sessionsProvider;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final user = ref.watch(authControllerProvider.select((s) => s.user));
    final active = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final externalCheckoutEnabled = ref.watch(
      inAppExternalCheckoutEnabledProvider,
    );
    final desktop = OnCueTextStyles.isDesktopLayout(context);
    final account = <Widget>[
      if (user != null)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: c.ink,
                  child: Text(
                    user.displayName.isNotEmpty
                        ? user.displayName.characters.first
                        : 'U',
                    style: TextStyle(
                      color: c.surface,
                      fontWeight: OnCueTextStyles.headingWeight,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName,
                        style: OnCueTextStyles.cardTitle(c),
                      ),
                      Text(
                        '@${user.username}${user.email != null ? ' · ${user.email}' : ''}',
                        style: OnCueTextStyles.monoNum(
                          TextStyle(fontSize: 12, color: c.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                if (user.isInstanceAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.brandSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      l10n.commonAdminBadge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: OnCueTextStyles.emphasisWeight,
                        color: c.brand,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      if (ref.watch(authControllerProvider.select((s) => s.canAdminister)))
        Card(
          child: ListTile(
            key: const ValueKey('settings-admin'),
            leading: const Icon(Icons.admin_panel_settings_outlined),
            title: Text(l10n.admConsole),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/admin'),
          ),
        ),
    ];
    final entries = <Widget>[
      if (billingEnabled)
        Card(
          key: const ValueKey('settings-billing-entry'),
          child: ListTile(
            leading: CircleAvatar(
              radius: 18,
              backgroundColor: c.brandSoft,
              child: Icon(
                Icons.workspace_premium_outlined,
                size: 18,
                color: c.brand,
              ),
            ),
            title: Text(
              externalCheckoutEnabled
                  ? l10n.settingsBillingTitle
                  : l10n.settingsBillingReadOnlyTitle,
              style: OnCueTextStyles.sectionTitle(c),
            ),
            subtitle: Text(() {
              final planLabel =
                  ref
                      .watch(authControllerProvider)
                      .capabilities
                      ?.aiQuota
                      ?.planName ??
                  l10n.billingDefaultPlan;
              return externalCheckoutEnabled
                  ? l10n.settingsBillingSubCheckout(planLabel)
                  : l10n.settingsBillingSubReadOnly(planLabel);
            }(), style: TextStyle(fontSize: 12, color: c.inkMuted)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final router = GoRouter.maybeOf(context);
              if (router != null) {
                router.push('/billing');
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BillingScreen(),
                  ),
                );
              }
            },
          ),
        ),
      Card(
        key: const ValueKey('settings-workspaces-entry'),
        child: ListTile(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: c.brandSoft,
            child: Icon(Icons.groups_outlined, size: 18, color: c.brand),
          ),
          title: Text(
            l10n.settingsWorkspacesTitle,
            style: OnCueTextStyles.sectionTitle(c),
          ),
          subtitle: Text(
            l10n.settingsWorkspacesSub,
            style: TextStyle(fontSize: 12, color: c.inkMuted),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            final router = GoRouter.maybeOf(context);
            if (router != null) {
              router.push('/settings/workspaces');
            } else {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WorkspacesSettingsScreen(),
                ),
              );
            }
          },
        ),
      ),
      Card(
        key: const ValueKey('settings-organizations-entry'),
        child: ListTile(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: c.brandSoft,
            child: Icon(Icons.apartment_outlined, size: 18, color: c.brand),
          ),
          title: Text(l10n.orgTitle, style: OnCueTextStyles.sectionTitle(c)),
          subtitle: Text(
            l10n.orgEmptySubtitle,
            style: TextStyle(fontSize: 12, color: c.inkMuted),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => GoRouter.maybeOf(context)?.push('/organizations'),
        ),
      ),
    ];
    const sync = SyncSettingsCard(key: ValueKey('sync-settings'));
    const reminders = ReminderSettingsCard(key: ValueKey('reminder-settings'));
    final profile = AccountSettingsCard(
      key: const ValueKey('account-settings'),
      section: desktop ? DesktopSettingsTab.account : null,
    );
    final server = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsCurrentServerTitle,
              style: OnCueTextStyles.sectionTitle(c),
            ),
            const SizedBox(height: 6),
            Text(
              active?.displayLabel ?? l10n.settingsNotConfigured,
              style: TextStyle(fontSize: 13, color: c.inkSec),
            ),
            if (active != null)
              Text(
                active.baseUrl,
                style: OnCueTextStyles.monoNum(
                  TextStyle(fontSize: 11, color: c.inkMuted),
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => GoRouter.maybeOf(context)?.go('/instances'),
              icon: const Icon(Icons.dns_outlined, size: 16),
              label: Text(l10n.settingsManageServersBtn),
            ),
          ],
        ),
      ),
    );
    final sessions = <Widget>[
      const SessionSettingsCard(),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context: context,
                    title: l10n.navSignOutTitle,
                    message: l10n.navSignOutMessage,
                    confirmLabel: l10n.navSignOut,
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) GoRouter.maybeOf(context)?.go('/auth');
                },
                icon: const Icon(Icons.logout, size: 16),
                label: Text(
                  l10n.settingsSignOutThis,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context: context,
                    title: l10n.settingsSignOutAllTitle,
                    message: l10n.settingsSignOutAllMessage,
                    confirmLabel: l10n.settingsSignOutAllConfirm,
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  await ref
                      .read(authControllerProvider.notifier)
                      .logout(revokeAll: true);
                  if (context.mounted) GoRouter.maybeOf(context)?.go('/auth');
                },
                child: Text(
                  l10n.settingsSignOutAll,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    ];

    if (desktop) {
      return DesktopSettings(
        key: ValueKey((active?.id, user?.userId)),
        account: [...account, if (user != null) profile, ...sessions],
        preferences: [
          if (user != null)
            const AccountSettingsCard(section: DesktopSettingsTab.preferences),
          reminders,
        ],
        device: [sync, server],
        billingEnabled: billingEnabled,
      );
    }
    final sections = [
      ...account,
      ...entries,
      if (user != null)
        Card(
          child: Column(
            children: [
              for (final ai in [true, false])
                ListTile(
                  key: ValueKey(
                    ai ? 'settings-ai-entry' : 'settings-developer-entry',
                  ),
                  leading: Icon(
                    ai ? Icons.auto_awesome_outlined : Icons.code,
                    size: 20,
                    color: c.brand,
                  ),
                  title: Text(
                    ai ? l10n.desktopAI : l10n.desktopDeveloper,
                    style: OnCueTextStyles.sectionTitle(c),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    final router = GoRouter.maybeOf(context);
                    if (router != null) {
                      router.push(ai ? '/settings/ai' : '/settings/developer');
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ServiceSettingsScreen(ai: ai),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      sync,
      reminders,
      if (user != null) profile,
      server,
      ...sessions,
    ];
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
      itemCount: sections.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) =>
          OnCueContentContainer(maxWidth: 980, child: sections[idx]),
    );
  }
}

class ServiceSettingsScreen extends ConsumerWidget {
  const ServiceSettingsScreen({super.key, required this.ai});
  final bool ai;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final instance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstanceId),
    );
    return Scaffold(
      appBar: AppBar(title: Text(ai ? l.desktopAI : l.desktopDeveloper)),
      body: SafeArea(
        child: Padding(
          key: ValueKey((instance, auth.user?.userId)),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: auth.isOfflineSession || auth.user == null
              ? Center(child: Text(l.commonOfflineReadOnlyBadge))
              : ai
              ? const AiServiceSettings()
              : const DeveloperSettings(),
        ),
      ),
    );
  }
}

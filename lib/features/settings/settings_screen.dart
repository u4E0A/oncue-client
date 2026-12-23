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

import 'account_settings_card.dart';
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
    final sections = <Widget>[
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
                        ? user.displayName.substring(0, 1)
                        : 'U',
                    style: TextStyle(
                      color: c.surface,
                      fontWeight: FontWeight.w700,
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
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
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
                        fontWeight: FontWeight.w600,
                        color: c.brand,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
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
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            subtitle: Text(() {
              final tierLabel = switch (user?.planTier ?? 'free') {
                'pro' => l10n.planTierPro,
                'unlimited' => l10n.planTierUnlimited,
                _ => l10n.planTierFree,
              };
              return externalCheckoutEnabled
                  ? l10n.settingsBillingSubCheckout(tierLabel)
                  : l10n.settingsBillingSubReadOnly(tierLabel);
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
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.ink,
            ),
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
      const SyncSettingsCard(key: ValueKey('sync-settings')),
      const ReminderSettingsCard(key: ValueKey('reminder-settings')),
      if (user != null)
        const AccountSettingsCard(key: ValueKey('account-settings')),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsCurrentServerTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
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
      ),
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

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
      itemCount: sections.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) =>
          OnCueContentContainer(maxWidth: 980, child: sections[idx]),
    );
  }
}

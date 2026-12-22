import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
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
                      '管理员',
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
              externalCheckoutEnabled ? '套餐与账单' : '套餐与配额',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            subtitle: Text(() {
              final tierLabel = switch (user?.planTier ?? 'free') {
                'pro' => '专业版',
                'unlimited' => '团队版',
                _ => '免费版',
              };
              return externalCheckoutEnabled
                  ? '当前套餐：$tierLabel · 查看额度、升级或历史订单'
                  : '当前套餐：$tierLabel · 查看实时配额与套餐说明';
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
            '工作区与成员',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.ink,
            ),
          ),
          subtitle: Text(
            '管理个人与团队工作区、邀请码、成员角色与退出协作',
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
                '当前连接服务器',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                active?.displayLabel ?? '未配置',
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
                label: const Text('管理 / 切换 OnCue 服务器'),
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
                    title: '退出登录',
                    message: '退出后将清除本设备的登录凭据和本地缓存数据。',
                    confirmLabel: '退出登录',
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) GoRouter.maybeOf(context)?.go('/auth');
                },
                icon: const Icon(Icons.logout, size: 16),
                label: const Text('退出当前设备'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context: context,
                    title: '退出所有设备',
                    message: '确定要注销当前账号在全部设备上的登录状态吗？所有设备都需要重新登录。',
                    confirmLabel: '确认全部退出',
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                  await ref
                      .read(authControllerProvider.notifier)
                      .logout(revokeAll: true);
                  if (context.mounted) GoRouter.maybeOf(context)?.go('/auth');
                },
                child: const Text('退出所有设备'),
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

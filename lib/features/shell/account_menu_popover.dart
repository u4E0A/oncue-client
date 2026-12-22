import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';

enum AccountMenuAction {
  settings,
  workspaces,
  billing,
  themeSystem,
  themeLight,
  themeDark,
  logout,
}

class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({
    super.key,
    required this.user,
    required this.billingEnabled,
    required this.themeMode,
    required this.onSelected,
  });

  final User user;
  final bool billingEnabled;
  final ThemeMode themeMode;
  final ValueChanged<AccountMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final avatarChar = user.displayName.isNotEmpty
        ? user.displayName.substring(0, 1)
        : 'U';
    final workWindow =
        '${formatMinutesOfDay(user.preferences.workStartMin)}–'
        '${formatMinutesOfDay(user.preferences.workEndMin)}';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hair)),
      ),
      child: PopupMenuButton<AccountMenuAction>(
        tooltip: '账号菜单',
        offset: const Offset(0, -12),
        onSelected: onSelected,
        itemBuilder: (ctx) => [
          PopupMenuItem<AccountMenuAction>(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                    ),
                    if (user.isInstanceAdmin) ...[
                      const SizedBox(width: 6),
                      OnCueBadge(
                        label: '管理员',
                        color: c.inkSec,
                        backgroundColor: c.surfaceSubtle,
                        fontSize: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        borderRadius: 4,
                      ),
                    ],
                  ],
                ),
                Text(
                  '@${user.username}',
                  style: OnCueTextStyles.monoNum(
                    TextStyle(fontSize: 11, color: c.inkMuted),
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: AccountMenuAction.settings,
            child: Row(
              children: [
                Icon(Icons.settings_outlined, size: 16),
                SizedBox(width: 8),
                Text('账号与偏好设置'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: AccountMenuAction.workspaces,
            child: Row(
              children: [
                Icon(Icons.group_outlined, size: 16),
                SizedBox(width: 8),
                Text('工作区与成员'),
              ],
            ),
          ),
          if (billingEnabled)
            const PopupMenuItem(
              value: AccountMenuAction.billing,
              child: Row(
                children: [
                  Icon(Icons.workspace_premium_outlined, size: 16),
                  SizedBox(width: 8),
                  Text('套餐与账单'),
                ],
              ),
            ),
          const PopupMenuDivider(),
          CheckedPopupMenuItem(
            value: AccountMenuAction.themeSystem,
            checked: themeMode == ThemeMode.system,
            child: const Text('外观：跟随系统'),
          ),
          CheckedPopupMenuItem(
            value: AccountMenuAction.themeLight,
            checked: themeMode == ThemeMode.light,
            child: const Text('外观：浅色'),
          ),
          CheckedPopupMenuItem(
            value: AccountMenuAction.themeDark,
            checked: themeMode == ThemeMode.dark,
            child: const Text('外观：深色'),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: AccountMenuAction.logout,
            child: Row(
              children: [
                Icon(Icons.logout, size: 16, color: c.danger),
                const SizedBox(width: 8),
                Text('退出登录', style: TextStyle(color: c.danger)),
              ],
            ),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(OnCueTokens.radiusMd),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: c.ink,
                child: Text(
                  avatarChar,
                  style: TextStyle(fontSize: 11, color: c.surface),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                    Text(
                      '@${user.username} · $workWindow',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 10, color: c.inkMuted),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.unfold_more, size: 15, color: c.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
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
    final l10n = context.l10n;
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
        tooltip: l10n.navAccountMenuTooltip,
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
                        label: l10n.commonAdminBadge,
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
          PopupMenuItem(
            value: AccountMenuAction.settings,
            child: Row(
              children: [
                const Icon(Icons.settings_outlined, size: 16),
                const SizedBox(width: 8),
                Text(l10n.navAccountAndPrefs),
              ],
            ),
          ),
          PopupMenuItem(
            value: AccountMenuAction.workspaces,
            child: Row(
              children: [
                const Icon(Icons.group_outlined, size: 16),
                const SizedBox(width: 8),
                Text(l10n.navWorkspacesAndMembers),
              ],
            ),
          ),
          if (billingEnabled)
            PopupMenuItem(
              value: AccountMenuAction.billing,
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_outlined, size: 16),
                  const SizedBox(width: 8),
                  Text(l10n.navPlansAndBilling),
                ],
              ),
            ),
          const PopupMenuDivider(),
          CheckedPopupMenuItem(
            value: AccountMenuAction.themeSystem,
            checked: themeMode == ThemeMode.system,
            child: Text(l10n.navThemeSystem),
          ),
          CheckedPopupMenuItem(
            value: AccountMenuAction.themeLight,
            checked: themeMode == ThemeMode.light,
            child: Text(l10n.navThemeLight),
          ),
          CheckedPopupMenuItem(
            value: AccountMenuAction.themeDark,
            checked: themeMode == ThemeMode.dark,
            child: Text(l10n.navThemeDark),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: AccountMenuAction.logout,
            child: Row(
              children: [
                Icon(Icons.logout, size: 16, color: c.danger),
                const SizedBox(width: 8),
                Text(l10n.navSignOut, style: TextStyle(color: c.danger)),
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

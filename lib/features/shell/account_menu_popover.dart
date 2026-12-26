import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';

enum AccountMenuAction {
  settings,
  workspaces,
  organizations,
  billing,
  admin,
  logout,
}

class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({
    super.key,
    required this.user,
    required this.billingEnabled,
    this.adminEnabled = false,
    required this.themeMode,
    required this.localePref,
    required this.onSelected,
    required this.onSelectThemeMode,
    required this.onSelectLocale,
  });

  final User user;
  final bool billingEnabled;
  final bool adminEnabled;
  final ThemeMode themeMode;
  final AppLocalePreference localePref;
  final ValueChanged<AccountMenuAction> onSelected;
  final ValueChanged<ThemeMode> onSelectThemeMode;
  final ValueChanged<AppLocalePreference> onSelectLocale;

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
        offset: const Offset(0, -10),
        constraints: const BoxConstraints(minWidth: 232, maxWidth: 256),
        onSelected: onSelected,
        itemBuilder: (ctx) => [
          PopupMenuItem<AccountMenuAction>(
            enabled: false,
            height: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: OnCueTextStyles.headingWeight,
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
          const PopupMenuDivider(height: 8),
          PopupMenuItem(
            value: AccountMenuAction.settings,
            height: 36,
            child: Row(
              children: [
                Icon(Icons.settings_outlined, size: 15, color: c.inkMuted),
                const SizedBox(width: 8),
                Text(
                  l10n.navAccountAndPrefs,
                  style: TextStyle(fontSize: 12.5, color: c.ink),
                ),
              ],
            ),
          ),
          PopupMenuItem(
            value: AccountMenuAction.workspaces,
            height: 36,
            child: Row(
              children: [
                Icon(Icons.group_outlined, size: 15, color: c.inkMuted),
                const SizedBox(width: 8),
                Text(
                  l10n.navWorkspacesAndMembers,
                  style: TextStyle(fontSize: 12.5, color: c.ink),
                ),
              ],
            ),
          ),
          PopupMenuItem(
            value: AccountMenuAction.organizations,
            height: 36,
            child: Row(
              children: [
                Icon(Icons.apartment_outlined, size: 15, color: c.inkMuted),
                const SizedBox(width: 8),
                Text(
                  l10n.navOrganizations,
                  style: TextStyle(fontSize: 12.5, color: c.ink),
                ),
              ],
            ),
          ),
          if (adminEnabled && user.isInstanceAdmin)
            PopupMenuItem(
              value: AccountMenuAction.admin,
              height: 36,
              child: Row(
                children: [
                  Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 15,
                    color: c.inkMuted,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.admConsole,
                    style: TextStyle(fontSize: 12.5, color: c.ink),
                  ),
                ],
              ),
            ),
          if (billingEnabled)
            PopupMenuItem(
              value: AccountMenuAction.billing,
              height: 36,
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    size: 15,
                    color: c.inkMuted,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.navPlansAndBilling,
                    style: TextStyle(fontSize: 12.5, color: c.ink),
                  ),
                ],
              ),
            ),
          const PopupMenuDivider(height: 8),
          PopupMenuItem<AccountMenuAction>(
            enabled: false,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: _AccountInlineControls(
              initialThemeMode: themeMode,
              initialLocalePref: localePref,
              onSelectThemeMode: onSelectThemeMode,
              onSelectLocale: onSelectLocale,
            ),
          ),
          const PopupMenuDivider(height: 8),
          PopupMenuItem(
            value: AccountMenuAction.logout,
            height: 36,
            child: Row(
              children: [
                Icon(Icons.logout, size: 15, color: c.danger),
                const SizedBox(width: 8),
                Text(
                  l10n.navSignOut,
                  style: TextStyle(fontSize: 12.5, color: c.danger),
                ),
              ],
            ),
          ),
        ],
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: c.ink,
                  child: Text(
                    avatarChar,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: OnCueTextStyles.emphasisWeight,
                      color: c.surface,
                    ),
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
                          fontWeight: OnCueTextStyles.emphasisWeight,
                          color: c.ink,
                        ),
                      ),
                      Text(
                        '@${user.username} · $workWindow',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OnCueTextStyles.monoNum(
                          TextStyle(fontSize: 10.5, color: c.inkMuted),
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
      ),
    );
  }
}

class _AccountInlineControls extends StatefulWidget {
  const _AccountInlineControls({
    required this.initialThemeMode,
    required this.initialLocalePref,
    required this.onSelectThemeMode,
    required this.onSelectLocale,
  });

  final ThemeMode initialThemeMode;
  final AppLocalePreference initialLocalePref;
  final ValueChanged<ThemeMode> onSelectThemeMode;
  final ValueChanged<AppLocalePreference> onSelectLocale;

  @override
  State<_AccountInlineControls> createState() => _AccountInlineControlsState();
}

class _AccountInlineControlsState extends State<_AccountInlineControls> {
  late ThemeMode _themeMode = widget.initialThemeMode;
  late AppLocalePreference _localePref = widget.initialLocalePref;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.navThemeLabel,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: OnCueTextStyles.labelWeight,
            color: c.inkMuted,
          ),
        ),
        const SizedBox(height: 5),
        OnCueSegmented<ThemeMode>(
          value: _themeMode,
          expand: true,
          compact: true,
          options: [
            OnCueSegmentedOption(
              value: ThemeMode.light,
              label: l10n.themeLight,
            ),
            OnCueSegmentedOption(value: ThemeMode.dark, label: l10n.themeDark),
            OnCueSegmentedOption(
              value: ThemeMode.system,
              label: l10n.languageSystemShort,
            ),
          ],
          onChanged: (next) {
            setState(() => _themeMode = next);
            widget.onSelectThemeMode(next);
          },
        ),
        const SizedBox(height: 8),
        Text(
          l10n.languageLabel,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: OnCueTextStyles.labelWeight,
            color: c.inkMuted,
          ),
        ),
        const SizedBox(height: 5),
        OnCueSegmented<AppLocalePreference>(
          value: _localePref,
          expand: true,
          compact: true,
          options: [
            OnCueSegmentedOption(
              value: AppLocalePreference.system,
              label: l10n.languageSystemShort,
            ),
            OnCueSegmentedOption(
              value: AppLocalePreference.en,
              label: l10n.languageEnglish,
            ),
            OnCueSegmentedOption(
              value: AppLocalePreference.zhCN,
              label: l10n.languageChineseSimplified,
            ),
          ],
          onChanged: (next) {
            setState(() => _localePref = next);
            widget.onSelectLocale(next);
          },
        ),
      ],
    );
  }
}

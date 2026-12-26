import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_menu_popover.dart';

({String label, bool isFederated}) _tierBadge(
  String? tier,
  AppLocalizations l10n,
) {
  return switch (tier) {
    'SCOPED' => (label: l10n.navTierScoped, isFederated: false),
    'FEDERATED' => (label: l10n.navTierFederated, isFederated: true),
    _ => (label: l10n.navTierShared, isFederated: false),
  };
}

class DesktopSidebar extends StatelessWidget {
  static const double width = 232;
  const DesktopSidebar({
    super.key,
    required this.siteName,
    required this.currentIdx,
    required this.scheduleCount,
    required this.inboxCount,
    required this.factsCount,
    required this.unreadNotifs,
    required this.scopes,
    required this.scopeFilter,
    required this.isOfflineSession,
    required this.user,
    required this.billingEnabled,
    this.adminEnabled = false,
    required this.themeMode,
    required this.localePref,
    required this.onSelectBranch,
    this.onOpenOrganizations,
    required this.onCreateScope,
    required this.onSelectScopeFilter,
    required this.onAccountAction,
    required this.onSelectThemeMode,
    required this.onSelectLocale,
  });

  final String siteName;
  final int currentIdx;
  final int scheduleCount;
  final int inboxCount;
  final int factsCount;
  final int unreadNotifs;
  final List<Scope> scopes;
  final String scopeFilter;
  final bool isOfflineSession;
  final User? user;
  final bool billingEnabled;
  final bool adminEnabled;
  final ThemeMode themeMode;
  final AppLocalePreference localePref;
  final ValueChanged<int> onSelectBranch;
  final VoidCallback? onOpenOrganizations;
  final VoidCallback onCreateScope;
  final ValueChanged<String> onSelectScopeFilter;
  final ValueChanged<AccountMenuAction> onAccountAction;
  final ValueChanged<ThemeMode> onSelectThemeMode;
  final ValueChanged<AppLocalePreference> onSelectLocale;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final personalScopes = scopes.where((s) => s.isPersonal).toList();
    final teamScopes = scopes.where((s) => !s.isPersonal).toList();

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: c.sidebar,
        border: Border(right: BorderSide(color: c.hair)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Row(
                  children: [
                    const CueMark(size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        siteName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: OnCueTextStyles.isDesktop
                              ? -0.3
                              : null,
                          color: c.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SidebarNavTile(
                selected: currentIdx == 0 && scopeFilter == 'ALL',
                icon: Icons.calendar_today_outlined,
                label: l10n.navScheduleDesktop,
                trailingText: '$scheduleCount',
                onTap: () => onSelectBranch(0),
              ),
              SidebarNavTile(
                selected: currentIdx == 1,
                icon: Icons.inbox_outlined,
                label: l10n.navInbox,
                badgeCount: inboxCount,
                onTap: () => onSelectBranch(1),
              ),
              SidebarNavTile(
                selected: currentIdx == 2,
                icon: Icons.menu_book_outlined,
                label: l10n.navFactsDesktop,
                trailingText: '$factsCount',
                onTap: () => onSelectBranch(2),
              ),
              SidebarNavTile(
                selected: currentIdx == 3,
                icon: Icons.notifications_none_outlined,
                label: l10n.navNotificationsDesktop,
                badgeCount: unreadNotifs,
                badgeColor: c.danger,
                onTap: () => onSelectBranch(3),
              ),
              SidebarNavTile(
                selected: currentIdx == 4,
                icon: Icons.settings_outlined,
                label: l10n.navSettings,
                onTap: () => onSelectBranch(4),
              ),
              if (onOpenOrganizations != null)
                SidebarNavTile(
                  selected: false,
                  icon: Icons.apartment_outlined,
                  label: l10n.navOrganizations,
                  onTap: onOpenOrganizations!,
                ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 10, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.navWorkspaces,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: OnCueTextStyles.emphasisWeight,
                          color: c.inkMuted,
                        ),
                      ),
                    ),
                    if (!isOfflineSession)
                      IconButton(
                        tooltip: l10n.navNewWorkspaceTooltip,
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(4),
                        onPressed: onCreateScope,
                        icon: Icon(Icons.add, size: 16, color: c.inkMuted),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    for (final p in personalScopes)
                      WorkspaceSidebarItem(
                        selected: currentIdx == 0 && scopeFilter == p.scopeId,
                        dotColor: c.personal,
                        label: l10n.commonPersonalSpace,
                        onTap: () => onSelectScopeFilter(p.scopeId),
                      ),
                    for (final s in teamScopes)
                      Builder(
                        builder: (context) {
                          final accent = parseHexColor(
                            s.accentColor,
                            fallback: c.brand,
                          );
                          final badge = _tierBadge(s.effectiveTier, l10n);
                          return WorkspaceSidebarItem(
                            selected:
                                currentIdx == 0 && scopeFilter == s.scopeId,
                            dotColor: accent,
                            label: s.name,
                            badgeText: badge.label,
                            isFederatedBadge: badge.isFederated,
                            onTap: () => onSelectScopeFilter(s.scopeId),
                          );
                        },
                      ),
                  ],
                ),
              ),
              if (user != null)
                AccountMenuButton(
                  user: user!,
                  billingEnabled: billingEnabled,
                  adminEnabled: adminEnabled,
                  themeMode: themeMode,
                  localePref: localePref,
                  onSelected: onAccountAction,
                  onSelectThemeMode: onSelectThemeMode,
                  onSelectLocale: onSelectLocale,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SidebarNavTile extends StatelessWidget {
  const SidebarNavTile({
    super.key,
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
    this.badgeCount = 0,
    this.badgeColor,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;
  final int badgeCount;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: selected ? c.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
          child: Container(
            decoration: selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
                    border: Border.all(color: c.hair),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D0F172A),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  )
                : null,
            child: Stack(
              children: [
                if (selected)
                  Positioned(
                    left: 0,
                    top: 6,
                    bottom: 6,
                    child: Container(
                      width: 3,
                      decoration: BoxDecoration(
                        color: c.brand,
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: selected ? c.brand : c.inkMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected
                                ? OnCueTextStyles.emphasisWeight
                                : OnCueTextStyles.labelWeight,
                            color: selected ? c.ink : c.inkSec,
                          ),
                        ),
                      ),
                      if (badgeCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor ?? c.brand,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            badgeCount > 99 ? '99+' : '$badgeCount',
                            style: OnCueTextStyles.monoNum(
                              TextStyle(
                                fontSize: 10,
                                fontWeight: OnCueTextStyles.headingWeight,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      else if (trailingText != null)
                        Text(
                          trailingText!,
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorkspaceSidebarItem extends StatelessWidget {
  const WorkspaceSidebarItem({
    super.key,
    required this.selected,
    required this.dotColor,
    required this.label,
    required this.onTap,
    this.badgeText,
    this.isFederatedBadge = false,
  });

  final bool selected;
  final Color dotColor;
  final String label;
  final VoidCallback onTap;
  final String? badgeText;
  final bool isFederatedBadge;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Material(
        color: selected ? c.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: c.hair),
                  )
                : null,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected
                          ? OnCueTextStyles.emphasisWeight
                          : OnCueTextStyles.labelWeight,
                      color: selected ? c.ink : c.inkSec,
                    ),
                  ),
                ),
                if (badgeText != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: isFederatedBadge ? c.warnSoft : c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      badgeText!,
                      style: TextStyle(
                        fontSize: 10,
                        color: isFederatedBadge ? c.warn : c.inkSec,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

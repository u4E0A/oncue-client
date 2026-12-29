import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/network/sse_client.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';

export 'shortcuts_help_dialog.dart' show showShortcutsHelpDialog;

class DesktopShellHeader extends StatelessWidget {
  const DesktopShellHeader({
    super.key,
    required this.title,
    required this.headerSummary,
    required this.showDateStamp,
    required this.sseState,
    required this.sseNotice,
    required this.unreadNotifs,
    required this.isMac,
    required this.availableWidth,
    this.onOpenDrawer,
    required this.onOpenSearch,
    required this.onOpenNotifications,
    required this.onReconnectSse,
    required this.onShowShortcutsHelp,
  });

  final String title;
  final String? headerSummary;
  final bool showDateStamp;
  final SseConnectionState sseState;
  final String? sseNotice;
  final int unreadNotifs;
  final bool isMac;
  final double availableWidth;
  final VoidCallback? onOpenDrawer;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenNotifications;
  final VoidCallback onReconnectSse;
  final VoidCallback onShowShortcutsHelp;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final desktop = OnCueTextStyles.isDesktop;
    final shortcutLabel = isMac ? '⌘K' : 'Ctrl+K';
    final isAbnormalSse = sseState != SseConnectionState.connected;
    final showSsePill = isAbnormalSse;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final budget =
        (availableWidth -
            (showSsePill ? 128 : 0) -
            (onOpenDrawer != null ? 42 : 0)) /
        scale.clamp(1, 2);
    final searchWidth = budget >= 820 ? 260.0 : 205.0;

    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: availableWidth < 480 ? 12 : 24),
      decoration: BoxDecoration(
        color: c.canvas,
        border: Border(bottom: BorderSide(color: c.hair)),
      ),
      child: Row(
        children: [
          if (onOpenDrawer != null) ...[
            _HeaderIconButton(
              key: const ValueKey('shell-drawer-btn'),
              icon: Icons.menu,
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onTap: onOpenDrawer!,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: desktop ? -0.3 : null,
                      color: c.ink,
                    ),
                  ),
                ),
                if (showDateStamp && budget >= 650) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.hair),
                    ),
                    child: Text(
                      formatTodayStamp(locale: context.appLocale, l10n: l10n),
                      style: OnCueTextStyles.monoNum(
                        TextStyle(
                          fontSize: 11,
                          fontWeight: OnCueTextStyles.labelWeight,
                          color: c.inkSec,
                        ),
                      ),
                    ),
                  ),
                ],
                if (headerSummary != null &&
                    headerSummary!.isNotEmpty &&
                    budget >= 840) ...[
                  const SizedBox(width: 8),
                  OnCueBadge(
                    label: headerSummary!,
                    color: c.inkSec,
                    backgroundColor: c.sidebar,
                    borderColor: desktop ? null : c.hair,
                    borderRadius: OnCueTokens.radiusPill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                  ),
                ],
                if (showSsePill) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: SseStatusPill(
                      state: sseState,
                      tooltip: sseNotice,
                      onTap: onReconnectSse,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (budget < 580)
            _HeaderIconButton(
              key: const ValueKey('shell-search-btn'),
              icon: Icons.search,
              tooltip: l10n.commonSearch,
              onTap: onOpenSearch,
            )
          else
            Material(
              color: c.surface,
              borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
              child: InkWell(
                key: const ValueKey('shell-search-btn'),
                borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
                onTap: onOpenSearch,
                child: Container(
                  height: 34,
                  width: searchWidth,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
                    border: Border.all(color: desktop ? c.hair : c.hairStrong),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search, size: 15, color: c.inkMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.navSearchPlaceholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: desktop ? 12 : 12.5,
                            color: c.inkSec,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.sidebar,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: c.hair),
                        ),
                        child: Text(
                          shortcutLabel,
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 10.5, color: c.inkMuted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          _HeaderIconButton(
            key: const ValueKey('shell-notifications-btn'),
            icon: Icons.notifications_none_outlined,
            tooltip: l10n.navNotificationsDesktop,
            badgeCount: unreadNotifs,
            onTap: onOpenNotifications,
          ),
          const SizedBox(width: 8),
          _HeaderIconButton(
            key: const ValueKey('shell-help-btn'),
            icon: Icons.help_outline,
            tooltip: l10n.navShortcutsTooltip,
            onTap: onShowShortcutsHelp,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: c.surface,
            borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
            child: InkWell(
              borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
              onTap: onTap,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
                  border: Border.all(
                    color: OnCueTextStyles.isDesktop ? c.hair : c.hairStrong,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: OnCueTextStyles.isDesktop ? 16 : 17,
                  color: c.inkSec,
                ),
              ),
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -5,
              top: -5,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16),
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: c.danger,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: c.surface, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: OnCueTextStyles.monoNum(
                    TextStyle(
                      fontSize: 9.5,
                      fontWeight: OnCueTextStyles.headingWeight,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MobileShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MobileShellAppBar({
    super.key,
    required this.title,
    required this.sseState,
    required this.sseNotice,
    required this.onOpenSearch,
    required this.onReconnectSse,
  });

  final String title;
  final SseConnectionState sseState;
  final String? sseNotice;
  final VoidCallback onOpenSearch;
  final VoidCallback onReconnectSse;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: 14,
      title: Row(
        children: [
          const CueMark(size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: OnCueTextStyles.headingWeight,
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          key: const ValueKey('shell-search-btn'),
          tooltip: context.l10n.commonSearch,
          onPressed: onOpenSearch,
          icon: const Icon(Icons.search, size: 20),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SseStatusPill(
            state: sseState,
            tooltip: sseNotice,
            onTap: onReconnectSse,
          ),
        ),
      ],
    );
  }
}

class AnnouncementBanner extends StatelessWidget {
  const AnnouncementBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return OnCueBanner(
      icon: Icons.campaign_outlined,
      tone: OnCueBannerTone.brand,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      message: message,
      trailing: IconButton(
        tooltip: context.l10n.navDismissAnnouncement,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(),
        padding: const EdgeInsets.all(2),
        onPressed: onDismiss,
        icon: Icon(Icons.close, size: 15, color: c.brand),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  int _inboxCount(MyInboxResponse? inbox) {
    if (inbox == null) return 0;
    return inbox.cancelledNotices.length +
        inbox.conflicts.length +
        inbox.pendingConfirm.length +
        inbox.slotRequests.length +
        inbox.myRebalances.where((r) => r.status == 'PENDING_USER').length +
        inbox.teamAApprovals.length +
        inbox.taskNegotiations.length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(realtimeSyncProvider);
    ref.listen<String?>(billingUpdateBannerProvider, (_, next) {
      if (next == null || next.isEmpty) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next)),
        );
      }
      Future.microtask(
        () => ref.read(billingUpdateBannerProvider.notifier).state = null,
      );
    });

    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final activeInstance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final sseState =
        ref.watch(sseConnectionStateProvider).valueOrNull ??
        SseConnectionState.disconnected;
    final sseNotice = ref.watch(sseStatusNoticeProvider).valueOrNull;

    final scheduleCount =
        ref.watch(myScheduleProvider).valueOrNull?.data.scheduledTasks.length ??
        0;
    final inboxCount = _inboxCount(
      ref.watch(myInboxProvider).valueOrNull?.data,
    );
    final factsCount =
        ref.watch(myFactsProvider).valueOrNull?.data.length ?? 0;
    final unreadNotifs =
        ref.watch(notificationsProvider).valueOrNull?.data.unreadCount ?? 0;
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];

    final siteName = auth.capabilities?.site?.siteName.trim().isNotEmpty == true
        ? auth.capabilities!.site!.siteName.trim()
        : (activeInstance?.displayLabel ?? 'OnCue');
    final currentIdx = navigationShell.currentIndex;

    const titles = ['我的排期', '待处理', '项目资料', '通知中心', '设置'];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 720;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                Container(
                  width: 248,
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
                          padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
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
                                    fontWeight: FontWeight.w700,
                                    color: c.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _SidebarNavTile(
                          selected: currentIdx == 0,
                          icon: Icons.calendar_today_outlined,
                          label: '我的排期',
                          trailingText: '$scheduleCount',
                          onTap: () => navigationShell.goBranch(0),
                        ),
                        _SidebarNavTile(
                          selected: currentIdx == 1,
                          icon: Icons.inbox_outlined,
                          label: '待处理',
                          badgeCount: inboxCount,
                          onTap: () => navigationShell.goBranch(1),
                        ),
                        _SidebarNavTile(
                          selected: currentIdx == 2,
                          icon: Icons.menu_book_outlined,
                          label: '项目资料',
                          trailingText: '$factsCount',
                          onTap: () => navigationShell.goBranch(2),
                        ),
                        _SidebarNavTile(
                          selected: currentIdx == 3,
                          icon: Icons.notifications_none_outlined,
                          label: '通知中心',
                          badgeCount: unreadNotifs,
                          badgeColor: c.danger,
                          onTap: () => navigationShell.goBranch(3),
                        ),
                        _SidebarNavTile(
                          selected: currentIdx == 4,
                          icon: Icons.settings_outlined,
                          label: '设置',
                          onTap: () => navigationShell.goBranch(4),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '工作区',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: c.inkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            children: scopes
                                .where((s) => s.effectiveTier != 'PERSONAL')
                                .map((s) {
                                  final accent = parseHexColor(
                                    s.accentColor,
                                    fallback: c.brand,
                                  );
                                  return ListTile(
                                    dense: true,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    leading: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    title: Text(
                                      s.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.inkSec,
                                      ),
                                    ),
                                    onTap: () {
                                      ref
                                          .read(
                                            selectedScopeFilterProvider
                                                .notifier,
                                          )
                                          .state = s.scopeId;
                                      navigationShell.goBranch(0);
                                    },
                                  );
                                })
                                .toList(),
                          ),
                        ),
                        if (auth.user != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: c.hair)),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: c.ink,
                                  child: Text(
                                    auth.user!.displayName.isNotEmpty
                                        ? auth.user!.displayName.substring(0, 1)
                                        : 'U',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.surface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        auth.user!.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: c.ink,
                                        ),
                                      ),
                                      Text(
                                        '@${auth.user!.username}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: OnCueTextStyles.monoNum(
                                          TextStyle(
                                            fontSize: 10,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ],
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
                Expanded(
                  child: Column(
                    children: [
                      AppBar(
                        title: Text(
                          titles[currentIdx],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        actions: [
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: SseStatusPill(
                              state: sseState,
                              tooltip: sseNotice,
                            ),
                          ),
                        ],
                      ),
                      Expanded(child: navigationShell),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile layout (< 720dp)
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 14,
            title: Row(
              children: [
                const CueMark(size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titles[currentIdx],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SseStatusPill(state: sseState, tooltip: sseNotice),
              ),
            ],
          ),
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentIdx,
            onDestinationSelected: (idx) => navigationShell.goBranch(idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today),
                label: '排期',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: inboxCount > 0,
                  label: Text('$inboxCount'),
                  child: const Icon(Icons.inbox_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: inboxCount > 0,
                  label: Text('$inboxCount'),
                  child: const Icon(Icons.inbox),
                ),
                label: '待处理',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: '资料',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unreadNotifs > 0,
                  label: Text(unreadNotifs > 99 ? '99+' : '$unreadNotifs'),
                  child: const Icon(Icons.notifications_none_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unreadNotifs > 0,
                  label: Text(unreadNotifs > 99 ? '99+' : '$unreadNotifs'),
                  child: const Icon(Icons.notifications),
                ),
                label: '通知',
              ),
              const NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: '设置',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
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
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.hair),
                  )
                : null,
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? c.brand : c.inkMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
                        const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}

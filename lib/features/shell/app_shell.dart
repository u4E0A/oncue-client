import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../billing/quota_limit_dialog.dart';
import '../schedule/quick_create_task_sheet.dart';
import '../search/command_search_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

enum _AccountMenuAction {
  settings,
  workspaces,
  billing,
  themeSystem,
  themeLight,
  themeDark,
  logout,
}

String _formatWorkMinutes(int min) {
  final clamped = min.clamp(0, 1439);
  final h = (clamped ~/ 60).toString().padLeft(2, '0');
  final m = (clamped % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

String _formatTodayStamp(DateTime now) {
  const weekdays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  final mm = now.month.toString().padLeft(2, '0');
  final dd = now.day.toString().padLeft(2, '0');
  return '$mm/$dd ${weekdays[now.weekday % 7]}';
}

({String label, bool isFederated}) _tierBadge(String? tier) {
  return switch (tier) {
    'SCOPED' => (label: '仅忙闲', isFederated: false),
    'FEDERATED' => (label: '外部', isFederated: true),
    _ => (label: '共享', isFederated: false),
  };
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  String _dismissedBanner = '';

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

  void _navigateToRoute(String routePath) {
    switch (routePath) {
      case '/schedule':
        widget.navigationShell.goBranch(0);
      case '/inbox':
        widget.navigationShell.goBranch(1);
      case '/facts':
        widget.navigationShell.goBranch(2);
      case '/notifications':
        widget.navigationShell.goBranch(3);
      case '/settings':
        widget.navigationShell.goBranch(4);
      default:
        GoRouter.maybeOf(context)?.push(routePath);
    }
  }

  void _openQuickCreateFromShortcut() {
    final auth = ref.read(authControllerProvider);
    final schedule = ref.read(myScheduleProvider).valueOrNull;
    if (auth.isOfflineSession || schedule?.isFromOfflineCache == true) {
      return;
    }
    final scopes = ref.read(scopesProvider).valueOrNull?.data ?? const <Scope>[];
    final membersByScope =
        ref.read(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    final currentUserId = auth.user?.userId ?? '';
    final selectedFilter = ref.read(selectedScopeFilterProvider);
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QuickCreateTaskSheet(
        scopes: scopes,
        membersByScope: membersByScope,
        currentUserId: currentUserId,
        initialScopeId: selectedFilter == 'ALL' ? null : selectedFilter,
      ),
    );
  }

  void _openSearchDialog() {
    showCommandSearchDialog(
      context: context,
      ref: ref,
      onNavigateRoute: _navigateToRoute,
      onOpenQuickCreate: _openQuickCreateFromShortcut,
    );
  }

  void _showShortcutsHelpDialog(bool isMac) {
    final mod = isMac ? '⌘' : 'Ctrl+';
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final c = ctx.oncueColors;
        final items = <(String, String)>[
          ('${mod}K', '打开全局搜索与快速命令'),
          ('${mod}N', '快速新建日程任务'),
          ('${mod}R', '刷新当前工作区数据'),
          ('${mod}1 / 2 / 3', '切换时间轴 / 7日周视图 / 状态看板'),
        ];
        return AlertDialog(
          title: const Text('键盘快捷键'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: items
                  .map(
                    (pair) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.surfaceSubtle,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: c.hairStrong),
                            ),
                            child: Text(
                              pair.$1,
                              style: OnCueTextStyles.monoNum(
                                TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: c.ink,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              pair.$2,
                              style: TextStyle(fontSize: 12, color: c.inkSec),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openCreateScopeDialog() async {
    final ctrl = TextEditingController();
    String? err;
    var creating = false;
    final created = await showDialog<Scope?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          final c = ctx.oncueColors;
          return AlertDialog(
            title: const Text('新建团队工作区'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: '工作区名称',
                    hintText: '例如：产品研发组、周末项目',
                  ),
                ),
                if (err != null) ...[
                  const SizedBox(height: 6),
                  Text(err!, style: TextStyle(fontSize: 12, color: c.danger)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: creating ? null : () => Navigator.of(ctx).pop(),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: creating
                    ? null
                    : () async {
                        final clean = ctrl.text.trim();
                        if (clean.isEmpty) {
                          setStateDialog(() => err = '请输入工作区名称');
                          return;
                        }
                        final api = ref.read(apiClientProvider);
                        if (api == null) return;
                        setStateDialog(() {
                          creating = true;
                          err = null;
                        });
                        try {
                          final sc = await api.createScope(name: clean);
                          if (ctx.mounted) Navigator.of(ctx).pop(sc);
                        } on ApiProblemException catch (e) {
                          if (ctx.mounted) {
                            setStateDialog(() {
                              creating = false;
                              err = e.userMessage;
                            });
                            if (e.isStructuredLimitError) {
                              await showApiErrorOrQuotaDialog(
                                context: ctx,
                                ref: ref,
                                error: e,
                              );
                            }
                          }
                        } finally {
                          if (ctx.mounted) {
                            setStateDialog(() => creating = false);
                          }
                        }
                      },
                child: Text(creating ? '创建中…' : '创建'),
              ),
            ],
          );
        },
      ),
    );
    ctrl.dispose();
    if (created != null && mounted) {
      invalidateWorkspaceData(ref);
      ref.read(selectedScopeFilterProvider.notifier).state = created.scopeId;
      widget.navigationShell.goBranch(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已创建工作区「${created.name}」')),
      );
    }
  }

  Future<void> _handleAccountAction(
    _AccountMenuAction action, {
    required BuildContext context,
  }) async {
    switch (action) {
      case _AccountMenuAction.settings:
        widget.navigationShell.goBranch(4);
      case _AccountMenuAction.workspaces:
        _navigateToRoute('/settings/workspaces');
      case _AccountMenuAction.billing:
        _navigateToRoute('/billing');
      case _AccountMenuAction.themeSystem:
        await ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
      case _AccountMenuAction.themeLight:
        await ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
      case _AccountMenuAction.themeDark:
        await ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      case _AccountMenuAction.logout:
        final ok = await showConfirmDialog(
          context: context,
          title: '确认退出登录？',
          message: '退出后将清除本设备的登录凭据和本地缓存数据。',
          confirmLabel: '退出登录',
          destructive: true,
        );
        if (!ok || !mounted) return;
        await ref.read(authControllerProvider.notifier).logout();
        if (mounted) GoRouter.maybeOf(this.context)?.go('/auth');
    }
  }

  Widget _buildAnnouncementBanner(BuildContext context, String banner) {
    final c = context.oncueColors;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.brandBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.campaign_outlined, size: 16, color: c.brandHover),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              banner,
              style: TextStyle(fontSize: 12, color: c.brandHover),
            ),
          ),
          IconButton(
            tooltip: '关闭公告',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(2),
            onPressed: () => setState(() => _dismissedBanner = banner),
            icon: Icon(Icons.close, size: 15, color: c.brand),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final themeMode = ref.watch(themeModeProvider);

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
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const <Scope>[];
    final scopeFilter = ref.watch(selectedScopeFilterProvider);

    final siteName = auth.capabilities?.site?.siteName.trim().isNotEmpty == true
        ? auth.capabilities!.site!.siteName.trim()
        : (activeInstance?.displayLabel ?? 'OnCue');
    final announcementBanner =
        auth.capabilities?.site?.announcementBanner.trim() ?? '';
    final showBanner =
        announcementBanner.isNotEmpty && _dismissedBanner != announcementBanner;

    final currentIdx = widget.navigationShell.currentIndex;
    final matchedScope = scopes
        .where((s) => s.scopeId == scopeFilter)
        .firstOrNull;
    final scheduleTitle = scopeFilter == 'ALL'
        ? '我的排期'
        : (matchedScope?.effectiveTier == 'PERSONAL'
              ? '个人空间'
              : (matchedScope?.name ?? '我的排期'));
    final titles = [scheduleTitle, '待处理', '项目资料', '通知中心', '设置'];

    final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
    final shortcutLabel = isMac ? '⌘K' : 'Ctrl+K';

    final personalScopes = scopes
        .where((s) => s.effectiveTier == 'PERSONAL')
        .toList();
    final teamScopes = scopes
        .where((s) => s.effectiveTier != 'PERSONAL')
        .toList();

    final shortcuts = <ShortcutActivator, VoidCallback>{
      SingleActivator(LogicalKeyboardKey.keyK, meta: isMac, control: !isMac):
          _openSearchDialog,
      SingleActivator(LogicalKeyboardKey.keyN, meta: isMac, control: !isMac):
          _openQuickCreateFromShortcut,
      SingleActivator(LogicalKeyboardKey.keyR, meta: isMac, control: !isMac):
          () => invalidateWorkspaceData(ref),
      SingleActivator(
        LogicalKeyboardKey.digit1,
        meta: isMac,
        control: !isMac,
      ): () {
        ref.read(scheduleViewModeProvider.notifier).state =
            ScheduleViewMode.timeline;
        widget.navigationShell.goBranch(0);
      },
      SingleActivator(
        LogicalKeyboardKey.digit2,
        meta: isMac,
        control: !isMac,
      ): () {
        ref.read(scheduleViewModeProvider.notifier).state =
            ScheduleViewMode.week;
        widget.navigationShell.goBranch(0);
      },
      SingleActivator(
        LogicalKeyboardKey.digit3,
        meta: isMac,
        control: !isMac,
      ): () {
        ref.read(scheduleViewModeProvider.notifier).state =
            ScheduleViewMode.board;
        widget.navigationShell.goBranch(0);
      },
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 720;

          if (isDesktop) {
            return Scaffold(
              body: Row(
                children: [
                  Container(
                    width: 236,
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
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                14,
                                12,
                              ),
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
                              onTap: () => widget.navigationShell.goBranch(0),
                            ),
                            _SidebarNavTile(
                              selected: currentIdx == 1,
                              icon: Icons.inbox_outlined,
                              label: '待处理',
                              badgeCount: inboxCount,
                              onTap: () => widget.navigationShell.goBranch(1),
                            ),
                            _SidebarNavTile(
                              selected: currentIdx == 2,
                              icon: Icons.menu_book_outlined,
                              label: '项目资料',
                              trailingText: '$factsCount',
                              onTap: () => widget.navigationShell.goBranch(2),
                            ),
                            _SidebarNavTile(
                              selected: currentIdx == 3,
                              icon: Icons.notifications_none_outlined,
                              label: '通知中心',
                              badgeCount: unreadNotifs,
                              badgeColor: c.danger,
                              onTap: () => widget.navigationShell.goBranch(3),
                            ),
                            _SidebarNavTile(
                              selected: currentIdx == 4,
                              icon: Icons.settings_outlined,
                              label: '设置',
                              onTap: () => widget.navigationShell.goBranch(4),
                            ),
                            const SizedBox(height: 14),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 10, 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '工作区',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: c.inkMuted,
                                      ),
                                    ),
                                  ),
                                  if (!auth.isOfflineSession)
                                    IconButton(
                                      tooltip: '新建工作区',
                                      visualDensity: VisualDensity.compact,
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      onPressed: _openCreateScopeDialog,
                                      icon: Icon(
                                        Icons.add,
                                        size: 16,
                                        color: c.inkMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                children: [
                                  _WorkspaceSidebarItem(
                                    selected:
                                        currentIdx == 0 && scopeFilter == 'ALL',
                                    dotColor: c.inkMuted,
                                    label: '全部工作区',
                                    onTap: () {
                                      ref
                                              .read(
                                                selectedScopeFilterProvider
                                                    .notifier,
                                              )
                                              .state =
                                          'ALL';
                                      widget.navigationShell.goBranch(0);
                                    },
                                  ),
                                  for (final p in personalScopes)
                                    _WorkspaceSidebarItem(
                                      selected:
                                          currentIdx == 0 &&
                                          scopeFilter == p.scopeId,
                                      dotColor: c.personal,
                                      label: '个人空间',
                                      onTap: () {
                                        ref
                                                .read(
                                                  selectedScopeFilterProvider
                                                      .notifier,
                                                )
                                                .state =
                                            p.scopeId;
                                        widget.navigationShell.goBranch(0);
                                      },
                                    ),
                                  for (final s in teamScopes) ...[
                                    Builder(
                                      builder: (context) {
                                        final accent = parseHexColor(
                                          s.accentColor,
                                          fallback: c.brand,
                                        );
                                        final badge = _tierBadge(
                                          s.effectiveTier,
                                        );
                                        return _WorkspaceSidebarItem(
                                          selected:
                                              currentIdx == 0 &&
                                              scopeFilter == s.scopeId,
                                          dotColor: accent,
                                          label: s.name,
                                          badgeText: badge.label,
                                          isFederatedBadge: badge.isFederated,
                                          onTap: () {
                                            ref
                                                    .read(
                                                      selectedScopeFilterProvider
                                                          .notifier,
                                                    )
                                                    .state =
                                                s.scopeId;
                                            widget.navigationShell.goBranch(0);
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (auth.user != null)
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: c.hair),
                                  ),
                                ),
                                child: PopupMenuButton<_AccountMenuAction>(
                                  tooltip: '账号菜单',
                                  offset: const Offset(0, -12),
                                  onSelected: (act) => _handleAccountAction(
                                    act,
                                    context: context,
                                  ),
                                  itemBuilder: (ctx) => [
                                    PopupMenuItem<_AccountMenuAction>(
                                      enabled: false,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  auth.user!.displayName,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: c.ink,
                                                  ),
                                                ),
                                              ),
                                              if (auth.user!.isInstanceAdmin)
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 5,
                                                        vertical: 1,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: c.surfaceSubtle,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    '管理员',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: c.inkSec,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          Text(
                                            '@${auth.user!.username}',
                                            style: OnCueTextStyles.monoNum(
                                              TextStyle(
                                                fontSize: 11,
                                                color: c.inkMuted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuDivider(),
                                    const PopupMenuItem(
                                      value: _AccountMenuAction.settings,
                                      child: Row(
                                        children: [
                                          Icon(Icons.settings_outlined, size: 16),
                                          SizedBox(width: 8),
                                          Text('账号与偏好设置'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: _AccountMenuAction.workspaces,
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
                                        value: _AccountMenuAction.billing,
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.workspace_premium_outlined,
                                              size: 16,
                                            ),
                                            SizedBox(width: 8),
                                            Text('套餐与账单'),
                                          ],
                                        ),
                                      ),
                                    const PopupMenuDivider(),
                                    CheckedPopupMenuItem(
                                      value: _AccountMenuAction.themeSystem,
                                      checked: themeMode == ThemeMode.system,
                                      child: const Text('外观：跟随系统'),
                                    ),
                                    CheckedPopupMenuItem(
                                      value: _AccountMenuAction.themeLight,
                                      checked: themeMode == ThemeMode.light,
                                      child: const Text('外观：浅色'),
                                    ),
                                    CheckedPopupMenuItem(
                                      value: _AccountMenuAction.themeDark,
                                      checked: themeMode == ThemeMode.dark,
                                      child: const Text('外观：深色'),
                                    ),
                                    const PopupMenuDivider(),
                                    PopupMenuItem(
                                      value: _AccountMenuAction.logout,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.logout,
                                            size: 16,
                                            color: c.danger,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '退出登录',
                                            style: TextStyle(color: c.danger),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: c.ink,
                                          child: Text(
                                            auth.user!.displayName.isNotEmpty
                                                ? auth.user!.displayName
                                                      .substring(0, 1)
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
                                                '@${auth.user!.username} · '
                                                '${_formatWorkMinutes(auth.user!.preferences.workStartMin)}–'
                                                '${_formatWorkMinutes(auth.user!.preferences.workEndMin)}',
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
                                        Icon(
                                          Icons.unfold_more,
                                          size: 15,
                                          color: c.inkMuted,
                                        ),
                                      ],
                                    ),
                                  ),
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
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  titles[currentIdx],
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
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
                                  _formatTodayStamp(DateTime.now()),
                                  style: OnCueTextStyles.monoNum(
                                    TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: c.inkSec,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: OutlinedButton.icon(
                                key: const ValueKey('shell-search-btn'),
                                onPressed: _openSearchDialog,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: c.surface,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                icon: Icon(
                                  Icons.search,
                                  size: 15,
                                  color: c.inkMuted,
                                ),
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '搜索任务、资料…',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.inkSec,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.sidebar,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: c.hair),
                                      ),
                                      child: Text(
                                        shortcutLabel,
                                        style: OnCueTextStyles.monoNum(
                                          TextStyle(
                                            fontSize: 10,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: SseStatusPill(
                                state: sseState,
                                tooltip: sseNotice,
                                onTap: () => ref
                                    .read(sseClientProvider)
                                    ?.reconnectNow(),
                              ),
                            ),
                            IconButton(
                              tooltip: '键盘快捷键',
                              onPressed: () => _showShortcutsHelpDialog(isMac),
                              icon: const Icon(Icons.help_outline, size: 18),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ),
                        if (showBanner)
                          _buildAnnouncementBanner(context, announcementBanner),
                        Expanded(child: widget.navigationShell),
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
                IconButton(
                  key: const ValueKey('shell-search-btn'),
                  tooltip: '搜索',
                  onPressed: _openSearchDialog,
                  icon: const Icon(Icons.search, size: 20),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SseStatusPill(
                    state: sseState,
                    tooltip: sseNotice,
                    onTap: () => ref.read(sseClientProvider)?.reconnectNow(),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (showBanner)
                  _buildAnnouncementBanner(context, announcementBanner),
                Expanded(child: widget.navigationShell),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: currentIdx,
              onDestinationSelected: (idx) =>
                  widget.navigationShell.goBranch(idx),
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
      ),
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
            clipBehavior: Clip.antiAlias,
            decoration: selected
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.hair),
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
                                ? FontWeight.w600
                                : FontWeight.w500,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspaceSidebarItem extends StatelessWidget {
  const _WorkspaceSidebarItem({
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
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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

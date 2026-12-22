import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../schedule/quick_create_task_sheet.dart';
import '../search/command_search_dialog.dart';
import '../settings/workspace_dialogs.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'account_menu_popover.dart';
import 'desktop_sidebar.dart';
import 'shell_header_bar.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  String _dismissedBanner = '';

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
    final scopes =
        ref.read(scopesProvider).valueOrNull?.data ?? const <Scope>[];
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

  Future<void> _openCreateScopeDialog() async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const WorkspaceEditorDialog(
        title: '新建团队工作区',
        nameKey: ValueKey('shell-create-workspace-name-input'),
        submitKey: ValueKey('shell-confirm-create-workspace-btn'),
        submitLabel: '创建',
        hintText: '例如：产品研发组、周末项目',
      ),
    );
    if (result == null || !mounted) return;
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    try {
      final created = await api.createScope(
        name: result.$1,
        accentColor: result.$2,
      );
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      ref.read(selectedScopeFilterProvider.notifier).select(created.scopeId);
      widget.navigationShell.goBranch(0);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已创建工作区「${created.name}」')));
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  Future<void> _handleAccountAction(
    AccountMenuAction action, {
    required BuildContext context,
  }) async {
    switch (action) {
      case AccountMenuAction.settings:
        widget.navigationShell.goBranch(4);
      case AccountMenuAction.workspaces:
        _navigateToRoute('/settings/workspaces');
      case AccountMenuAction.billing:
        _navigateToRoute('/billing');
      case AccountMenuAction.themeSystem:
        await ref
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.system);
      case AccountMenuAction.themeLight:
        await ref
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.light);
      case AccountMenuAction.themeDark:
        await ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      case AccountMenuAction.logout:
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

  String? _buildHeaderSummary({
    required int currentIdx,
    required List<TaskCard> scheduledTasks,
    required String scopeFilter,
    required bool hideWaiting,
    required int inboxCount,
    required int factsCount,
  }) {
    if (currentIdx == 0) {
      final todayKey = toLocalDateKey(DateTime.now());
      final visible = scheduledTasks.where((t) {
        if (scopeFilter != 'ALL' && t.scopeId != scopeFilter) return false;
        if (hideWaiting && t.state == TaskState.waiting) return false;
        return t.state != TaskState.done &&
            t.state != TaskState.cancelledNotice;
      }).toList();
      final todayCount = visible
          .where(
            (t) =>
                t.dueAt != null &&
                t.timeMode != TimeMode.tbd &&
                toLocalDateKey(t.dueAt!) == todayKey,
          )
          .length;
      final readyCount = visible
          .where((t) => t.state == TaskState.ready)
          .length;
      return '今日 $todayCount 项 · $readyCount 项可执行';
    }
    if (currentIdx == 1 && inboxCount > 0) {
      return '$inboxCount 项待处理';
    }
    if (currentIdx == 2 && factsCount > 0) {
      return '$factsCount 条资料';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(billingUpdateBannerProvider, (_, next) {
      if (next == null || next.isEmpty) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(next)));
      }
      Future.microtask(
        () => ref.read(billingUpdateBannerProvider.notifier).clear(),
      );
    });

    final user = ref.watch(authControllerProvider.select((s) => s.user));
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final siteCaps = ref.watch(
      authControllerProvider.select((s) => s.capabilities?.site),
    );
    final activeInstance = ref.watch(
      instanceRegistryProvider.select((s) => s.activeInstance),
    );
    final sseState =
        ref.watch(sseConnectionStateProvider).valueOrNull ??
        SseConnectionState.disconnected;
    final sseNotice = ref.watch(sseStatusNoticeProvider).valueOrNull;
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final themeMode = ref.watch(themeModeProvider);

    final scheduledTasks =
        ref.watch(myScheduleProvider).valueOrNull?.data.scheduledTasks ??
        const <TaskCard>[];
    final scheduleCount = scheduledTasks.length;
    final inboxCount = ref.watch(inboxActionableCountProvider);
    final factsCount = ref.watch(myFactsProvider).valueOrNull?.data.length ?? 0;
    final unreadNotifs =
        ref.watch(notificationsProvider).valueOrNull?.data.unreadCount ?? 0;
    final scopes =
        ref.watch(scopesProvider).valueOrNull?.data ?? const <Scope>[];
    final scopeFilter = ref.watch(selectedScopeFilterProvider);
    final hideWaiting = ref.watch(hideWaitingProvider);

    final siteName = siteCaps?.siteName.trim().isNotEmpty == true
        ? siteCaps!.siteName.trim()
        : (activeInstance?.displayLabel ?? 'OnCue');
    final announcementBanner = siteCaps?.announcementBanner.trim() ?? '';
    final showBanner =
        announcementBanner.isNotEmpty && _dismissedBanner != announcementBanner;

    final currentIdx = widget.navigationShell.currentIndex;
    final matchedScope = scopes
        .where((s) => s.scopeId == scopeFilter)
        .firstOrNull;
    final scheduleTitle = scopeFilter == 'ALL'
        ? '我的排期'
        : (matchedScope?.displayLabel ?? '我的排期');
    final titles = [scheduleTitle, '待处理', '项目资料', '通知中心', '设置'];

    final headerSummary = _buildHeaderSummary(
      currentIdx: currentIdx,
      scheduledTasks: scheduledTasks,
      scopeFilter: scopeFilter,
      hideWaiting: hideWaiting,
      inboxCount: inboxCount,
      factsCount: factsCount,
    );

    final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
    final shortcuts = <ShortcutActivator, VoidCallback>{
      SingleActivator(LogicalKeyboardKey.keyK, meta: isMac, control: !isMac):
          _openSearchDialog,
      SingleActivator(LogicalKeyboardKey.keyN, meta: isMac, control: !isMac):
          _openQuickCreateFromShortcut,
      SingleActivator(
        LogicalKeyboardKey.keyR,
        meta: isMac,
        control: !isMac,
      ): () =>
          invalidateWorkspaceData(ref),
      SingleActivator(
        LogicalKeyboardKey.digit1,
        meta: isMac,
        control: !isMac,
      ): () {
        ref
            .read(scheduleViewModeProvider.notifier)
            .setMode(ScheduleViewMode.timeline);
        widget.navigationShell.goBranch(0);
      },
      SingleActivator(
        LogicalKeyboardKey.digit2,
        meta: isMac,
        control: !isMac,
      ): () {
        ref
            .read(scheduleViewModeProvider.notifier)
            .setMode(ScheduleViewMode.week);
        widget.navigationShell.goBranch(0);
      },
      SingleActivator(
        LogicalKeyboardKey.digit3,
        meta: isMac,
        control: !isMac,
      ): () {
        ref
            .read(scheduleViewModeProvider.notifier)
            .setMode(ScheduleViewMode.board);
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
                  DesktopSidebar(
                    siteName: siteName,
                    currentIdx: currentIdx,
                    scheduleCount: scheduleCount,
                    inboxCount: inboxCount,
                    factsCount: factsCount,
                    unreadNotifs: unreadNotifs,
                    scopes: scopes,
                    scopeFilter: scopeFilter,
                    isOfflineSession: isOfflineSession,
                    user: user,
                    billingEnabled: billingEnabled,
                    themeMode: themeMode,
                    onSelectBranch: widget.navigationShell.goBranch,
                    onCreateScope: _openCreateScopeDialog,
                    onSelectScopeFilter: (filter) {
                      ref
                          .read(selectedScopeFilterProvider.notifier)
                          .select(filter);
                      widget.navigationShell.goBranch(0);
                    },
                    onAccountAction: (action) =>
                        _handleAccountAction(action, context: context),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        DesktopShellHeader(
                          title: titles[currentIdx],
                          headerSummary: headerSummary,
                          sseState: sseState,
                          sseNotice: sseNotice,
                          isMac: isMac,
                          availableWidth: constraints.maxWidth,
                          onOpenSearch: _openSearchDialog,
                          onReconnectSse: () =>
                              ref.read(sseClientProvider)?.reconnectNow(),
                          onShowShortcutsHelp: () =>
                              showShortcutsHelpDialog(context, isMac: isMac),
                        ),
                        if (showBanner)
                          AnnouncementBanner(
                            message: announcementBanner,
                            onDismiss: () => setState(
                              () => _dismissedBanner = announcementBanner,
                            ),
                          ),
                        Expanded(child: widget.navigationShell),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            appBar: MobileShellAppBar(
              title: titles[currentIdx],
              sseState: sseState,
              sseNotice: sseNotice,
              onOpenSearch: _openSearchDialog,
              onReconnectSse: () => ref.read(sseClientProvider)?.reconnectNow(),
            ),
            body: Column(
              children: [
                if (showBanner)
                  AnnouncementBanner(
                    message: announcementBanner,
                    onDismiss: () =>
                        setState(() => _dismissedBanner = announcementBanner),
                  ),
                Expanded(child: widget.navigationShell),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: currentIdx,
              onDestinationSelected: widget.navigationShell.goBranch,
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

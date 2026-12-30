import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/sse_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../schedule/quick_create_task_sheet.dart';
import '../schedule/schedule_focus.dart';
import '../search/command_search_dialog.dart';
import '../settings/workspace_dialogs.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/desktop_navigation.dart';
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
  bool _inviteDialogOpen = false;
  String? _handledInviteCode;
  final GlobalKey<ScaffoldState> _desktopScaffoldKey =
      GlobalKey<ScaffoldState>();
  bool _isDesktopDrawerOpen = false;

  Timer? _midnightTimer;
  String _lastTodayKey = toLocalDateKey(DateTime.now());

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleSingleKeyShortcut);
    _midnightTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      final key = toLocalDateKey(DateTime.now());
      if (key != _lastTodayKey) {
        setState(() => _lastTodayKey = key);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final code = ref.read(pendingInviteCodeProvider);
      if (code != null && code.isNotEmpty) {
        unawaited(_promptPendingInvite(code));
      }
    });
  }

  Future<void> _promptPendingInvite(String code) async {
    final clean = code.trim();
    if (clean.isEmpty || _inviteDialogOpen || _handledInviteCode == clean) {
      return;
    }
    _handledInviteCode = clean;
    _inviteDialogOpen = true;
    final notifier = ref.read(pendingInviteCodeProvider.notifier);
    final api = ref.read(apiClientProvider);
    final originInstanceId = ref.read(instanceRegistryProvider).activeInstanceId;
    try {
      await notifier.clear(instanceId: originInstanceId);
      if (!mounted || api == null) return;
      if (ref.read(instanceRegistryProvider).activeInstanceId !=
          originInstanceId) {
        return;
      }
      final preview = await api.previewInvite(clean);
      if (!mounted ||
          ref.read(instanceRegistryProvider).activeInstanceId !=
              originInstanceId) {
        return;
      }
      final l10n = context.l10n;
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const ValueKey('post-auth-invite-dialog'),
          title: Text(l10n.inviteConfirmTitle),
          content: Text(
            preview.shadowTaskCount > 0
                ? l10n.inviteConfirmBodyWithTasks(
                    preview.inviterName,
                    preview.scopeName,
                    preview.shadowTaskCount,
                  )
                : l10n.inviteConfirmBody(
                    preview.inviterName,
                    preview.scopeName,
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.inviteConfirmLaterBtn),
            ),
            FilledButton(
              key: const ValueKey('post-auth-invite-accept-btn'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.inviteConfirmAcceptBtn),
            ),
          ],
        ),
      );
      if (accepted == true &&
          mounted &&
          ref.read(instanceRegistryProvider).activeInstanceId ==
              originInstanceId) {
        await api.acceptInvite(clean);
        if (!mounted ||
            ref.read(instanceRegistryProvider).activeInstanceId !=
                originInstanceId) {
          return;
        }
        invalidateWorkspaceData(ref);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.inviteAcceptedToast)),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted &&
          ref.read(instanceRegistryProvider).activeInstanceId ==
              originInstanceId) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      _handledInviteCode = null;
      _inviteDialogOpen = false;
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    HardwareKeyboard.instance.removeHandler(_handleSingleKeyShortcut);
    super.dispose();
  }

  bool _handleSingleKeyShortcut(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    final focus = FocusManager.instance.primaryFocus;
    final focusCtx = focus?.context;
    if (focusCtx != null &&
        (focusCtx.widget is EditableText ||
            focusCtx.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return false;
    }
    final hw = HardwareKeyboard.instance;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.keyZ &&
        (hw.isControlPressed || hw.isMetaPressed) &&
        !hw.isShiftPressed &&
        !hw.isAltPressed) {
      final pending = ref.read(pendingUndoProvider);
      if (pending != null &&
          identical(pending.api, ref.read(apiClientProvider)) &&
          pending.expiresAt.isAfter(DateTime.now())) {
        ref.read(pendingUndoProvider.notifier).clear();
        ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
        unawaited(pending.run());
        return true;
      }
      return false;
    }
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    if (hw.isControlPressed || hw.isMetaPressed || hw.isAltPressed) {
      return false;
    }
    final isMac = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
    final char = event.character;

    if (char == '?' || (key == LogicalKeyboardKey.slash && hw.isShiftPressed)) {
      showShortcutsHelpDialog(context, isMac: isMac);
      return true;
    }
    if (OnCueTextStyles.isDesktop && !hw.isShiftPressed) {
      if (key == LogicalKeyboardKey.keyC) {
        widget.navigationShell.goBranch(0);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.navigationShell.currentIndex == 0) {
            ScheduleFocus.navigate(composer: true);
          }
        });
        WidgetsBinding.instance.ensureVisualUpdate();
        return true;
      }
      if (widget.navigationShell.currentIndex == 0) {
        if (key == LogicalKeyboardKey.keyJ || key == LogicalKeyboardKey.keyK) {
          return ScheduleFocus.navigate(
            reverse: key == LogicalKeyboardKey.keyK,
          );
        }
        if (key == LogicalKeyboardKey.keyL) {
          final task = ScheduleFocus.selected;
          final auth = ref.read(authControllerProvider);
          if (task == null ||
              auth.isOfflineSession ||
              ref
                      .read(displayedScheduleProvider)
                      .valueOrNull
                      ?.isFromOfflineCache !=
                  false ||
              (task.assigneeId != auth.user?.userId &&
                  !task.scopeId.startsWith('personal/')) ||
              task.state == TaskState.done ||
              task.state == TaskState.cancelledNotice) {
            return false;
          }
          performTaskActionWithFeedback(
            context: context,
            ref: ref,
            task: task,
            action: TaskAction.toggleRigidity,
          );
          return true;
        }
      }
    }
    if (key == LogicalKeyboardKey.digit1) {
      ref
          .read(scheduleViewModeProvider.notifier)
          .setMode(ScheduleViewMode.timeline);
      widget.navigationShell.goBranch(0);
      return true;
    }
    if (key == LogicalKeyboardKey.digit2) {
      ref
          .read(scheduleViewModeProvider.notifier)
          .setMode(ScheduleViewMode.week);
      widget.navigationShell.goBranch(0);
      return true;
    }
    if (key == LogicalKeyboardKey.digit3) {
      ref
          .read(scheduleViewModeProvider.notifier)
          .setMode(ScheduleViewMode.board);
      widget.navigationShell.goBranch(0);
      return true;
    }
    if (key == LogicalKeyboardKey.keyE) {
      ref.read(hideWaitingProvider.notifier).toggle();
      return true;
    }
    if (widget.navigationShell.currentIndex == 0 &&
        ref.read(scheduleViewModeProvider) == ScheduleViewMode.week) {
      if (key == LogicalKeyboardKey.arrowLeft) {
        ref.read(weekOffsetProvider.notifier).prev();
        return true;
      }
      if (key == LogicalKeyboardKey.arrowRight) {
        ref.read(weekOffsetProvider.notifier).next();
        return true;
      }
      if (key == LogicalKeyboardKey.keyT) {
        ref.read(weekOffsetProvider.notifier).resetToday();
        return true;
      }
    }
    return false;
  }

  Future<void> _selectLocale(AppLocalePreference next) async {
    await ref.read(appLocalePreferenceProvider.notifier).setPreference(next);
    final auth = ref.read(authControllerProvider);
    final api = ref.read(apiClientProvider);
    if (auth.isOfflineSession || api == null) return;
    try {
      final effective = ref.read(resolvedLocaleProvider);
      final updatedUser = await api.patchPreferences({
        'locale': toAcceptLanguageTag(effective),
      });
      if (mounted && identical(ref.read(apiClientProvider), api)) {
        ref.read(authControllerProvider.notifier).updateUser(updatedUser);
      }
    } catch (_) {
      // Local preference already persisted; ignore offline sync error.
    }
  }

  void _navigateToRoute(String routePath) {
    if (OnCueTextStyles.isDesktopLayout(context) &&
        (routePath == '/settings/workspaces' || routePath == '/billing')) {
      ref
          .read(desktopSettingsTabProvider.notifier)
          .state = routePath == '/billing'
          ? DesktopSettingsTab.billing
          : DesktopSettingsTab.workspaces;
      widget.navigationShell.goBranch(4);
      return;
    }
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
    final schedule = ref.read(displayedScheduleProvider).valueOrNull;
    if (auth.isOfflineSession ||
        schedule == null ||
        schedule.isFromOfflineCache) {
      return;
    }
    final scopes =
        ref.read(scopesProvider).valueOrNull?.data ?? const <Scope>[];
    final membersByScope =
        ref.read(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    final currentUserId = auth.user?.userId ?? '';
    final selectedFilter = ref.read(selectedScopeFilterProvider);
    showQuickCreate(
      context,
      QuickCreateTaskSheet(
        withSuggestions: true,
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
    final l10n = context.l10n;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => WorkspaceEditorDialog(
        title: l10n.wsCreateTeamTitle,
        nameKey: const ValueKey('shell-create-workspace-name-input'),
        submitKey: const ValueKey('shell-confirm-create-workspace-btn'),
        submitLabel: l10n.commonCreate,
        hintText: l10n.wsCreateNameHint,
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
      ref.read(selectedScopeFilterProvider.notifier).openTeam(created.scopeId);
      widget.navigationShell.goBranch(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.wsCreatedToast(created.name))),
      );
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
        if (OnCueTextStyles.isDesktopLayout(context)) {
          ref.read(desktopSettingsTabProvider.notifier).state =
              DesktopSettingsTab.account;
        }
        widget.navigationShell.goBranch(4);
      case AccountMenuAction.workspaces:
        _navigateToRoute('/settings/workspaces');
      case AccountMenuAction.organizations:
        _navigateToRoute('/organizations');
      case AccountMenuAction.billing:
        _navigateToRoute('/billing');
      case AccountMenuAction.admin:
        if (ref.read(authControllerProvider).canAdminister) {
          await context.push('/admin');
        }
      case AccountMenuAction.logout:
        final l10n = context.l10n;
        final ok = await showConfirmDialog(
          context: context,
          title: l10n.navSignOutTitle,
          message: l10n.navSignOutMessage,
          confirmLabel: l10n.navSignOut,
          destructive: true,
        );
        if (!ok || !mounted) return;
        await ref.read(authControllerProvider.notifier).logout();
        if (mounted) GoRouter.maybeOf(this.context)?.go('/auth');
    }
  }

  String? _buildHeaderSummary({
    required AppLocalizations l10n,
    required int currentIdx,
    required List<TaskCard> scheduledTasks,
    required List<TaskCard> flexTasks,
    required String scopeFilter,
    required bool hideWaiting,
    required int inboxCount,
    required int factsCount,
  }) {
    if (currentIdx == 0) {
      final todayKey = toLocalDateKey(DateTime.now());
      final visible = scheduledTasks.where((t) {
        if (scopeFilter != 'ALL' && t.scopeId != scopeFilter) return false;
        if (hideWaiting && t.state != TaskState.ready) return false;
        return t.state != TaskState.done &&
            t.state != TaskState.cancelledNotice;
      }).toList();
      final visibleFlex = flexTasks.where((t) {
        if (scopeFilter != 'ALL' && t.scopeId != scopeFilter) return false;
        if (hideWaiting && t.state != TaskState.ready) return false;
        return t.state != TaskState.done &&
            t.state != TaskState.cancelledNotice;
      }).toList();
      final todayCount = visible
          .where(
            (t) =>
                t.dueAt != null &&
                t.timeMode == TimeMode.exact &&
                projectTaskToDaySegments(t).any((s) => s.dayKey == todayKey),
          )
          .length;
      final readyCount = [
        ...visible,
        ...visibleFlex,
      ].where((t) => t.state == TaskState.ready).length;
      return l10n.navHeaderTodaySummary(todayCount, readyCount);
    }
    if (currentIdx == 1 && inboxCount > 0) {
      return l10n.navHeaderInboxSummary(inboxCount);
    }
    if (currentIdx == 2 && factsCount > 0) {
      return l10n.navHeaderFactsSummary(factsCount);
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
    final localePref = ref.watch(appLocalePreferenceProvider);

    final team = ref.watch(teamSelectionProvider);
    final scheduledTasks =
        (ref
                    .watch(displayedScheduleProvider)
                    .valueOrNull
                    ?.data
                    .scheduledTasks ??
                const <TaskCard>[])
            .where(
              (t) => team?.memberId == null || t.assigneeId == team!.memberId,
            )
            .toList();
    final scheduleCount =
        ref
            .watch(myScheduleProvider)
            .valueOrNull
            ?.data
            .scheduledTasks
            .where(
              (t) =>
                  t.state != TaskState.done &&
                  t.state != TaskState.cancelledNotice,
            )
            .length ??
        0;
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

    final l10n = context.l10n;
    final currentIdx = widget.navigationShell.currentIndex;
    final matchedScope = scopes
        .where((s) => s.scopeId == scopeFilter)
        .firstOrNull;
    final scheduleTitle = team == null && !scopeFilter.startsWith('personal/')
        ? l10n.navScheduleDesktop
        : (matchedScope?.localizedLabel(l10n) ?? l10n.navScheduleDesktop);
    final titles = [
      scheduleTitle,
      l10n.navInbox,
      l10n.navFactsDesktop,
      l10n.navNotificationsDesktop,
      l10n.navSettings,
    ];

    final headerSummary = _buildHeaderSummary(
      l10n: l10n,
      currentIdx: currentIdx,
      scheduledTasks: scheduledTasks,
      flexTasks:
          (ref.watch(displayedScheduleProvider).valueOrNull?.data.flexTasks ??
                  const <TaskCard>[])
              .where(
                (t) => team?.memberId == null || t.assigneeId == team!.memberId,
              )
              .toList(),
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

    ref.listen<String?>(pendingInviteCodeProvider, (_, next) {
      if (next != null && next.isNotEmpty) {
        unawaited(_promptPendingInvite(next));
      }
    });

    return CallbackShortcuts(
      bindings: shortcuts,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useDesktopShell =
              OnCueTextStyles.isDesktop || constraints.maxWidth >= 720;
          final showPinnedSidebar = constraints.maxWidth >= 720;
          if (useDesktopShell) {
            Widget buildSidebar(BuildContext? drawerContext) {
              void closeDrawer() {
                if (drawerContext != null) {
                  Navigator.of(drawerContext).pop();
                }
              }

              return DesktopSidebar(
                siteName: siteName,
                currentIdx: currentIdx,
                scheduleCount: scheduleCount,
                inboxCount: inboxCount,
                factsCount: factsCount,
                unreadNotifs: unreadNotifs,
                scopes: scopes,
                scopeFilter:
                    team?.scopeId ??
                    (scopeFilter.startsWith('personal/') ? scopeFilter : 'ALL'),
                isOfflineSession: isOfflineSession,
                user: user,
                billingEnabled: billingEnabled,
                adminEnabled: ref.watch(
                  authControllerProvider.select((s) => s.canAdminister),
                ),
                themeMode: themeMode,
                localePref: localePref,
                onSelectBranch: (idx) {
                  closeDrawer();
                  if (idx == 0) {
                    ref.read(selectedScopeFilterProvider.notifier).reset();
                  }
                  widget.navigationShell.goBranch(idx);
                },
                onOpenOrganizations: () {
                  closeDrawer();
                  GoRouter.maybeOf(context)?.push('/organizations');
                },
                onCreateScope: () {
                  closeDrawer();
                  _openCreateScopeDialog();
                },
                onSelectScopeFilter: (filter) {
                  closeDrawer();
                  ref
                      .read(selectedScopeFilterProvider.notifier)
                      .openTeam(filter);
                  widget.navigationShell.goBranch(0);
                },
                onAccountAction: (action) {
                  closeDrawer();
                  _handleAccountAction(action, context: context);
                },
                onSelectThemeMode: (mode) =>
                    ref.read(themeModeProvider.notifier).setThemeMode(mode),
                onSelectLocale: _selectLocale,
              );
            }

            if (showPinnedSidebar && _isDesktopDrawerOpen) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                if (_isDesktopDrawerOpen) {
                  _desktopScaffoldKey.currentState?.closeDrawer();
                }
              });
            }

            return Scaffold(
              key: _desktopScaffoldKey,
              onDrawerChanged: (isOpened) {
                if (_isDesktopDrawerOpen != isOpened && mounted) {
                  setState(() => _isDesktopDrawerOpen = isOpened);
                } else {
                  _isDesktopDrawerOpen = isOpened;
                }
              },
              drawer: (!showPinnedSidebar || _isDesktopDrawerOpen)
                  ? Drawer(
                      width: DesktopSidebar.width,
                      shape: const RoundedRectangleBorder(),
                      child: Builder(builder: buildSidebar),
                    )
                  : null,
              body: Row(
                children: [
                  if (showPinnedSidebar) buildSidebar(null),
                  Expanded(
                    child: Column(
                      children: [
                        Builder(
                          builder: (scaffoldCtx) => DesktopShellHeader(
                            title: titles[currentIdx],
                            headerSummary: headerSummary,
                            showDateStamp: currentIdx != 4,
                            sseState: sseState,
                            sseNotice: sseNotice,
                            unreadNotifs: unreadNotifs,
                            isMac: isMac,
                            availableWidth: showPinnedSidebar
                                ? constraints.maxWidth - DesktopSidebar.width
                                : constraints.maxWidth,
                            onOpenDrawer: showPinnedSidebar
                                ? null
                                : () => Scaffold.of(scaffoldCtx).openDrawer(),
                            onOpenSearch: _openSearchDialog,
                            onOpenNotifications: () =>
                                widget.navigationShell.goBranch(3),
                            onReconnectSse: () =>
                                ref.read(sseClientProvider)?.reconnectNow(),
                            onShowShortcutsHelp: () =>
                                showShortcutsHelpDialog(context, isMac: isMac),
                          ),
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
                NavigationDestination(
                  icon: const Icon(Icons.calendar_today_outlined),
                  selectedIcon: const Icon(Icons.calendar_today),
                  label: l10n.navSchedule,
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
                  label: l10n.navInbox,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: l10n.navFacts,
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
                  label: l10n.navAlerts,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: l10n.navSettings,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

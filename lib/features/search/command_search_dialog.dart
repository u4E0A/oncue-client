import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/desktop_navigation.dart';
import '../workspace/workspace_providers.dart';

Future<void> showCommandSearchDialog({
  required BuildContext context,
  required WidgetRef ref,
  required void Function(String routePath) onNavigateRoute,
  required VoidCallback onOpenQuickCreate,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => CommandSearchDialog(
      onNavigateRoute: onNavigateRoute,
      onOpenQuickCreate: onOpenQuickCreate,
    ),
  );
}

class CommandSearchDialog extends ConsumerStatefulWidget {
  const CommandSearchDialog({
    super.key,
    required this.onNavigateRoute,
    required this.onOpenQuickCreate,
  });

  final void Function(String routePath) onNavigateRoute;
  final VoidCallback onOpenQuickCreate;

  @override
  ConsumerState<CommandSearchDialog> createState() =>
      _CommandSearchDialogState();
}

class _CommandSearchDialogState extends ConsumerState<CommandSearchDialog> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  int _generation = 0;
  bool _includeArchive = false;
  bool _loading = false;
  String? _error;
  GlobalSearchResponse _results = const GlobalSearchResponse();

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _triggerSearch({bool immediate = false}) {
    _debounce?.cancel();
    ++_generation;
    final q = _ctrl.text.trim();
    if (q.isEmpty) {
      setState(() {
        _loading = false;
        _error = null;
        _results = const GlobalSearchResponse();
      });
      return;
    }
    if (immediate) {
      unawaited(_runSearch());
    } else {
      _debounce = Timer(const Duration(milliseconds: 180), _runSearch);
    }
  }

  Future<void> _runSearch() async {
    final q = _ctrl.text.trim();
    final api = ref.read(apiClientProvider);
    if (q.isEmpty || api == null) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await api.globalSearch(q, includeArchive: _includeArchive);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = res;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = const GlobalSearchResponse();
        _loading = false;
        _error = formatLocalizedError(
          e,
          context.l10n,
          fallback: context.l10n.searchFailed,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};
    final q = _ctrl.text.trim().toLowerCase();

    final desktop = OnCueTextStyles.isDesktopLayout(context);
    String scopeName(String id) => id.startsWith('personal/')
        ? l10n.commonPersonalSpace
        : scopesById[id]?.name ?? id;
    final quickCommands =
        <
          ({
            String group,
            String title,
            String? sub,
            IconData icon,
            VoidCallback run,
          })
        >[
          (
            group: l10n.searchGroupQuick,
            title: l10n.searchCmdCreateTitle,
            sub: l10n.searchCmdCreateSub,
            icon: Icons.add_circle_outline,
            run: () {
              Navigator.of(context).pop();
              widget.onOpenQuickCreate();
            },
          ),
          (
            group: l10n.searchGroupViews,
            title: l10n.searchCmdTimelineTitle,
            sub: l10n.searchCmdTimelineSub,
            icon: Icons.view_agenda_outlined,
            run: () {
              ref
                  .read(scheduleViewModeProvider.notifier)
                  .setMode(ScheduleViewMode.timeline);
              Navigator.of(context).pop();
              widget.onNavigateRoute('/schedule');
            },
          ),
          (
            group: l10n.searchGroupViews,
            title: l10n.searchCmdWeekTitle,
            sub: l10n.searchCmdWeekSub,
            icon: Icons.calendar_view_week_outlined,
            run: () {
              ref
                  .read(scheduleViewModeProvider.notifier)
                  .setMode(ScheduleViewMode.week);
              Navigator.of(context).pop();
              widget.onNavigateRoute('/schedule');
            },
          ),
          (
            group: l10n.searchGroupViews,
            title: l10n.searchCmdBoardTitle,
            sub: l10n.searchCmdBoardSub,
            icon: Icons.view_kanban_outlined,
            run: () {
              ref
                  .read(scheduleViewModeProvider.notifier)
                  .setMode(ScheduleViewMode.board);
              Navigator.of(context).pop();
              widget.onNavigateRoute('/schedule');
            },
          ),
          (
            group: l10n.searchGroupNav,
            title: l10n.searchCmdInboxTitle,
            sub: l10n.searchCmdInboxSub,
            icon: Icons.inbox_outlined,
            run: () {
              Navigator.of(context).pop();
              widget.onNavigateRoute('/inbox');
            },
          ),
          (
            group: l10n.searchGroupNav,
            title: l10n.searchCmdFactsTitle,
            sub: l10n.searchCmdFactsSub,
            icon: Icons.menu_book_outlined,
            run: () {
              Navigator.of(context).pop();
              widget.onNavigateRoute('/facts');
            },
          ),
          (
            group: l10n.searchGroupNav,
            title: l10n.searchCmdNotifsTitle,
            sub: l10n.searchCmdNotifsSub,
            icon: Icons.notifications_none_outlined,
            run: () {
              Navigator.of(context).pop();
              widget.onNavigateRoute('/notifications');
            },
          ),
          (
            group: l10n.searchGroupNav,
            title: l10n.searchCmdWorkspacesTitle,
            sub: l10n.searchCmdWorkspacesSub,
            icon: Icons.group_outlined,
            run: () {
              Navigator.of(context).pop();
              widget.onNavigateRoute('/settings/workspaces');
            },
          ),
          (
            group: l10n.searchGroupNav,
            title: l10n.searchCmdSettingsTitle,
            sub: l10n.searchCmdSettingsSub,
            icon: Icons.settings_outlined,
            run: () {
              Navigator.of(context).pop();
              if (desktop) {
                ref.read(desktopSettingsTabProvider.notifier).state =
                    DesktopSettingsTab.account;
              }
              widget.onNavigateRoute('/settings');
            },
          ),
          for (final (tab, label, icon) in [
            if (desktop)
              (
                DesktopSettingsTab.preferences,
                l10n.desktopPrefs,
                Icons.tune_outlined,
              ),
            (
              DesktopSettingsTab.ai,
              l10n.desktopAI,
              Icons.auto_awesome_outlined,
            ),
            (DesktopSettingsTab.developer, l10n.desktopDeveloper, Icons.code),
          ])
            (
              group: l10n.searchCmdSettingsTitle,
              title: label,
              sub: null,
              icon: icon,
              run: () {
                if (desktop) {
                  ref.read(desktopSettingsTabProvider.notifier).state = tab;
                }
                Navigator.of(context).pop();
                widget.onNavigateRoute(
                  desktop ? '/settings' : '/settings/${tab.name}',
                );
              },
            ),
          for (final s in scopes.where((s) => s.effectiveTier != 'PERSONAL'))
            (
              group: l10n.searchGroupWorkspaces,
              title: l10n.searchCmdEnterWorkspace(s.name),
              sub: l10n.searchCmdEnterWorkspaceSub,
              icon: Icons.workspaces_outline,
              run: () {
                ref
                    .read(selectedScopeFilterProvider.notifier)
                    .openTeam(s.scopeId);
                Navigator.of(context).pop();
                widget.onNavigateRoute('/schedule');
              },
            ),
        ];

    final matchingCmds = q.isEmpty
        ? quickCommands
        : quickCommands
              .where(
                (cmd) =>
                    cmd.title.toLowerCase().contains(q) ||
                    (cmd.sub?.toLowerCase().contains(q) ?? false) ||
                    cmd.group.toLowerCase().contains(q),
              )
              .toList();

    final hasRemoteResults =
        _results.tasks.isNotEmpty ||
        _results.facts.isNotEmpty ||
        _results.members.isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
              child: Row(
                children: [
                  Icon(Icons.search, size: 18, color: c.inkMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('command-search-input'),
                      controller: _ctrl,
                      autofocus: true,
                      onChanged: (_) => _triggerSearch(),
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  FilterChip(
                    label: Text(
                      l10n.searchIncludeArchive,
                      style: const TextStyle(fontSize: 11),
                    ),
                    selected: _includeArchive,
                    visualDensity: VisualDensity.compact,
                    onSelected: (v) {
                      setState(() => _includeArchive = v);
                      if (_ctrl.text.trim().isNotEmpty) {
                        _triggerSearch(immediate: true);
                      }
                    },
                  ),
                  IconButton(
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.hair),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        _error!,
                        style: TextStyle(fontSize: 12, color: c.danger),
                      ),
                    ),
                  if (_results.tasks.isNotEmpty) ...[
                    _SectionTitle(l10n.searchSectionTasks),
                    ..._results.tasks.map((t) {
                      final meta = TaskStateMeta.of(t.state, c, l10n: l10n);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.check_box_outlined,
                          size: 18,
                          color: c.brand,
                        ),
                        title: Text(
                          t.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          desktop
                              ? [
                                  scopeName(t.scopeId),
                                  t.timeMode == TimeMode.exact
                                      ? formatShortDateTime(
                                          t.dueAt,
                                          locale: locale,
                                          l10n: l10n,
                                        )
                                      : formatTimeRange(
                                          t.dueAt,
                                          t.durationMinutes,
                                          t.timeMode,
                                          l10n: l10n,
                                        ),
                                  l10n.commonMinutesShort(t.durationMinutes),
                                  meta.label,
                                ].join(' · ')
                              : '${formatTimeRange(t.dueAt, t.durationMinutes, t.timeMode, locale: locale, l10n: l10n)} · ${meta.label}',
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onNavigateRoute('/tasks/${t.taskId}');
                        },
                      );
                    }),
                  ],
                  if (_results.facts.isNotEmpty) ...[
                    _SectionTitle(l10n.searchSectionFacts),
                    ..._results.facts.map((f) {
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.menu_book_outlined,
                          size: 18,
                          color: c.brand,
                        ),
                        title: Text(
                          '${f.label}: ${f.value}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${scopeName(f.scopeId)} · v${f.version} · ${f.definition}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          ref.read(factFocusProvider.notifier).state = (
                            factId: f.factId,
                            request: Object(),
                          );
                          widget.onNavigateRoute('/facts');
                        },
                      );
                    }),
                  ],
                  if (_results.members.isNotEmpty) ...[
                    _SectionTitle(l10n.searchSectionMembers),
                    ..._results.members.map((m) {
                      final scopeLabel = m.scopeId.startsWith('personal/')
                          ? l10n.commonPersonalSpace
                          : (scopesById[m.scopeId]?.name ?? m.scopeId);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.person_outline,
                          size: 18,
                          color: c.inkSec,
                        ),
                        title: Text(
                          m.username != null && m.username!.isNotEmpty
                              ? '${m.displayName} (@${m.username})'
                              : m.displayName,
                        ),
                        subtitle: Text(
                          scopeLabel,
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                        onTap: () {
                          ref
                              .read(selectedScopeFilterProvider.notifier)
                              .openTeam(m.scopeId, memberId: m.userId);
                          Navigator.of(context).pop();
                          widget.onNavigateRoute('/schedule');
                        },
                      );
                    }),
                  ],
                  if (matchingCmds.isNotEmpty) ...[
                    _SectionTitle(l10n.searchSectionCommands),
                    ...matchingCmds.map(
                      (cmd) => ListTile(
                        dense: true,
                        leading: Icon(cmd.icon, size: 18, color: c.inkMuted),
                        title: Text(cmd.title),
                        trailing: desktop
                            ? Text(
                                cmd.group,
                                style: OnCueTextStyles.bodyMuted(c),
                              )
                            : null,
                        subtitle: cmd.sub != null
                            ? Text(
                                cmd.sub!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.inkMuted,
                                ),
                              )
                            : null,
                        onTap: cmd.run,
                      ),
                    ),
                  ],
                  if (q.isNotEmpty &&
                      !_loading &&
                      !hasRemoteResults &&
                      matchingCmds.isEmpty &&
                      _error == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          l10n.searchNoResults,
                          style: TextStyle(fontSize: 12, color: c.inkMuted),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: OnCueTextStyles.emphasisWeight,
          color: c.inkMuted,
        ),
      ),
    );
  }
}

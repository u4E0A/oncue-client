import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/workspace_providers.dart';

typedef TokenOptions = ({
  String name,
  bool bot,
  List<String> scopes,
  List<String> permissions,
  int? days,
});

class TokenDialog extends ConsumerStatefulWidget {
  const TokenDialog({super.key});
  @override
  ConsumerState<TokenDialog> createState() => _TokenDialogState();
}

class _TokenDialogState extends ConsumerState<TokenDialog> {
  String _name = '';
  bool _bot = false;
  final _selected = <String>{};
  final _permissions = {'schedule:read', 'tasks:read'};
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final teams = {
      for (final s in ref.watch(scopesByIdProvider).values)
        if (s.effectiveTier != 'PERSONAL' && !s.scopeId.startsWith('personal/'))
          s.scopeId: s.name,
    };
    final selected = _selected.where(teams.containsKey).toList();
    final permissions = {
      'schedule:read': l.devGrantScheduleRead,
      'tasks:read': l.devGrantTasksRead,
      'tasks:write': l.devGrantTasksWrite,
      'tasks:act': l.devGrantTasksAct,
      'facts:read': l.devGrantFactsRead,
      'facts:write': l.devGrantFactsWrite,
      'ingest:run': l.devGrantIngestRun,
      'radar:read': l.devGrantRadarRead,
      'rebalance:act': l.devGrantRebalanceAct,
      'webhooks:manage': l.devGrantWebhooksManage,
    };
    Widget choices(Map<String, String> items, Set<String> values) => Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final entry in items.entries)
          FilterChip(
            label: Text(entry.value),
            selected: values.contains(entry.key),
            onSelected: (v) => setState(() {
              if (v) {
                values.add(entry.key);
              } else {
                values.remove(entry.key);
              }
            }),
          ),
      ],
    );
    return AlertDialog(
      scrollable: true,
      title: Text(l.desktopDevIssueBtn),
      content: SizedBox(
        width: 540,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              children: [
                OnCueSegmented(
                  value: _bot,
                  onChanged: (next) => setState(() {
                    _bot = next;
                    _selected.clear();
                  }),
                  options: [
                    OnCueSegmentedOption(
                      value: false,
                      label: l.desktopDevTokenTypePat,
                    ),
                    OnCueSegmentedOption(
                      value: true,
                      label: l.desktopDevTokenTypeBot,
                    ),
                  ],
                ),
                DropdownButton<int>(
                  value: _days,
                  items: [
                    for (final days in [7, 30, 90, 365, 0])
                      DropdownMenuItem(
                        value: days,
                        child: Text(
                          days == 0
                              ? l.desktopDevExpiryNever
                              : l.desktopDevExpiryDays(days),
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _days = v ?? _days),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: l.desktopDevTokenNamePlaceholder,
              ),
              maxLength: 60,
              onChanged: (v) => setState(() => _name = v.trim()),
            ),
            Text(_bot ? l.desktopDevBotScopeLabel : l.desktopDevPatScopeLabel),
            if (teams.isEmpty)
              Text(l.desktopDevNoTeamScopes)
            else
              choices(teams, _selected),
            const SizedBox(height: 14),
            Text(l.desktopDevShowPerms(_permissions.length)),
            choices(permissions, _permissions),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed:
              _name.isEmpty ||
                  _permissions.isEmpty ||
                  (_bot && selected.isEmpty) ||
                  selected.length != _selected.length
              ? null
              : () => Navigator.pop<TokenOptions>(context, (
                  name: _name,
                  bot: _bot,
                  scopes: selected,
                  permissions: _permissions.toList(),
                  days: _days == 0 ? null : _days,
                )),
          child: Text(l.desktopDevIssueBtn),
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/workspace_providers.dart';

typedef TokenOptions = ({
  String name,
  bool bot,
  String? botKind,
  String? organizationId,
  bool allowDirectWrite,
  List<String> scopes,
  List<String> permissions,
  int? days,
});

class TokenDialog extends ConsumerStatefulWidget {
  const TokenDialog({
    super.key,
    this.initialBot = false,
    this.initialBotKind = 'workspace',
    this.initialOrganizationId,
  });

  final bool initialBot;
  final String initialBotKind;
  final String? initialOrganizationId;

  @override
  ConsumerState<TokenDialog> createState() => _TokenDialogState();
}

class _TokenDialogState extends ConsumerState<TokenDialog> {
  String _name = '';
  late bool _bot = widget.initialBot;
  late String _botKind = widget.initialBotKind;
  late String? _organizationId = widget.initialOrganizationId;
  bool _allowDirectWrite = false;
  final _selected = <String>{};
  final _permissions = {'schedule:read', 'tasks:read'};
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(authControllerProvider.select((s) => s.user));
    final orgs = (ref.watch(organizationsProvider).valueOrNull ?? const <Organization>[])
        .where(
          (o) =>
              o.status == 'active' &&
              (o.myRole == 'OWNER' || o.myRole == 'ADMIN'),
        )
        .toList();
    final effectiveOrgId =
        _organizationId != null && orgs.any((o) => o.orgId == _organizationId)
        ? _organizationId
        : (orgs.isNotEmpty ? orgs.first.orgId : _organizationId);
    final teams = {
      for (final s in ref.watch(scopesByIdProvider).values)
        if (s.effectiveTier != 'PERSONAL' &&
            !s.scopeId.startsWith('personal/') &&
            (!_bot ||
                _botKind != 'organization' ||
                (effectiveOrgId != null && s.organizationId == effectiveOrgId)))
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

    final personalScope = user?.personalScopeId ?? '';
    final canSubmit =
        _name.isNotEmpty &&
        _permissions.isNotEmpty &&
        (!_bot ||
            (_botKind == 'personal' && personalScope.isNotEmpty) ||
            (_botKind == 'workspace' &&
                selected.isNotEmpty &&
                selected.length == _selected.length) ||
            (_botKind == 'organization' &&
                effectiveOrgId != null &&
                effectiveOrgId.isNotEmpty));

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
            if (_bot) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: ValueKey('bot-kind-$_botKind'),
                initialValue: _botKind,
                decoration: InputDecoration(labelText: l.botKindLabel),
                items: [
                  DropdownMenuItem(
                    value: 'personal',
                    child: Text(l.botKindPersonal),
                  ),
                  DropdownMenuItem(
                    value: 'workspace',
                    child: Text(l.botKindWorkspace),
                  ),
                  DropdownMenuItem(
                    value: 'organization',
                    child: Text(l.botKindOrganization),
                  ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _botKind = v;
                    _selected.clear();
                  });
                },
              ),
              if (_botKind == 'personal')
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _allowDirectWrite,
                  onChanged: (v) => setState(() => _allowDirectWrite = v),
                  title: Text(l.botAllowDirectWrite),
                  subtitle: Text(l.botAllowDirectWriteHint),
                ),
              if (_botKind == 'organization' && orgs.isNotEmpty) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('bot-org-$effectiveOrgId'),
                  initialValue: effectiveOrgId,
                  decoration: InputDecoration(labelText: l.botSelectOrgLabel),
                  items: [
                    for (final org in orgs)
                      DropdownMenuItem(value: org.orgId, child: Text(org.name)),
                  ],
                  onChanged: (v) => setState(() => _organizationId = v),
                ),
              ],
            ],
            const SizedBox(height: 10),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: l.desktopDevTokenNamePlaceholder,
              ),
              maxLength: 60,
              onChanged: (v) => setState(() => _name = v.trim()),
            ),
            if (!_bot || _botKind != 'personal') ...[
              Text(
                _bot ? l.desktopDevBotScopeLabel : l.desktopDevPatScopeLabel,
              ),
              if (teams.isEmpty)
                Text(l.desktopDevNoTeamScopes)
              else
                choices(teams, _selected),
            ],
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
          onPressed: !canSubmit
              ? null
              : () => Navigator.pop<TokenOptions>(context, (
                  name: _name,
                  bot: _bot,
                  botKind: _bot ? _botKind : null,
                  organizationId: _bot && _botKind == 'organization'
                      ? effectiveOrgId
                      : null,
                  allowDirectWrite:
                      _bot && _botKind == 'personal' && _allowDirectWrite,
                  scopes: _bot && _botKind == 'personal'
                      ? [personalScope]
                      : selected,
                  permissions: _permissions.toList(),
                  days: _days == 0 ? null : _days,
                )),
          child: Text(l.desktopDevIssueBtn),
        ),
      ],
    );
  }
}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/workspace_providers.dart';
import 'settings_actions.dart';
import 'token_dialog.dart';

final _subscriptionsProvider =
    FutureProvider.autoDispose<List<WebhookSubscription>>((ref) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const <WebhookSubscription>[];
      return api.webhookSubscriptions();
    });
final _logProvider = FutureProvider.autoDispose
    .family<List<DeliveryLog>, String>((ref, id) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const <DeliveryLog>[];
      return api.webhookDeliveries(id);
    });

class DeveloperSettings extends ConsumerStatefulWidget {
  const DeveloperSettings({super.key});
  @override
  ConsumerState<DeveloperSettings> createState() => _DevState();
}

const _kWebhookEvents = <String>[
  'task.created',
  'task.updated',
  'task.cancelled',
  'task.declined',
  'task.handed_off',
  'task.negotiation_submitted',
  'task.negotiation_resolved',
  'fact.created',
  'fact.value_updated',
  'fact.definition_changed',
  'rebalance.requested',
  'rebalance.approved',
  'rebalance.declined',
  'rebalance.deferred_to_team_a',
  'rebalance.handed_off',
  'rebalance.rejected_rollback',
  'rebalance.withdrawn',
  'member.added',
  'member.shadow_promoted',
  'scope.member_removed',
];

class _DevState extends ConsumerState<DeveloperSettings> with SettingsActions {
  final _url = TextEditingController();
  String _webhookScopeId = '';
  List<String> _webhookEvents = ['*'];
  String? _expanded;
  bool _busyOnly = true;
  bool _remote = false;

  void _toggleWebhookEvent(String ev) {
    setState(() {
      if (ev == '*') {
        _webhookEvents = ['*'];
        return;
      }
      final base = _webhookEvents.where((x) => x != '*').toList();
      if (base.contains(ev)) {
        base.remove(ev);
      } else {
        base.add(ev);
      }
      _webhookEvents = base.isEmpty ? ['*'] : base;
    });
  }
  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _confirm(
    String label,
    String message,
    Future<void> Function(OnCueApiClient) action,
  ) async {
    if (await showConfirmDialog(
      context: context,
      title: label,
      message: message,
      confirmLabel: label,
      destructive: true,
    )) {
      await runAction(action);
    }
  }

  Future<void> _newToken() async {
    final l = context.l10n;
    final options = await showDialog<TokenOptions>(
      context: context,
      builder: (_) => const TokenDialog(),
    );
    if (options == null || !mounted) return;
    await runAction((api) async {
      final token = await api.issueToken(
        name: options.name,
        bot: options.bot,
        botKind: options.botKind,
        organizationId: options.organizationId,
        allowDirectWrite: options.allowDirectWrite,
        scopes: options.scopes,
        permissions: options.permissions,
        days: options.days,
      );
      if (!mounted) return;
      ref.invalidate(developerTokensProvider);
      await showOnce(l.desktopDevTokenCopyLabel, token);
    });
  }

  Widget _records<T>(
    AsyncValue<List<T>> records,
    VoidCallback retry,
    Widget Function(T) render,
  ) => records.when(
    loading: () => const LinearProgressIndicator(minHeight: 2),
    error: (_, _) =>
        ErrorRetryCard(message: context.l10n.desktopLoadError, onRetry: retry),
    data: (list) => list.isEmpty
        ? Text(
            context.l10n.desktopEmpty,
            style: OnCueTextStyles.bodyMuted(context.oncueColors),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in list) ...[
                const Divider(height: 12),
                render(row),
              ],
            ],
          ),
  );

  String _botGrantStatusLabel(String status) {
    final l = context.l10n;
    return switch (status) {
      'pending' => l.botGrantStatusPending,
      'active' => l.botGrantStatusActive,
      'paused' => l.botGrantStatusPaused,
      'revoked' => l.botGrantStatusRevoked,
      _ => status,
    };
  }

  Future<void> _addBotGrant(DeveloperToken token) async {
    final l = context.l10n;
    final allScopes = ref.read(scopesByIdProvider).values.toList();
    final existing = token.grants
        .where((g) => g.status != 'revoked')
        .map((g) => g.scopeId)
        .toSet();
    final candidates = allScopes.where((s) {
      if (existing.contains(s.scopeId)) return false;
      if (token.botKind == 'organization' && token.organizationId != null) {
        return !s.scopeId.startsWith('personal/') &&
            s.organizationId == token.organizationId;
      }
      if (token.botKind == 'personal') return true;
      return !s.scopeId.startsWith('personal/');
    }).toList();
    if (candidates.isEmpty) {
      if (mounted) {
        showOnCueSnackBar(context, l.botNoScopesAvailable);
      }
      return;
    }
    final basePerms = token.permissions.isNotEmpty
        ? token.permissions
        : const <String>['tasks:read', 'schedule:read'];
    var chosenScope = candidates.first.scopeId;
    final selectedPerms = basePerms.toSet();
    int? expiresDays;
    final selected = await showDialog<(String, List<String>, int?)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l.botAddGrantBtn),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: chosenScope,
                    decoration: InputDecoration(
                      labelText: l.botSelectScopeLabel,
                    ),
                    items: [
                      for (final s in candidates)
                        DropdownMenuItem(value: s.scopeId, child: Text(s.name)),
                    ],
                    onChanged: (v) {
                      if (v != null) setLocal(() => chosenScope = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    initialValue: expiresDays,
                    decoration: InputDecoration(
                      labelText: l.botGrantExpiryLabel,
                    ),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(l.desktopDevExpiryNever),
                      ),
                      for (final d in const [30, 90, 365])
                        DropdownMenuItem<int?>(
                          value: d,
                          child: Text(l.desktopDevExpiryDays(d)),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => expiresDays = v),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.botGrantPermsLabel,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final p in basePerms)
                        FilterChip(
                          label: Text(p, style: const TextStyle(fontSize: 11)),
                          selected: selectedPerms.contains(p),
                          onSelected: (on) => setLocal(() {
                            if (on) {
                              selectedPerms.add(p);
                            } else {
                              selectedPerms.remove(p);
                            }
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              onPressed: selectedPerms.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, (
                      chosenScope,
                      selectedPerms.toList(),
                      expiresDays,
                    )),
              child: Text(l.commonConfirm),
            ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    await runAction((api) async {
      await api.upsertBotGrant(
        token.id,
        scopeId: selected.$1,
        permissions: selected.$2,
        expiresDays: selected.$3,
      );
      if (mounted) {
        ref.invalidate(developerTokensProvider);
        ref.invalidate(scopeBotGrantsProvider);
        showOnCueSnackBar(context, l.botGrantUpdatedToast);
      }
    });
  }

  Future<void> _editBotGrantPerms(
    DeveloperToken token,
    BotScopeGrant grant,
  ) async {
    final l = context.l10n;
    final pool = <String>{...token.permissions, ...grant.permissions}.toList();
    if (pool.isEmpty) return;
    final selected = grant.permissions.toSet();
    final chosen = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l.botGrantEditPermsBtn),
          content: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final p in pool)
                FilterChip(
                  label: Text(p, style: const TextStyle(fontSize: 11)),
                  selected: selected.contains(p),
                  onSelected: (on) => setLocal(() {
                    if (on) {
                      selected.add(p);
                    } else {
                      selected.remove(p);
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, selected.toList()),
              child: Text(l.commonSave),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await runAction((api) async {
      await api.patchBotGrant(token.id, grant.grantId, permissions: chosen);
      if (mounted) {
        ref.invalidate(developerTokensProvider);
        ref.invalidate(scopeBotGrantsProvider);
        showOnCueSnackBar(context, l.botGrantUpdatedToast);
      }
    });
  }

  Future<void> _editWebhookEvents(WebhookSubscription hook) async {
    final l = context.l10n;
    var selected = List<String>.from(hook.events);
    if (selected.isEmpty) selected = ['*'];
    final chosen = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l.webhookEditEventsBtn),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  FilterChip(
                    label: Text(l.desktopDevWebhookEventsAll),
                    selected: selected.contains('*'),
                    onSelected: (_) => setLocal(() => selected = ['*']),
                  ),
                  for (final ev in _kWebhookEvents)
                    FilterChip(
                      label: Text(
                        ev,
                        style: OnCueTextStyles.monoNum(
                          const TextStyle(fontSize: 10),
                        ),
                      ),
                      selected: selected.contains(ev),
                      onSelected: (_) => setLocal(() {
                        final base = selected.where((x) => x != '*').toList();
                        if (base.contains(ev)) {
                          base.remove(ev);
                        } else {
                          base.add(ev);
                        }
                        selected = base.isEmpty ? ['*'] : base;
                      }),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected),
              child: Text(l.commonSave),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await runAction((api) async {
      await api.updateWebhook(hook.id, events: chosen);
      if (mounted) {
        ref.invalidate(_subscriptionsProvider);
      }
    });
  }

  String _date(DateTime date) =>
      formatShortDateTime(date, locale: context.appLocale, l10n: context.l10n);
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.oncueColors;
    final scopes = ref.watch(scopesByIdProvider);
    final base =
        ref
            .watch(apiClientProvider)
            ?.baseUrl
            .replaceFirst(RegExp(r'/+$'), '') ??
        '';
    final config = const JsonEncoder.withIndent('  ').convert({
      'mcpServers': {
        'oncue': _remote
            ? {
                'url': '$base/api/v1/mcp',
                'headers': {
                  'Authorization': 'Bearer ${l.desktopDevMcpTokenPlaceholder}',
                },
              }
            : {
                'command': 'python',
                'args': ['-m', 'oncue', 'mcp'],
                'env': {
                  'ONCUE_BASE_URL': base,
                  'ONCUE_TOKEN': l.desktopDevMcpTokenPlaceholder,
                },
              },
      },
    });
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 14),
      children: [
        OnCueSectionCard(
          title: l.desktopDevTokensHeading,
          trailing: OutlinedButton.icon(
            onPressed: saving ? null : _newToken,
            icon: const Icon(Icons.add, size: 15),
            label: Text(l.desktopDevIssueBtn),
          ),
          child: _records(
            ref.watch(developerTokensProvider),
            () => ref.invalidate(developerTokensProvider),
            (token) {
              final kindLabel = switch (token.botKind) {
                'personal' => l.botKindPersonal,
                'organization' => l.botKindOrganization,
                'workspace' => l.botKindWorkspace,
                _ => token.type.toUpperCase(),
              };
              final description = [
                '${token.prefix}… · $kindLabel',
                if (token.scopes.isNotEmpty)
                  l.desktopDevScopesPrefix(
                    token.scopes
                        .map((id) => scopes[id]?.name ?? l.commonUnknown)
                        .join(', '),
                  ),
                token.expires == null
                    ? l.desktopDevNeverExpires
                    : l.desktopDevExpiresPrefix(_date(token.expires!)),
                if (token.used != null)
                  l.desktopDevLastUsedPrefix(_date(token.used!)),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              token.name,
                              style: OnCueTextStyles.listTitle(c),
                            ),
                            Text(
                              description.join(' · '),
                              style: OnCueTextStyles.bodyMuted(c),
                            ),
                            if (token.permissions.isNotEmpty)
                              Text(
                                token.permissions.join(' · '),
                                style: OnCueTextStyles.monoNum(
                                  TextStyle(fontSize: 11, color: c.inkMuted),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (token.type == 'bot')
                        TextButton(
                          onPressed: () async {
                            final api = ref.read(apiClientProvider);
                            if (api == null) return;
                            final List<BotAuditLog> audits;
                            try {
                              audits = await api.listBotAudits(token.id);
                            } catch (err) {
                              if (context.mounted) {
                                showOnCueSnackBar(
                                  context,
                                  formatLocalizedError(
                                    err,
                                    l,
                                    fallback: l.commonOperationFailed,
                                  ),
                                );
                              }
                              return;
                            }
                            if (!context.mounted) return;
                            await showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(l.botAuditTitle),
                                content: SizedBox(
                                  width: 480,
                                  child: audits.isEmpty
                                      ? Text(l.botAuditEmpty)
                                      : ListView(
                                          shrinkWrap: true,
                                          children: [
                                            for (final a in audits)
                                              ListTile(
                                                dense: true,
                                                title: Text(
                                                  '${a.action} · ${a.decision}',
                                                ),
                                                subtitle: Text(a.summary),
                                              ),
                                          ],
                                        ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: Text(l.commonConfirm),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Text(l.botAuditBtn),
                        ),
                      if (token.revoked)
                        Text(
                          l.desktopDevRevoked,
                          style: OnCueTextStyles.bodyMuted(c),
                        )
                      else
                        TextButton(
                          onPressed: saving
                              ? null
                              : () => _confirm(
                                  l.desktopDevRevokeConfirm,
                                  l.desktopRevoke,
                                  (api) async {
                                    await api.revokeDeveloperToken(token.id);
                                    if (mounted) {
                                      ref.invalidate(developerTokensProvider);
                                    }
                                  },
                                ),
                          child: Text(
                            l.desktopDevRevokeBtn,
                            style: TextStyle(color: c.danger),
                          ),
                        ),
                    ],
                  ),
                  if (token.type == 'bot' &&
                      (token.grants.isNotEmpty || !token.revoked)) ...[
                    const SizedBox(height: 6),
                    for (final g in token.grants)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${scopes[g.scopeId]?.name ?? g.scopeId} · ${_botGrantStatusLabel(g.status)} · v${g.grantVersion}',
                              style: TextStyle(
                                fontSize: 12,
                                color: g.status == 'active'
                                    ? c.ready
                                    : g.status == 'pending'
                                    ? c.warn
                                    : c.inkMuted,
                              ),
                            ),
                          ),
                          if (!token.revoked && g.status != 'revoked') ...[
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => _editBotGrantPerms(token, g),
                              child: Text(l.botGrantEditPermsBtn),
                            ),
                            if (g.status != 'active')
                              TextButton(
                                onPressed: saving
                                    ? null
                                    : () => runAction((api) async {
                                        await api.patchBotGrant(
                                          token.id,
                                          g.grantId,
                                          status: 'active',
                                        );
                                        if (mounted) {
                                          ref.invalidate(
                                            developerTokensProvider,
                                          );
                                          ref.invalidate(
                                            scopeBotGrantsProvider,
                                          );
                                          showOnCueSnackBar(
                                            this.context,
                                            l.botGrantUpdatedToast,
                                          );
                                        }
                                      }),
                                child: Text(
                                  g.status == 'paused'
                                      ? l.botResumeBtn
                                      : l.botGrantApproveBtn,
                                ),
                              ),
                            if (g.status == 'active')
                              TextButton(
                                onPressed: saving
                                    ? null
                                    : () => runAction((api) async {
                                        await api.patchBotGrant(
                                          token.id,
                                          g.grantId,
                                          status: 'paused',
                                        );
                                        if (mounted) {
                                          ref.invalidate(
                                            developerTokensProvider,
                                          );
                                          ref.invalidate(
                                            scopeBotGrantsProvider,
                                          );
                                          showOnCueSnackBar(
                                            this.context,
                                            l.botGrantUpdatedToast,
                                          );
                                        }
                                      }),
                                child: Text(l.botPauseBtn),
                              ),
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => runAction((api) async {
                                      await api.revokeBotGrant(
                                        token.id,
                                        g.grantId,
                                      );
                                      if (mounted) {
                                        ref.invalidate(developerTokensProvider);
                                        ref.invalidate(scopeBotGrantsProvider);
                                        showOnCueSnackBar(
                                          this.context,
                                          l.botGrantUpdatedToast,
                                        );
                                      }
                                    }),
                              child: Text(
                                l.admRevoke,
                                style: TextStyle(color: c.danger),
                              ),
                            ),
                          ],
                        ],
                      ),
                    if (!token.revoked)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: saving ? null : () => _addBotGrant(token),
                          icon: const Icon(Icons.add, size: 14),
                          label: Text(l.botAddGrantBtn),
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        OnCueSectionCard(
          title: l.desktopDevWebhooksHeading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _url,
                      enabled: !saving,
                      decoration: InputDecoration(
                        labelText: l.desktopDevWebhookUrlLabel,
                        hintText: 'https://',
                      ),
                    ),
                  ),
                  if (scopes.values.any(
                    (s) =>
                        s.effectiveTier != 'PERSONAL' &&
                        !s.scopeId.startsWith('personal/'),
                  ))
                    Builder(
                      builder: (_) {
                        final teamScopes = scopes.values
                            .where(
                              (s) =>
                                  s.effectiveTier != 'PERSONAL' &&
                                  !s.scopeId.startsWith('personal/'),
                            )
                            .toList();
                        final resolvedScopeId =
                            _webhookScopeId.isEmpty ||
                                teamScopes.any(
                                  (s) => s.scopeId == _webhookScopeId,
                                )
                            ? _webhookScopeId
                            : '';
                        return SizedBox(
                          width: 210,
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('webhook-scope-$resolvedScopeId'),
                            isExpanded: true,
                            initialValue: resolvedScopeId,
                            decoration: InputDecoration(
                              labelText: l.desktopDevWebhookScopeAria,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: '',
                                child: Text(l.desktopDevWebhookScopeAll),
                              ),
                              for (final s in teamScopes)
                                DropdownMenuItem(
                                  value: s.scopeId,
                                  child: Text(
                                    s.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: saving
                                ? null
                                : (v) => setState(
                                    () => _webhookScopeId = v ?? '',
                                  ),
                          ),
                        );
                      },
                    ),
                  ValueListenableBuilder(
                    valueListenable: _url,
                    builder: (_, text, _) {
                      final uri = Uri.tryParse(text.text.trim());
                      final valid =
                          uri != null &&
                          {'https', 'http'}.contains(uri.scheme) &&
                          uri.host.isNotEmpty &&
                          uri.userInfo.isEmpty;
                      final resolvedScopeId =
                          _webhookScopeId.isEmpty ||
                              scopes.values.any(
                                (s) =>
                                    s.scopeId == _webhookScopeId &&
                                    s.effectiveTier != 'PERSONAL' &&
                                    !s.scopeId.startsWith('personal/'),
                              )
                          ? _webhookScopeId
                          : '';
                      return OutlinedButton(
                        onPressed: saving || !valid
                            ? null
                            : () => runAction((api) async {
                                final secret = await api.addWebhook(
                                  text.text.trim(),
                                  events: _webhookEvents,
                                  scopeId: resolvedScopeId.isEmpty
                                      ? null
                                      : resolvedScopeId,
                                );
                                if (!mounted) return;
                                _url.clear();
                                setState(() {
                                  _webhookScopeId = '';
                                  _webhookEvents = ['*'];
                                });
                                ref.invalidate(_subscriptionsProvider);
                                await showOnce(
                                  l.desktopDevWebhookSecretLabel,
                                  secret,
                                );
                              }),
                        child: Text(l.desktopDevWebhookAdd),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  FilterChip(
                    key: const ValueKey('webhook-ev-all'),
                    label: Text(
                      l.desktopDevWebhookEventsAll,
                      style: const TextStyle(fontSize: 11),
                    ),
                    selected: _webhookEvents.contains('*'),
                    onSelected: saving
                        ? null
                        : (_) => _toggleWebhookEvent('*'),
                  ),
                  for (final ev in _kWebhookEvents)
                    FilterChip(
                      key: ValueKey('webhook-ev-$ev'),
                      label: Text(
                        ev,
                        style: OnCueTextStyles.monoNum(
                          const TextStyle(fontSize: 10),
                        ),
                      ),
                      selected: _webhookEvents.contains(ev),
                      onSelected: saving ? null : (_) => _toggleWebhookEvent(ev),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _records(
                ref.watch(_subscriptionsProvider),
                () => ref.invalidate(_subscriptionsProvider),
                (hook) {
                  final uri = Uri.tryParse(hook.url);
                  final display =
                      uri != null &&
                          uri.host.isNotEmpty &&
                          {'http', 'https'}.contains(uri.scheme)
                      ? '${uri.origin}${uri.path}'
                      : l.commonUnknown;
                  final currentUserId =
                      ref.read(authControllerProvider).user?.userId;
                  final hookScope =
                      (hook.scopeId != null && hook.scopeId!.isNotEmpty)
                      ? scopes[hook.scopeId!]
                      : null;
                  final scopeMembers = hookScope != null
                      ? (ref.read(membersByScopeProvider).valueOrNull?.data[
                              hookScope.scopeId] ??
                            const <ScopeMember>[])
                      : const <ScopeMember>[];
                  final isScopeAdmin =
                      currentUserId != null &&
                      scopeMembers.any(
                        (m) =>
                            m.userId == currentUserId &&
                            m.status == MemberStatus.active &&
                            (m.role == ScopeRole.owner ||
                                m.role == ScopeRole.admin),
                      );
                  final isOrgAdmin =
                      hookScope?.organizationId != null &&
                      (ref.read(organizationsProvider).valueOrNull ??
                              const <Organization>[])
                          .any(
                            (o) =>
                                o.orgId == hookScope!.organizationId &&
                                o.status == 'active' &&
                                (o.myRole == 'OWNER' || o.myRole == 'ADMIN'),
                          );
                  final canManageHook =
                      currentUserId == null ||
                      hook.createdBy == null ||
                      hook.createdBy!.isEmpty ||
                      hook.createdBy == currentUserId ||
                      (hook.scopeId != null &&
                          hook.scopeId!.isNotEmpty &&
                          (isScopeAdmin || isOrgAdmin));
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  display,
                                  style: OnCueTextStyles.monoNum(
                                    TextStyle(fontSize: 12, color: c.ink),
                                  ),
                                ),
                                Text(
                                  [
                                    hook.active
                                        ? l.desktopActive
                                        : l.desktopInactive,
                                    if (hook.scopeId != null &&
                                        hook.scopeId!.isNotEmpty)
                                      scopes[hook.scopeId]?.name ??
                                          hook.scopeId!,
                                    ...hook.events,
                                  ].join(' · '),
                                  style: OnCueTextStyles.bodyMuted(c),
                                ),
                              ],
                            ),
                          ),
                          if (canManageHook) ...[
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => _editWebhookEvents(hook),
                              child: Text(l.webhookEditEventsBtn),
                            ),
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => runAction((api) async {
                                      await api.updateWebhook(
                                        hook.id,
                                        active: !hook.active,
                                      );
                                      if (mounted) {
                                        ref.invalidate(_subscriptionsProvider);
                                      }
                                    }),
                              child: Text(
                                hook.active
                                    ? l.desktopDevWebhookPause
                                    : l.desktopDevWebhookResume,
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(
                                () => _expanded = _expanded == hook.id
                                    ? null
                                    : hook.id,
                              ),
                              child: Text(l.desktopDevShowLogs),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: c.danger,
                              ),
                              tooltip: l.commonDelete,
                              onPressed: saving
                                  ? null
                                  : () => _confirm(
                                      l.commonDelete,
                                      l.desktopRemoveHook,
                                      (api) async {
                                        await api.removeWebhook(hook.id);
                                        if (mounted) {
                                          ref.invalidate(_subscriptionsProvider);
                                        }
                                      },
                                    ),
                            ),
                          ],
                        ],
                      ),
                      if (canManageHook && _expanded == hook.id)
                        _records(
                          ref.watch(_logProvider(hook.id)),
                          () => ref.invalidate(_logProvider(hook.id)),
                          (log) => Row(
                            children: [
                              Expanded(
                                child: Text(
                                  [
                                    log.status,
                                    if (log.code != null) 'HTTP ${log.code}',
                                    l.desktopDevAttemptCount(log.attempts),
                                    if (log.updated != null)
                                      _date(log.updated!),
                                    log.event,
                                  ].join(' · '),
                                  style: OnCueTextStyles.bodyMuted(c),
                                ),
                              ),
                              TextButton(
                                onPressed: saving
                                    ? null
                                    : () => _confirm(
                                        l.desktopDevReplay,
                                        l.desktopReplayConfirm,
                                        (api) async {
                                          await api.replayDelivery(
                                            hook.id,
                                            log.id,
                                          );
                                          if (!mounted) return;
                                          ref.invalidate(_logProvider(hook.id));
                                          showOnCueSnackBar(
                                            this.context,
                                            l.desktopDevReplayed,
                                          );
                                        },
                                      ),
                                child: Text(l.desktopDevReplay),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OnCueSectionCard(
          title: l.desktopDevIcsHeading,
          subtitle: l.desktopDevIcsDesc,
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OnCueSegmented(
                value: _busyOnly,
                onChanged: (v) => setState(() => _busyOnly = v),
                enabled: !saving,
                options: [
                  OnCueSegmentedOption(
                    value: true,
                    label: l.desktopDevIcsPrivacyBusy,
                  ),
                  OnCueSegmentedOption(
                    value: false,
                    label: l.desktopDevIcsPrivacyFull,
                  ),
                ],
              ),
              OutlinedButton(
                onPressed: saving
                    ? null
                    : () => runAction((api) async {
                        final privacy = _busyOnly ? 'busy_only' : 'full';
                        final token = await api.issueToken(
                          name: l.desktopDevIcsTokenName,
                          bot: false,
                          scopes: const [],
                          permissions: const ['schedule:read'],
                        );
                        if (!mounted) return;
                        ref.invalidate(developerTokensProvider);
                        await showOnce(
                          l.desktopDevIcsLinkLabel,
                          '$base/api/v1/me/calendar.ics?privacy=$privacy&token=${Uri.encodeQueryComponent(token)}',
                        );
                      }),
                child: Text(l.desktopDevIcsGenerate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OnCueSectionCard(
          title: l.desktopDevMcpHeading,
          subtitle: l.desktopDevMcpDesc,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OnCueSegmented(
                    value: _remote,
                    onChanged: (v) => setState(() => _remote = v),
                    options: [
                      OnCueSegmentedOption(
                        value: false,
                        label: l.desktopDevMcpStdio,
                      ),
                      OnCueSegmentedOption(
                        value: true,
                        label: l.desktopDevMcpHttp,
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: config)),
                    icon: const Icon(Icons.copy_outlined, size: 14),
                    label: Text(
                      _remote
                          ? l.desktopDevMcpCopyHttp
                          : l.desktopDevMcpCopyStdio,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                config,
                style: OnCueTextStyles.monoNum(
                  TextStyle(fontSize: 12, color: c.inkSec),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

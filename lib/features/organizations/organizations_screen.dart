import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../settings/token_dialog.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'password_confirm_dialog.dart';

enum _OrgTab { overview, members, scopes, bots, audit }

class OrganizationsScreen extends ConsumerStatefulWidget {
  const OrganizationsScreen({super.key});

  @override
  ConsumerState<OrganizationsScreen> createState() =>
      _OrganizationsScreenState();
}

class _OrganizationsScreenState extends ConsumerState<OrganizationsScreen> {
  String? _selectedOrgId;
  _OrgTab _tab = _OrgTab.overview;
  bool _busy = false;
  int _rev = 0;

  OrganizationUsageSummary? _usage;
  List<OrganizationMember> _members = const [];
  List<OrganizationInvite> _invites = const [];
  List<OrganizationScopeRow> _scopes = const [];
  List<OrganizationScopeTransfer> _transfers = const [];
  List<DeveloperToken> _bots = const [];
  List<OrganizationAuditLog> _logs = const [];
  int _auditTotal = 0;
  int _auditOffset = 0;
  String _auditAppliedAction = '';
  bool _showArchived = false;
  List<Organization> _archivedOrgsCache = const [];
  String? _detailError;

  final _inviteUsernameCtrl = TextEditingController();
  final _auditActionCtrl = TextEditingController();
  String _inviteRole = 'MEMBER';
  String? _selectedAdoptScopeId;
  bool _adoptTransferFiles = false;

  @override
  void dispose() {
    _inviteUsernameCtrl.dispose();
    _auditActionCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleShowArchived(bool next) async {
    setState(() => _showArchived = next);
    if (!next) {
      setState(() => _archivedOrgsCache = const []);
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    try {
      final list = await api.listOrganizations(includeArchived: true);
      if (mounted && _showArchived) {
        setState(() => _archivedOrgsCache = list);
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  Future<void> _loadMoreAudits(String orgId) async {
    final api = ref.read(apiClientProvider);
    if (api == null || _busy) return;
    final nextOffset = _auditOffset + 50;
    try {
      final page = await api.listOrgAuditLogs(
        orgId,
        action: _auditAppliedAction.isEmpty ? null : _auditAppliedAction,
        limit: 50,
        offset: nextOffset,
      );
      if (!mounted || _selectedOrgId != orgId) return;
      setState(() {
        _logs = [..._logs, ...page.items];
        _auditTotal = page.total;
        _auditOffset = nextOffset;
      });
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  Future<void> _applyAuditFilter(String orgId) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final filter = _auditActionCtrl.text.trim();
    setState(() {
      _auditAppliedAction = filter;
      _auditOffset = 0;
    });
    try {
      final page = await api.listOrgAuditLogs(
        orgId,
        action: filter.isEmpty ? null : filter,
        limit: 50,
        offset: 0,
      );
      if (!mounted || _selectedOrgId != orgId) return;
      setState(() {
        _logs = page.items;
        _auditTotal = page.total;
      });
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  Future<void> _loadOrgDetails(String orgId) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final knownOrgs = _showArchived
        ? _archivedOrgsCache
        : (ref.read(organizationsProvider).valueOrNull ?? const <Organization>[]);
    final org = knownOrgs.where((o) => o.orgId == orgId).firstOrNull;
    final canManage = org?.myRole == 'OWNER' || org?.myRole == 'ADMIN';
    final isArchived = org?.status == 'archived';
    final rev = ++_rev;
    setState(() => _detailError = null);
    try {
      final baseResults = await Future.wait<Object>([
        api.listOrgMembers(orgId),
        api.listOrgScopes(orgId),
        api
            .listOrgTransfers(orgId)
            .catchError((_) => const <OrganizationScopeTransfer>[]),
      ]);
      if (!mounted || rev != _rev || _selectedOrgId != orgId) return;
      final members = baseResults[0] as List<OrganizationMember>;
      final scopes = baseResults[1] as List<OrganizationScopeRow>;
      final transfers = baseResults[2] as List<OrganizationScopeTransfer>;
      if (!canManage) {
        setState(() {
          _members = members;
          _scopes = scopes;
          _transfers = transfers;
          _usage = null;
          _invites = const [];
          _bots = const [];
          _logs = const [];
        });
        return;
      }
      final adminResults = await Future.wait<Object>([
        api.getOrgUsage(orgId),
        api.listOrgInvites(orgId),
        if (isArchived)
          Future.value(const <DeveloperToken>[])
        else
          api.developerTokens(organizationId: orgId),
        api.listOrgAuditLogs(
          orgId,
          action: _auditAppliedAction.isEmpty ? null : _auditAppliedAction,
          limit: 50,
          offset: 0,
        ),
      ]);
      if (!mounted || rev != _rev || _selectedOrgId != orgId) return;
      setState(() {
        _members = members;
        _scopes = scopes;
        _transfers = transfers;
        _usage = adminResults[0] as OrganizationUsageSummary;
        _invites = adminResults[1] as List<OrganizationInvite>;
        _bots = adminResults[2] as List<DeveloperToken>;
        final logPage =
            adminResults[3] as ({List<OrganizationAuditLog> items, int total});
        _logs = logPage.items;
        _auditTotal = logPage.total;
        _auditOffset = 0;
      });
    } on ApiProblemException catch (e) {
      if (mounted && rev == _rev) {
        setState(() => _detailError = localizeApiProblem(e, context.l10n));
      }
    }
  }

  void _selectOrg(String orgId) {
    if (_selectedOrgId == orgId) return;
    final knownOrgs = _showArchived
        ? _archivedOrgsCache
        : (ref.read(organizationsProvider).valueOrNull ?? const <Organization>[]);
    final org = knownOrgs.where((o) => o.orgId == orgId).firstOrNull;
    final canManage = org?.myRole == 'OWNER' || org?.myRole == 'ADMIN';
    setState(() {
      _selectedOrgId = orgId;
      if (!canManage && (_tab == _OrgTab.bots || _tab == _OrgTab.audit)) {
        _tab = _OrgTab.overview;
      }
      _selectedAdoptScopeId = null;
      _inviteRole = 'MEMBER';
      _usage = null;
      _members = const [];
      _invites = const [];
      _scopes = const [];
      _transfers = const [];
      _bots = const [];
      _logs = const [];
      _auditTotal = 0;
      _auditOffset = 0;
      _auditAppliedAction = '';
      _auditActionCtrl.clear();
    });
    _loadOrgDetails(orgId);
  }

  Future<void> _runMutation(
    Future<void> Function(OnCueApiClient api) work, {
    String? orgIdToReload,
  }) async {
    final api = ref.read(apiClientProvider);
    if (api == null || _busy) return;
    setState(() => _busy = true);
    try {
      await work(api);
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      if (_showArchived) {
        final refreshed = await api.listOrganizations(includeArchived: true);
        if (mounted && _showArchived) {
          setState(() => _archivedOrgsCache = refreshed);
        }
      }
      final target = orgIdToReload ?? _selectedOrgId;
      if (target != null) await _loadOrgDetails(target);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createOrgDialog() async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController();
    final slugCtrl = TextEditingController();
    final result = await showDialog<(String, String?)>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.orgCreateBtn),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('org-create-name-input'),
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.orgNameLabel),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: slugCtrl,
                decoration: InputDecoration(labelText: l10n.orgSlugLabel),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('org-create-submit-btn'),
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final slug = slugCtrl.text.trim();
              Navigator.pop(ctx, (name, slug.isEmpty ? null : slug));
            },
            child: Text(l10n.commonCreate),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    slugCtrl.dispose();
    if (result == null || !mounted) return;
    await _runMutation((api) async {
      final created = await api.createOrganization(
        name: result.$1,
        slug: result.$2,
      );
      _selectedOrgId = created.orgId;
      ref.invalidate(organizationsProvider);
    });
  }

  Future<void> _renameOrg(Organization org) async {
    final l10n = context.l10n;
    final ctrl = TextEditingController(text: org.name);
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.orgRenameBtn),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.orgNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) Navigator.pop(ctx, v);
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (next == null || !mounted) return;
    await _runMutation(
      (api) => api.updateOrganization(org.orgId, name: next),
      orgIdToReload: org.orgId,
    );
  }

  Future<void> _transferOwnership(Organization org, String myUserId) async {
    final l10n = context.l10n;
    final candidates = _members
        .where((m) => m.userId != myUserId && m.status == 'active')
        .toList();
    if (candidates.isEmpty) return;
    String selectedId = candidates.first.userId;
    final targetId = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.orgTransferOwnerBtn),
          content: DropdownButtonFormField<String>(
            initialValue: selectedId,
            items: [
              for (final m in candidates)
                DropdownMenuItem(
                  value: m.userId,
                  child: Text(
                    '${m.displayName ?? m.username ?? m.userId} (@${m.username ?? ''})',
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) setLocal(() => selectedId = v);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selectedId),
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      ),
    );
    if (targetId == null || !mounted) return;
    final password = await showPasswordConfirmDialog(
      context: context,
      title: l10n.orgPasswordDialogTitle,
      message: l10n.orgTransferOwnerMsg,
      destructive: true,
    );
    if (password == null || !mounted) return;
    await _runMutation(
      (api) => api.transferOrgOwnership(
        org.orgId,
        targetUserId: targetId,
        currentPassword: password,
      ),
      orgIdToReload: org.orgId,
    );
  }

  Future<void> _archiveOrg(Organization org) async {
    final l10n = context.l10n;
    final password = await showPasswordConfirmDialog(
      context: context,
      title: l10n.orgArchiveBtn,
      message: l10n.orgArchiveConfirmMsg,
      destructive: true,
    );
    if (password == null || !mounted) return;
    await _runMutation(
      (api) => api.archiveOrganization(org.orgId, currentPassword: password),
      orgIdToReload: org.orgId,
    );
  }

  Future<void> _createOrgScope(Organization org) async {
    final l10n = context.l10n;
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.orgCreateScopeBtn),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.wsNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) Navigator.pop(ctx, v);
            },
            child: Text(l10n.commonCreate),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name == null || !mounted) return;
    await _runMutation(
      (api) => api.createOrgScope(org.orgId, name: name),
      orgIdToReload: org.orgId,
    );
  }

  Future<void> _assignMemberToScope(
    Organization org,
    OrganizationScopeRow scope,
  ) async {
    final l10n = context.l10n;
    final activeMembers = _members.where((m) => m.status == 'active').toList();
    if (activeMembers.isEmpty) return;
    var selectedUserId = activeMembers.first.userId;
    var role = 'MEMBER';
    final chosen = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('${l10n.orgAssignMemberBtn} · ${scope.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedUserId,
                items: [
                  for (final m in activeMembers)
                    DropdownMenuItem(
                      value: m.userId,
                      child: Text(m.displayName ?? m.username ?? m.userId),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setLocal(() => selectedUserId = v);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: role,
                items: [
                  DropdownMenuItem(
                    value: 'MEMBER',
                    child: Text(l10n.wsRoleMember),
                  ),
                  DropdownMenuItem(
                    value: 'ADMIN',
                    child: Text(l10n.wsRoleAdmin),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setLocal(() => role = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, (selectedUserId, role)),
              child: Text(l10n.commonAdd),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await _runMutation(
      (api) => api.assignOrgScopeMember(
        org.orgId,
        scope.scopeId,
        targetUserId: chosen.$1,
        role: chosen.$2,
      ),
      orgIdToReload: org.orgId,
    );
  }

  Future<void> _issueOrgBot(Organization org) async {
    final l10n = context.l10n;
    final options = await showDialog<TokenOptions>(
      context: context,
      builder: (_) => TokenDialog(
        initialBot: true,
        initialBotKind: 'organization',
        initialOrganizationId: org.orgId,
      ),
    );
    if (options == null || !mounted) return;
    await _runMutation((api) async {
      final token = await api.issueToken(
        name: options.name,
        bot: true,
        botKind: 'organization',
        organizationId: org.orgId,
        scopes: options.scopes,
        permissions: options.permissions,
        days: options.days,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.desktopDevTokenCopyLabel),
          content: SelectableText(token),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      );
    }, orgIdToReload: org.orgId);
  }

  String _orgRoleLabel(String? role) {
    final l10n = context.l10n;
    return switch (role) {
      'OWNER' => l10n.orgRoleOwner,
      'ADMIN' => l10n.orgRoleAdmin,
      _ => l10n.orgRoleMember,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final user = ref.watch(authControllerProvider.select((s) => s.user));
    ref.listen<int>(orgSyncTickProvider, (_, _) {
      if (_showArchived && mounted) {
        final api = ref.read(apiClientProvider);
        if (api != null) {
          unawaited(
            api
                .listOrganizations(includeArchived: true)
                .then((list) {
                  if (mounted && _showArchived) {
                    setState(() => _archivedOrgsCache = list);
                  }
                })
                .catchError((_) {}),
          );
        }
      }
      final orgId = _selectedOrgId;
      if (orgId != null && mounted) {
        unawaited(_loadOrgDetails(orgId));
      }
    });
    final isOffline = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final orgsAsync = ref.watch(organizationsProvider);
    final orgs = _showArchived
        ? _archivedOrgsCache
        : (orgsAsync.valueOrNull ?? const <Organization>[]);

    if (orgs.isNotEmpty &&
        (_selectedOrgId == null ||
            !orgs.any((o) => o.orgId == _selectedOrgId))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _selectOrg(orgs.first.orgId);
      });
    }
    final activeOrg = orgs
        .where((o) => o.orgId == _selectedOrgId)
        .firstOrNull;
    final isOwner = activeOrg?.myRole == 'OWNER';
    final canManage =
        activeOrg?.myRole == 'OWNER' || activeOrg?.myRole == 'ADMIN';
    final disabled = isOffline || _busy || activeOrg?.status == 'archived';

    return Scaffold(
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => GoRouter.maybeOf(context)?.go('/schedule'),
              ),
        title: Text(l10n.orgTitle),
        actions: [
          if (!isOffline)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.tonalIcon(
                key: const ValueKey('org-create-btn'),
                onPressed: _busy ? null : _createOrgDialog,
                icon: const Icon(Icons.add, size: 16),
                label: Text(l10n.orgCreateBtn),
              ),
            ),
        ],
      ),
      body: isOffline
          ? Center(child: Text(l10n.commonOfflineReadOnlyBadge))
          : orgsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: ErrorRetryCard(
                  message: formatLocalizedError(err, l10n),
                  onRetry: () => ref.invalidate(organizationsProvider),
                ),
              ),
              data: (items) {
                final displayOrgs = _showArchived ? _archivedOrgsCache : items;
                if (displayOrgs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FilterChip(
                          selected: _showArchived,
                          label: Text(l10n.orgShowArchived),
                          onSelected: (v) =>
                              unawaited(_toggleShowArchived(v)),
                        ),
                        const SizedBox(height: 12),
                        EmptyStateCard(
                          icon: Icons.apartment_outlined,
                          title: l10n.orgEmptyTitle,
                          subtitle: l10n.orgEmptySubtitle,
                        ),
                      ],
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    OnCueContentContainer(
                      maxWidth: 1000,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final org in orgs)
                                ChoiceChip(
                                  selected: org.orgId == activeOrg?.orgId,
                                  label: Text(
                                    org.status == 'archived'
                                        ? '${org.name} (${l10n.orgArchivedBadge})'
                                        : org.name,
                                  ),
                                  onSelected: (_) => _selectOrg(org.orgId),
                                ),
                              FilterChip(
                                selected: _showArchived,
                                label: Text(l10n.orgShowArchived),
                                onSelected: (v) =>
                                    unawaited(_toggleShowArchived(v)),
                              ),
                            ],
                          ),
                          if (activeOrg != null) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final entry in {
                                  _OrgTab.overview: l10n.orgTabOverview,
                                  _OrgTab.members: l10n.orgTabMembers,
                                  _OrgTab.scopes: l10n.orgTabScopes,
                                  if (canManage) ...{
                                    _OrgTab.bots: l10n.orgTabBots,
                                    _OrgTab.audit: l10n.orgTabAudit,
                                  },
                                }.entries)
                                  ChoiceChip(
                                    selected: _tab == entry.key,
                                    label: Text(entry.value),
                                    onSelected: (_) =>
                                        setState(() => _tab = entry.key),
                                  ),
                              ],
                            ),
                            if (_detailError != null) ...[
                              const SizedBox(height: 12),
                              OnCueBanner(
                                icon: Icons.error_outline,
                                tone: OnCueBannerTone.danger,
                                message: _detailError,
                              ),
                            ],
                            const SizedBox(height: 12),
                            switch (_tab) {
                              _OrgTab.overview => _buildOverview(
                                activeOrg,
                                user?.userId ?? '',
                                isOwner: isOwner,
                                canManage: canManage,
                                disabled: disabled,
                              ),
                              _OrgTab.members => _buildMembers(
                                activeOrg,
                                user?.userId ?? '',
                                isOwner: isOwner,
                                canManage: canManage,
                                disabled: disabled,
                              ),
                              _OrgTab.scopes => _buildScopes(
                                activeOrg,
                                isOwner: isOwner,
                                canManage: canManage,
                                disabled: disabled,
                              ),
                              _OrgTab.bots => _buildBots(
                                activeOrg,
                                canManage: canManage,
                                disabled: disabled,
                              ),
                              _OrgTab.audit => _buildAudit(c, activeOrg.orgId),
                            },
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildOverview(
    Organization org,
    String myUserId, {
    required bool isOwner,
    required bool canManage,
    required bool disabled,
  }) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final u = _usage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnCueSectionCard(
          title: org.name,
          subtitle: '${org.orgId} · ${_orgRoleLabel(org.myRole)}',
          trailing: canManage
              ? OutlinedButton(
                  onPressed: disabled ? null : () => _renameOrg(org),
                  child: Text(l10n.orgRenameBtn),
                )
              : null,
          child: u == null
              ? (!canManage
                  ? Text(
                      l10n.orgMemberSummary(
                        _orgRoleLabel(org.myRole),
                        _scopes.length,
                        _members.length,
                      ),
                      style: OnCueTextStyles.bodyMuted(c),
                    )
                  : const LinearProgressIndicator(minHeight: 2))
              : Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _stat(
                      c,
                      l10n.orgSeatsLabel,
                      u.maxOrgSeats == null
                          ? '${u.occupiedSeats}'
                          : '${u.occupiedSeats} / ${u.maxOrgSeats}',
                    ),
                    _stat(c, l10n.orgWorkspacesCountLabel, '${u.workspaceCount}'),
                    _stat(
                      c,
                      l10n.orgStorageLabel,
                      u.maxStorageBytes == null
                          ? formatBytes(u.usedStorageBytes)
                          : '${formatBytes(u.usedStorageBytes)} / ${formatBytes(u.maxStorageBytes!)}',
                    ),
                    _stat(
                      c,
                      l10n.orgAiUsageLabel,
                      u.dailyAiLimit == null
                          ? '${u.usedAiToday} / ${l10n.commonUnlimited}'
                          : '${u.usedAiToday} / ${u.dailyAiLimit}',
                    ),
                  ],
                ),
        ),
        if (isOwner) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: disabled
                    ? null
                    : () => _transferOwnership(org, myUserId),
                child: Text(l10n.orgTransferOwnerBtn),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                onPressed: disabled ? null : () => _archiveOrg(org),
                child: Text(l10n.orgArchiveBtn),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _stat(OnCueColors c, String label, String value) => Container(
    width: 180,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: c.surfaceSubtle,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: c.hair),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: c.inkMuted)),
        const SizedBox(height: 4),
        Text(value, style: OnCueTextStyles.sectionTitle(c)),
      ],
    ),
  );

  Widget _buildMembers(
    Organization org,
    String myUserId, {
    required bool isOwner,
    required bool canManage,
    required bool disabled,
  }) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canManage) ...[
          OnCueSectionCard(
            title: l10n.orgInviteBtn,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inviteUsernameCtrl,
                    enabled: !disabled,
                    decoration: InputDecoration(
                      labelText: l10n.orgInviteUsernameLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: isOwner ? _inviteRole : 'MEMBER',
                  items: [
                    DropdownMenuItem(
                      value: 'MEMBER',
                      child: Text(l10n.orgRoleMember),
                    ),
                    if (isOwner)
                      DropdownMenuItem(
                        value: 'ADMIN',
                        child: Text(l10n.orgRoleAdmin),
                      ),
                  ],
                  onChanged: disabled
                      ? null
                      : (v) {
                          if (v != null) setState(() => _inviteRole = v);
                        },
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: disabled
                      ? null
                      : () async {
                          final uname = _inviteUsernameCtrl.text.trim();
                          if (uname.isEmpty) return;
                          await _runMutation((api) async {
                            await api.createOrgInvite(
                              org.orgId,
                              targetUsername: uname,
                              role: isOwner ? _inviteRole : 'MEMBER',
                            );
                            _inviteUsernameCtrl.clear();
                          }, orgIdToReload: org.orgId);
                        },
                  child: Text(l10n.orgInviteBtn),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        OnCueSectionCard(
          title: l10n.orgTabMembers,
          child: Column(
            children: [
              for (final m in _members)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(m.displayName ?? m.username ?? m.userId),
                  subtitle: Text(
                    '${m.username != null ? '@${m.username} · ' : ''}${_orgRoleLabel(m.role)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isOwner && m.userId != myUserId && m.role != 'OWNER')
                        PopupMenuButton<String>(
                          onSelected: (nextRole) => _runMutation(
                            (api) => api.updateOrgMemberRole(
                              org.orgId,
                              m.userId,
                              nextRole,
                            ),
                            orgIdToReload: org.orgId,
                          ),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'ADMIN',
                              child: Text(l10n.orgRoleAdmin),
                            ),
                            PopupMenuItem(
                              value: 'MEMBER',
                              child: Text(l10n.orgRoleMember),
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              _orgRoleLabel(m.role),
                              style: TextStyle(color: c.brand, fontSize: 12),
                            ),
                          ),
                        ),
                      if ((canManage && m.role != 'OWNER') ||
                          (m.userId == myUserId && !isOwner))
                        TextButton(
                          onPressed: disabled
                              ? null
                              : () => _runMutation(
                                  (api) =>
                                      api.removeOrgMember(org.orgId, m.userId),
                                  orgIdToReload: org.orgId,
                                ),
                          child: Text(
                            m.userId == myUserId
                                ? l10n.orgLeaveBtn
                                : l10n.commonDelete,
                            style: TextStyle(color: c.danger),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (_invites.isNotEmpty) ...[
          const SizedBox(height: 12),
          OnCueSectionCard(
            title: l10n.wsPendingInvitesTitle,
            child: Column(
              children: [
                for (final inv in _invites)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      inv.targetDisplayName ??
                          inv.targetUsername ??
                          inv.inviteId,
                    ),
                    subtitle: Text(
                      '${_orgRoleLabel(inv.role)} · ${inv.status}',
                    ),
                    trailing: canManage && inv.status == 'pending'
                        ? TextButton(
                            onPressed: disabled
                                ? null
                                : () => _runMutation(
                                    (api) => api.revokeOrgInvite(
                                      org.orgId,
                                      inv.inviteId,
                                    ),
                                    orgIdToReload: org.orgId,
                                  ),
                            child: Text(l10n.admRevoke),
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildScopes(
    Organization org, {
    required bool isOwner,
    required bool canManage,
    required bool disabled,
  }) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnCueBanner(
          icon: Icons.info_outline,
          tone: OnCueBannerTone.brand,
          message: l10n.orgExplicitJoinHint,
        ),
        const SizedBox(height: 12),
        OnCueSectionCard(
          title: l10n.orgTabScopes,
          trailing: canManage
              ? OutlinedButton.icon(
                  onPressed: disabled ? null : () => _createOrgScope(org),
                  icon: const Icon(Icons.add, size: 15),
                  label: Text(l10n.orgCreateScopeBtn),
                )
              : null,
          child: Column(
            children: [
              for (final s in _scopes)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.name),
                  subtitle: Text(
                    '${s.scopeId} · ${s.memberCount} · ${formatBytes(s.storageBytes)}',
                  ),
                  trailing: Wrap(
                    spacing: 6,
                    children: [
                      if (!s.joined && canManage)
                        OutlinedButton(
                          onPressed: disabled
                              ? null
                              : () => _runMutation(
                                  (api) => api.explicitJoinOrgScope(
                                    org.orgId,
                                    s.scopeId,
                                  ),
                                  orgIdToReload: org.orgId,
                                ),
                          child: Text(l10n.orgExplicitJoinBtn),
                        ),
                      if (canManage)
                        TextButton(
                          onPressed: disabled
                              ? null
                              : () => _assignMemberToScope(org, s),
                          child: Text(l10n.orgAssignMemberBtn),
                        ),
                      if (isOwner)
                        TextButton(
                          onPressed: disabled
                              ? null
                              : () => _runMutation(
                                  (api) => api.requestDetachScope(
                                    org.orgId,
                                    scopeId: s.scopeId,
                                  ),
                                  orgIdToReload: org.orgId,
                                ),
                          child: Text(
                            l10n.orgDetachBtn,
                            style: TextStyle(color: c.warn),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (org.status == 'active' || _transfers.isNotEmpty) ...[
          const SizedBox(height: 12),
          OnCueSectionCard(
            title: l10n.orgTransfersHeading,
            child: Builder(
              builder: (context) {
                final myUserId =
                    ref.watch(authControllerProvider.select((s) => s.user?.userId)) ?? '';
                final allScopes =
                    ref.watch(scopesProvider).valueOrNull?.data ?? const <Scope>[];
                final membersByScope =
                    ref.watch(membersByScopeProvider).valueOrNull?.data ??
                    const <String, List<ScopeMember>>{};
                final adoptable = allScopes
                    .where(
                      (s) =>
                          !s.scopeId.startsWith('personal/') &&
                          s.organizationId == null &&
                          (membersByScope[s.scopeId]?.any(
                                (m) =>
                                    m.userId == myUserId &&
                                    m.role == ScopeRole.owner,
                              ) ??
                              false),
                    )
                    .toList();
                final effectiveAdoptId =
                    adoptable.any((s) => s.scopeId == _selectedAdoptScopeId)
                    ? _selectedAdoptScopeId
                    : (adoptable.isNotEmpty ? adoptable.first.scopeId : null);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (org.status == 'active') ...[
                      if (adoptable.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l10n.orgNoAdoptableScopes,
                            style: OnCueTextStyles.bodyMuted(c),
                          ),
                        )
                      else ...[
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey(
                                  'org-adopt-select-${effectiveAdoptId ?? "none"}',
                                ),
                                initialValue: effectiveAdoptId,
                                decoration: InputDecoration(
                                  labelText: l10n.orgAdoptSelectScopeLabel,
                                ),
                                items: [
                                  for (final s in adoptable)
                                    DropdownMenuItem<String>(
                                      value: s.scopeId,
                                      child: Text(
                                        s.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: disabled
                                    ? null
                                    : (v) => setState(
                                        () => _selectedAdoptScopeId = v,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonal(
                              onPressed: disabled || effectiveAdoptId == null
                                  ? null
                                  : () async {
                                      await _runMutation((api) async {
                                        await api.requestAdoptScope(
                                          org.orgId,
                                          scopeId: effectiveAdoptId,
                                          transferExistingAttachments:
                                              _adoptTransferFiles,
                                        );
                                      }, orgIdToReload: org.orgId);
                                    },
                              child: Text(l10n.orgAdoptBtn),
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: _adoptTransferFiles,
                          onChanged: disabled
                              ? null
                              : (v) => setState(
                                  () => _adoptTransferFiles = v == true,
                                ),
                          title: Text(l10n.orgAdoptTransferFiles),
                        ),
                      ],
                    ],
                    for (final tx in _transfers)
                      ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text('${tx.kind.toUpperCase()} · ${tx.scopeId}'),
                          subtitle: Text(tx.status),
                          trailing: tx.status == 'pending'
                              ? Wrap(
                                  spacing: 6,
                                  children: [
                                    if (isOwner)
                                      TextButton(
                                        onPressed: disabled
                                            ? null
                                            : () async {
                                                final pw =
                                                    await showPasswordConfirmDialog(
                                                      context: context,
                                                      title: l10n
                                                          .orgPasswordDialogTitle,
                                                      message:
                                                          '${tx.kind.toUpperCase()} · ${tx.scopeId}',
                                                    );
                                                if (pw == null || !mounted) {
                                                  return;
                                                }
                                                await _runMutation(
                                                  (api) =>
                                                      api.approveOrgTransfer(
                                                        org.orgId,
                                                        tx.transferId,
                                                        currentPassword: pw,
                                                      ),
                                                  orgIdToReload: org.orgId,
                                                );
                                              },
                                        child: Text(l10n.orgApproveBtn),
                                      ),
                                    if (isOwner)
                                      TextButton(
                                        onPressed: disabled
                                            ? null
                                            : () => _runMutation(
                                                (api) => api.rejectOrgTransfer(
                                                  org.orgId,
                                                  tx.transferId,
                                                ),
                                                orgIdToReload: org.orgId,
                                              ),
                                        child: Text(l10n.orgRejectBtn),
                                      ),
                                    if (isOwner || tx.requestedBy == myUserId)
                                      TextButton(
                                        onPressed: disabled
                                            ? null
                                            : () => _runMutation(
                                                (api) => api.cancelOrgTransfer(
                                                  org.orgId,
                                                  tx.transferId,
                                                ),
                                                orgIdToReload: org.orgId,
                                              ),
                                        child: Text(l10n.orgCancelBtn),
                                      ),
                                  ],
                                )
                              : null,
                        ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  String _botGrantStatusLabel(String status) {
    final l10n = context.l10n;
    return switch (status) {
      'pending' => l10n.botGrantStatusPending,
      'active' => l10n.botGrantStatusActive,
      'paused' => l10n.botGrantStatusPaused,
      'revoked' => l10n.botGrantStatusRevoked,
      _ => status,
    };
  }

  Future<void> _addOrgBotGrant(Organization org, DeveloperToken bot) async {
    final l10n = context.l10n;
    final existing = bot.grants
        .where((g) => g.status != 'revoked')
        .map((g) => g.scopeId)
        .toSet();
    final available = _scopes
        .where((s) => !existing.contains(s.scopeId))
        .toList();
    if (available.isEmpty) return;
    final basePerms = bot.permissions.isNotEmpty
        ? bot.permissions
        : const <String>['tasks:read', 'schedule:read'];
    var selectedScopeId = available.first.scopeId;
    final selectedPerms = basePerms.toSet();
    int? expiresDays;
    final chosen = await showDialog<(String, List<String>, int?)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.botAddGrantBtn),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedScopeId,
                    decoration: InputDecoration(
                      labelText: l10n.botSelectScopeLabel,
                    ),
                    items: [
                      for (final s in available)
                        DropdownMenuItem(value: s.scopeId, child: Text(s.name)),
                    ],
                    onChanged: (v) {
                      if (v != null) setLocal(() => selectedScopeId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    initialValue: expiresDays,
                    decoration: InputDecoration(
                      labelText: l10n.botGrantExpiryLabel,
                    ),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(l10n.desktopDevExpiryNever),
                      ),
                      for (final d in const [30, 90, 365])
                        DropdownMenuItem<int?>(
                          value: d,
                          child: Text(l10n.desktopDevExpiryDays(d)),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => expiresDays = v),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.botGrantPermsLabel,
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
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: selectedPerms.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, (
                      selectedScopeId,
                      selectedPerms.toList(),
                      expiresDays,
                    )),
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await _runMutation((api) async {
      await api.upsertBotGrant(
        bot.id,
        scopeId: chosen.$1,
        permissions: chosen.$2,
        expiresDays: chosen.$3,
      );
      if (mounted) {
        showOnCueSnackBar(context, l10n.botGrantUpdatedToast);
      }
    }, orgIdToReload: org.orgId);
  }

  Future<void> _editOrgBotGrantPerms(
    Organization org,
    DeveloperToken bot,
    BotScopeGrant grant,
  ) async {
    final l10n = context.l10n;
    final pool = <String>{
      ...bot.permissions,
      ...grant.permissions,
    }.toList();
    if (pool.isEmpty) return;
    final selected = grant.permissions.toSet();
    final chosen = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.botGrantEditPermsBtn),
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
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, selected.toList()),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await _runMutation((api) async {
      await api.patchBotGrant(bot.id, grant.grantId, permissions: chosen);
      if (mounted) {
        showOnCueSnackBar(context, l10n.botGrantUpdatedToast);
      }
    }, orgIdToReload: org.orgId);
  }

  Widget _buildBots(
    Organization org, {
    required bool canManage,
    required bool disabled,
  }) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final myUserId = ref.watch(
      authControllerProvider.select((s) => s.user?.userId),
    );
    final membersByScope =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    return OnCueSectionCard(
      title: l10n.orgTabBots,
      trailing: canManage
          ? OutlinedButton.icon(
              onPressed: disabled ? null : () => _issueOrgBot(org),
              icon: const Icon(Icons.add, size: 15),
              label: Text(l10n.desktopDevIssueBtn),
            )
          : null,
      child: _bots.isEmpty
          ? Text(l10n.orgNoBots, style: OnCueTextStyles.bodyMuted(c))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final bot in _bots) ...[
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(bot.name),
                    subtitle: Text(
                      '${bot.prefix}… · ${bot.permissions.join(', ')}',
                    ),
                    trailing: Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () async {
                            final api = ref.read(apiClientProvider);
                            if (api == null) return;
                            final List<BotAuditLog> audits;
                            try {
                              audits = await api.listBotAudits(bot.id);
                            } on ApiProblemException catch (e) {
                              if (mounted) {
                                await showApiErrorOrQuotaDialog(
                                  context: context,
                                  ref: ref,
                                  error: e,
                                );
                              }
                              return;
                            } catch (e) {
                              if (mounted) {
                                showOnCueSnackBar(context, '$e');
                              }
                              return;
                            }
                            if (!mounted) return;
                            await showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(l10n.botAuditTitle),
                                content: SizedBox(
                                  width: 480,
                                  child: audits.isEmpty
                                      ? Text(l10n.botAuditEmpty)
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
                                    child: Text(l10n.commonConfirm),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Text(l10n.botAuditBtn),
                        ),
                        if (bot.revoked)
                          Text(
                            l10n.desktopDevRevoked,
                            style: OnCueTextStyles.bodyMuted(c),
                          )
                        else if (canManage) ...[
                          if (_scopes.any(
                            (s) => !bot.grants.any(
                              (g) =>
                                  g.scopeId == s.scopeId &&
                                  g.status != 'revoked',
                            ),
                          ))
                            TextButton(
                              onPressed: disabled
                                  ? null
                                  : () => _addOrgBotGrant(org, bot),
                              child: Text(l10n.botAddGrantBtn),
                            ),
                          TextButton(
                            onPressed: disabled
                                ? null
                                : () => _runMutation(
                                    (api) => api.revokeDeveloperToken(bot.id),
                                    orgIdToReload: org.orgId,
                                  ),
                            child: Text(
                              l10n.desktopDevRevokeBtn,
                              style: TextStyle(color: c.danger),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (bot.grants.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.botGrantsEmpty,
                        style: OnCueTextStyles.bodyMuted(c),
                      ),
                    )
                  else
                    for (final g in bot.grants)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 4),
                        child: Builder(
                          builder: (_) {
                            final scopeName =
                                _scopes
                                    .where((s) => s.scopeId == g.scopeId)
                                    .firstOrNull
                                    ?.name ??
                                g.scopeId;
                            final isScopeAdmin =
                                myUserId != null &&
                                (membersByScope[g.scopeId] ??
                                        const <ScopeMember>[])
                                    .any(
                                      (m) =>
                                          m.userId == myUserId &&
                                          (m.role == ScopeRole.owner ||
                                              m.role == ScopeRole.admin),
                                    );
                            return Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '$scopeName · ${_botGrantStatusLabel(g.status)} · v${g.grantVersion}',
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
                                if (!bot.revoked && g.status != 'revoked') ...[
                                  TextButton(
                                    onPressed: disabled
                                        ? null
                                        : () => _editOrgBotGrantPerms(
                                            org,
                                            bot,
                                            g,
                                          ),
                                    child: Text(l10n.botGrantEditPermsBtn),
                                  ),
                                  if (isScopeAdmin && g.status != 'active')
                                    TextButton(
                                      onPressed: disabled
                                          ? null
                                          : () => _runMutation((api) async {
                                              await api.patchBotGrant(
                                                bot.id,
                                                g.grantId,
                                                status: 'active',
                                              );
                                              if (mounted) {
                                                showOnCueSnackBar(
                                                  context,
                                                  l10n.botGrantUpdatedToast,
                                                );
                                              }
                                            }, orgIdToReload: org.orgId),
                                      child: Text(
                                        g.status == 'paused'
                                            ? l10n.botResumeBtn
                                            : l10n.botGrantApproveBtn,
                                      ),
                                    ),
                                  if (g.status == 'active')
                                    TextButton(
                                      onPressed: disabled
                                          ? null
                                          : () => _runMutation((api) async {
                                              await api.patchBotGrant(
                                                bot.id,
                                                g.grantId,
                                                status: 'paused',
                                              );
                                              if (mounted) {
                                                showOnCueSnackBar(
                                                  context,
                                                  l10n.botGrantUpdatedToast,
                                                );
                                              }
                                            }, orgIdToReload: org.orgId),
                                      child: Text(l10n.botPauseBtn),
                                    ),
                                  TextButton(
                                    onPressed: disabled
                                        ? null
                                        : () => _runMutation((api) async {
                                            await api.revokeBotGrant(
                                              bot.id,
                                              g.grantId,
                                            );
                                            if (mounted) {
                                              showOnCueSnackBar(
                                                context,
                                                l10n.botGrantUpdatedToast,
                                              );
                                            }
                                          }, orgIdToReload: org.orgId),
                                    child: Text(
                                      l10n.admRevoke,
                                      style: TextStyle(color: c.danger),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                  const Divider(height: 12),
                ],
              ],
            ),
    );
  }

  Widget _buildAudit(OnCueColors c, String orgId) {
    final l10n = context.l10n;
    return OnCueSectionCard(
      title: l10n.orgTabAudit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _auditActionCtrl,
                  decoration: InputDecoration(
                    hintText: l10n.orgAuditFilterHint,
                    isDense: true,
                  ),
                  onSubmitted: (_) => unawaited(_applyAuditFilter(orgId)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => unawaited(_applyAuditFilter(orgId)),
                child: Text(l10n.orgAuditFilterBtn),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_logs.isEmpty)
            Text(l10n.orgNoAudit, style: OnCueTextStyles.bodyMuted(c))
          else ...[
            for (final log in _logs)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(log.summary.isNotEmpty ? log.summary : log.action),
                subtitle: Text(
                  '${log.actorLabel} · ${log.action} · ${log.createdAt != null ? formatShortDateTime(log.createdAt!, locale: context.appLocale) : '—'}',
                ),
              ),
            if (_logs.length < _auditTotal)
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => unawaited(_loadMoreAudits(orgId)),
                  child: Text(l10n.orgAuditLoadMore),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

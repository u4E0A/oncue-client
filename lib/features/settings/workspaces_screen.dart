import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'workspace_dialogs.dart';
import 'workspace_governance_card.dart';
import 'workspace_invites_card.dart';
import 'workspace_list_pane.dart';
import 'workspace_members_card.dart';
import 'workspace_policy_sections.dart';

int _roleRank(ScopeMember member) {
  if (member.status == MemberStatus.shadow) return 3;
  return switch (member.role) {
    ScopeRole.owner => 0,
    ScopeRole.admin => 1,
    ScopeRole.member => 2,
  };
}

class WorkspacesSettingsScreen extends ConsumerStatefulWidget {
  const WorkspacesSettingsScreen({
    super.key,
    this.initialScopeId,
    this.embedded = false,
  });
  final bool embedded;

  final String? initialScopeId;

  @override
  ConsumerState<WorkspacesSettingsScreen> createState() =>
      _WorkspacesSettingsScreenState();
}

class _WorkspacesSettingsScreenState
    extends ConsumerState<WorkspacesSettingsScreen> {
  String? _selectedScopeId;
  final _searchCtrl = TextEditingController();
  String? _shadowId;
  int _searchRequest = 0;
  bool _searchingUsers = false;
  String? _searchError;
  List<DirectoryUser> _searchResults = const <DirectoryUser>[];
  ScopeInviteResponse? _latestInvite;
  List<ScopeTargetedInvite> _outgoingInvites = const <ScopeTargetedInvite>[];
  String? _loadedInvitesScopeId;
  bool _creatingInvite = false;
  bool _busyMutation = false;

  Future<void> _loadOutgoingInvites(String scopeId) async {
    final api = ref.read(apiClientProvider);
    if (api == null || scopeId.startsWith('personal/')) return;
    _loadedInvitesScopeId = scopeId;
    try {
      final list = await api.listScopeInvites(scopeId);
      if (mounted && _loadedInvitesScopeId == scopeId) {
        setState(
          () => _outgoingInvites =
              list.where((i) => i.status == 'pending').toList(),
        );
      }
    } on ApiProblemException {
      if (mounted && _loadedInvitesScopeId == scopeId) {
        setState(() => _outgoingInvites = const <ScopeTargetedInvite>[]);
      }
    }
  }

  Future<void> _revokeOutgoingInvite(
    Scope scope,
    ScopeTargetedInvite inv,
  ) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      await api.revokeScopeInvite(scope.scopeId, inv.inviteId);
      await _loadOutgoingInvites(scope.scopeId);
      if (mounted) _showSnack(context.l10n.wsInviteRevokedToast);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectScope(String scopeId) {
    setState(() {
      _selectedScopeId = scopeId;
      ++_searchRequest;
      _searchingUsers = false;
      _shadowId = null;
      _latestInvite = null;
      _outgoingInvites = const <ScopeTargetedInvite>[];
      _loadedInvitesScopeId = null;
      _searchResults = const <DirectoryUser>[];
      _searchError = null;
      _searchCtrl.clear();
    });
  }

  Future<void> _openCreateWorkspaceDialog() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final l10n = context.l10n;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => WorkspaceEditorDialog(
        title: l10n.wsCreateTeamTitle,
        nameKey: const ValueKey('create-workspace-name-input'),
        submitKey: const ValueKey('confirm-create-workspace-btn'),
        submitLabel: l10n.commonCreate,
        hintText: l10n.wsCreateNameHint,
      ),
    );
    if (result == null || !mounted) return;

    setState(() => _busyMutation = true);
    try {
      final created = await api.createScope(
        name: result.$1,
        accentColor: result.$2,
      );
      invalidateWorkspaceData(ref);
      if (mounted) {
        _selectScope(created.scopeId);
        _showSnack(context.l10n.wsCreatedToast(created.name));
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _openJoinByInviteDialog() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final confirmedCode = await showDialog<String>(
      context: context,
      builder: (_) => JoinByInviteDialog(api: api),
    );
    if (confirmedCode == null || !mounted) return;

    setState(() => _busyMutation = true);
    try {
      final claim = await api.acceptInvite(confirmedCode);
      invalidateWorkspaceData(ref);
      if (mounted) {
        _selectScope(claim.scopeId);
        final l10n = context.l10n;
        _showSnack(
          claim.reclaimedTasks > 0
              ? l10n.wsJoinedClaimedToast(claim.reclaimedTasks)
              : l10n.wsJoinedToast,
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _openEditScopeDialog(Scope scope) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final l10n = context.l10n;
    final saved = await showDialog<(String, String)>(
      context: context,
      builder: (_) => WorkspaceEditorDialog(
        title: l10n.wsEditTitle,
        initialName: scope.name,
        initialColor: scope.accentColor,
        nameKey: const ValueKey('edit-workspace-name-input'),
        submitKey: const ValueKey('save-workspace-edit-btn'),
        submitLabel: l10n.commonSave,
      ),
    );
    if (saved == null || !mounted) return;

    setState(() => _busyMutation = true);
    try {
      await api.updateScope(
        scope.scopeId,
        name: saved.$1,
        accentColor: saved.$2,
      );
      ref.invalidate(scopesProvider);
      if (mounted) _showSnack(context.l10n.wsUpdatedToast);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _generateInvite(Scope scope, {String? shadowId}) async {
    final selection = _selectedScopeId;
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _creatingInvite = true);
    try {
      final inv = await api.createInvite(scope.scopeId, shadowUserId: shadowId);
      if (!mounted ||
          selection != _selectedScopeId ||
          api != ref.read(apiClientProvider)) {
        return;
      }
      if (mounted) setState(() => _latestInvite = inv);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _creatingInvite = false);
    }
  }

  Future<void> _searchUsers(Scope scope) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final request = ++_searchRequest;
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) {
      setState(() {
        _searchingUsers = false;
        _searchResults = const <DirectoryUser>[];
        _searchError = null;
      });
      return;
    }
    setState(() {
      _searchingUsers = true;
      _searchError = null;
    });
    try {
      final items = await api.searchUsers(query, scopeId: scope.scopeId);
      if (mounted && request == _searchRequest) {
        setState(() => _searchResults = items);
      }
    } on ApiProblemException catch (e) {
      if (mounted && request == _searchRequest) {
        setState(() => _searchError = localizeApiProblem(e, context.l10n));
      }
    } finally {
      if (mounted && request == _searchRequest) {
        setState(() => _searchingUsers = false);
      }
    }
  }

  Future<void> _addMember(
    Scope scope,
    DirectoryUser target, {
    String? claim,
  }) async {
    final selection = _selectedScopeId;
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      final res = await api.addRegisteredMember(
        scope.scopeId,
        targetUsername: target.username,
        claimShadowUserId: claim,
      );
      if (!mounted || api != ref.read(apiClientProvider)) return;
      invalidateWorkspaceData(ref);
      if (selection != _selectedScopeId) return;
      setState(() => _shadowId = null);
      await _searchUsers(scope);
      await _loadOutgoingInvites(scope.scopeId);
      if (mounted) {
        final l10n = context.l10n;
        if (res.outcome == 'pending') {
          _showSnack(l10n.wsInvitePendingToast(target.displayName));
        } else {
          final memberName = res.member?.displayName ?? target.displayName;
          _showSnack(
            res.reclaimedTasks > 0
                ? l10n.wsAddedMemberClaimed(memberName, res.reclaimedTasks)
                : l10n.wsAddedMember(memberName),
          );
        }
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _changeMemberRole(
    Scope scope,
    ScopeMember member,
    ScopeRole nextRole,
  ) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      await api.updateMemberRole(scope.scopeId, member.userId, nextRole);
      ref.invalidate(membersByScopeProvider);
      if (mounted) {
        final l10n = context.l10n;
        _showSnack(
          l10n.wsRoleUpdated(
            member.displayName,
            workspaceRoleLabel(nextRole, l10n),
          ),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _removeMember(Scope scope, ScopeMember member) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.wsRemoveMemberTitle,
      message: l10n.wsRemoveMemberMsg(member.displayName, scope.name),
      confirmLabel: l10n.wsRemoveMemberConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      final res = await api.removeMember(scope.scopeId, member.userId);
      invalidateWorkspaceData(ref);
      if (mounted) {
        final curL10n = context.l10n;
        _showSnack(
          res.unassignedTasks > 0
              ? curL10n.wsRemovedMemberUnassigned(
                  member.displayName,
                  res.unassignedTasks,
                )
              : curL10n.wsRemovedMember(member.displayName),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _leaveWorkspace(Scope scope, User user) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.wsLeaveTitle,
      message: l10n.wsLeaveMsg(scope.name),
      confirmLabel: l10n.wsLeaveConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      await api.removeMember(scope.scopeId, user.userId);
      if (ref.read(selectedScopeFilterProvider) == scope.scopeId) {
        ref.read(selectedScopeFilterProvider.notifier).reset();
      }
      if (mounted) {
        setState(() {
          _selectedScopeId = user.personalScopeId;
          _latestInvite = null;
          _searchResults = const <DirectoryUser>[];
        });
      }
      invalidateWorkspaceData(ref);
      if (mounted) _showSnack(context.l10n.wsLeftToast(scope.name));
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final user = ref.watch(authControllerProvider.select((s) => s.user));
    ref.listen<int>(scopeInvitesSyncTickProvider, (_, _) {
      final sid = _loadedInvitesScopeId;
      if (sid != null && mounted) unawaited(_loadOutgoingInvites(sid));
    });
    ref.listen<int>(orgSyncTickProvider, (_, _) {
      final sid = _loadedInvitesScopeId;
      if (sid != null && mounted) {
        unawaited(_loadOutgoingInvites(sid));
        ref.invalidate(scopeBotGrantsProvider(sid));
      }
    });
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final scopesAsync = ref.watch(scopesProvider);
    final membersAsync = ref.watch(membersByScopeProvider);
    final scopesData = scopesAsync.valueOrNull;
    final scopes = scopesData?.data ?? const <Scope>[];
    final isOffline =
        isOfflineSession ||
        scopesData?.isFromOfflineCache == true ||
        membersAsync.valueOrNull?.isFromOfflineCache == true;

    final sortedScopes = [...scopes]
      ..sort((a, b) {
        final aPersonal = a.scopeId == user?.personalScopeId ? 0 : 1;
        final bPersonal = b.scopeId == user?.personalScopeId ? 0 : 1;
        return aPersonal.compareTo(bPersonal);
      });

    final effectiveScopeId = _selectedScopeId ?? widget.initialScopeId;
    final selectedScope = sortedScopes.isEmpty
        ? null
        : sortedScopes.firstWhere(
            (s) => s.scopeId == effectiveScopeId,
            orElse: () => sortedScopes.first,
          );

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              leading: Navigator.of(context).canPop()
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () =>
                          GoRouter.maybeOf(context)?.go('/settings'),
                    ),
              title: Text(l10n.settingsWorkspacesTitle),
            ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(scopesProvider);
          ref.invalidate(membersByScopeProvider);
          await ref.read(scopesProvider.future);
        },
        child: ListView(
          padding: widget.embedded
              ? const EdgeInsets.symmetric(vertical: 14)
              : const EdgeInsets.fromLTRB(16, 14, 16, 36),
          children: [
            if (scopesData?.isFromOfflineCache == true)
              OnCueContentContainer(
                child: OfflineCacheBanner(
                  cachedAt: scopesData?.cachedAt,
                  onRetry: () {
                    ref.invalidate(scopesProvider);
                    ref.invalidate(membersByScopeProvider);
                  },
                ),
              ),
            WorkspaceActionBar(
              disabled: isOffline || _busyMutation,
              onCreateWorkspace: _openCreateWorkspaceDialog,
              onJoinByInvite: _openJoinByInviteDialog,
            ),
            const SizedBox(height: 14),
            if (scopesAsync.isLoading && sortedScopes.isEmpty)
              const OnCueContentContainer(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (scopesAsync.hasError && sortedScopes.isEmpty)
              OnCueContentContainer(
                child: ErrorRetryCard(
                  message: formatLocalizedError(
                    scopesAsync.error!,
                    l10n,
                    fallback: l10n.wsLoadFailed,
                  ),
                  onRetry: () => ref.invalidate(scopesProvider),
                ),
              )
            else if (sortedScopes.isEmpty)
              OnCueContentContainer(
                child: EmptyStateCard(
                  icon: Icons.workspaces_outline,
                  title: l10n.wsEmptyTitle,
                  subtitle: l10n.wsEmptySubtitle,
                ),
              )
            else ...[
              WorkspaceListPane(
                scopes: sortedScopes,
                personalScopeId: user?.personalScopeId,
                selectedScopeId: selectedScope?.scopeId,
                onSelectScope: _selectScope,
              ),
              const SizedBox(height: 14),
              if (selectedScope != null)
                ..._buildSelectedScopeSections(
                  c: c,
                  user: user,
                  scope: selectedScope,
                  membersMap:
                      membersAsync.valueOrNull?.data ??
                      const <String, List<ScopeMember>>{},
                  membersLoading: membersAsync.isLoading,
                  isOffline: isOffline,
                ).map((section) => OnCueContentContainer(child: section)),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSelectedScopeSections({
    required OnCueColors c,
    required User? user,
    required Scope scope,
    required Map<String, List<ScopeMember>> membersMap,
    required bool membersLoading,
    required bool isOffline,
  }) {
    if (scope.scopeId == user?.personalScopeId) {
      return const [PersonalWorkspaceCard()];
    }

    final rawMembers = membersMap[scope.scopeId] ?? const <ScopeMember>[];
    final members = [...rawMembers]
      ..sort((a, b) => _roleRank(a).compareTo(_roleRank(b)));
    final myMember = user == null
        ? null
        : members.where((m) => m.userId == user.userId).firstOrNull;
    final myRole =
        myMember?.role ??
        (scope.liaisonUserId == user?.userId
            ? ScopeRole.owner
            : ScopeRole.member);
    final isOwner = myRole == ScopeRole.owner;
    final shadows = members
        .where((m) => m.status == MemberStatus.shadow)
        .toList();
    final claim = shadows.any((m) => m.userId == _shadowId) ? _shadowId : null;
    final canManage = isOwner || myRole == ScopeRole.admin;
    if (canManage && !isOffline && _loadedInvitesScopeId != scope.scopeId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadOutgoingInvites(scope.scopeId);
      });
    }

    return [
      WorkspaceGovernanceCard(
        scope: scope,
        myRole: myRole,
        memberCount: members.length,
        canManage: canManage,
        disabled: isOffline || _busyMutation,
        onEdit: () => _openEditScopeDialog(scope),
      ),
      if (canManage) ...[
        if (shadows.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: DropdownButtonFormField<String>(
              key: ValueKey((scope.scopeId, claim)),
              isExpanded: true,
              initialValue: claim ?? '',
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(context.l10n.wsJoinNew),
                ),
                for (final m in shadows)
                  DropdownMenuItem(
                    value: m.userId,
                    child: Text(context.l10n.wsTakeOver(m.displayName)),
                  ),
              ],
              onChanged: isOffline || _busyMutation
                  ? null
                  : (v) => setState(() => _shadowId = v),
            ),
          ),
        const SizedBox(height: 12),
        WorkspaceInvitesCard(
          latestInvite: _latestInvite,
          outgoingInvites: _outgoingInvites,
          onRevokeInvite: (inv) => _revokeOutgoingInvite(scope, inv),
          creatingInvite: _creatingInvite,
          searchingUsers: _searchingUsers,
          disabled: isOffline || _busyMutation,
          searchController: _searchCtrl,
          searchError: _searchError,
          searchResults: _searchResults,
          onGenerateInvite: () => _generateInvite(scope),
          onSearchUsers: () => _searchUsers(scope),
          onAddMember: (u) => _addMember(scope, u, claim: claim),
          onCopiedInvite: () => _showSnack(context.l10n.wsInviteCopied),
        ),
      ],
      const SizedBox(height: 12),
      WorkspaceMembersCard(
        members: members,
        membersLoading: membersLoading,
        currentUserId: user?.userId,
        isOwner: isOwner,
        canManage: canManage,
        isOffline: isOffline,
        busyMutation: _busyMutation,
        onChangeRole: (m, nextRole) => _changeMemberRole(scope, m, nextRole),
        onRemoveMember: (m) => _removeMember(scope, m),
        onInviteShadow: !_creatingInvite
            ? (m) => _generateInvite(scope, shadowId: m.userId)
            : null,
      ),
      const SizedBox(height: 12),
      WorkspacePolicySections(
        key: ValueKey(scope.scopeId),
        scope: scope,
        canManage: canManage,
        offline: isOffline,
      ),
      if (!isOffline) ...[
        const SizedBox(height: 12),
        WorkspaceLinkSection(
          key: ValueKey(('links', scope.scopeId)),
          scope: scope,
          canManage: canManage,
        ),
        if (canManage) ...[
          const SizedBox(height: 12),
          _buildScopeBotGrantsCard(c, scope, isOffline: isOffline),
        ],
      ],
      if (!isOwner && user != null) ...[
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            key: const ValueKey('workspace-leave-btn'),
            style: OutlinedButton.styleFrom(foregroundColor: c.danger),
            onPressed: isOffline || _busyMutation
                ? null
                : () => _leaveWorkspace(scope, user),
            icon: const Icon(Icons.exit_to_app, size: 16),
            label: Text(context.l10n.wsLeaveBtn),
          ),
        ),
      ],
    ];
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

  Future<void> _mutateScopeBotGrant(
    Scope scope,
    Future<void> Function(dynamic api) work,
  ) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      await work(api);
      ref.invalidate(scopeBotGrantsProvider(scope.scopeId));
      ref.invalidate(developerTokensProvider);
      if (mounted) _showSnack(context.l10n.botGrantUpdatedToast);
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Widget _buildScopeBotGrantsCard(
    OnCueColors c,
    Scope scope, {
    required bool isOffline,
  }) {
    final l10n = context.l10n;
    final grantsAsync = ref.watch(scopeBotGrantsProvider(scope.scopeId));
    return OnCueSectionCard(
      title: l10n.botGrantsHeading,
      child: grantsAsync.when(
        loading: () => const LinearProgressIndicator(minHeight: 2),
        error: (err, _) => ErrorRetryCard(
          message: formatLocalizedError(err, l10n),
          onRetry: () => ref.invalidate(scopeBotGrantsProvider(scope.scopeId)),
        ),
        data: (grants) {
          if (grants.isEmpty) {
            return Text(
              l10n.botGrantsEmpty,
              style: OnCueTextStyles.bodyMuted(c),
            );
          }
          return Column(
            children: [
              for (final g in grants)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(g.tokenName ?? g.tokenId),
                  subtitle: Text(
                    '${g.tokenPrefix ?? ''}… · ${g.botKind ?? 'workspace'} · ${_botGrantStatusLabel(g.status)} · v${g.grantVersion}',
                  ),
                  trailing:
                      (g.tokenRevokedAt != null || g.status == 'revoked')
                      ? Text(
                          l10n.botGrantStatusRevoked,
                          style: OnCueTextStyles.bodyMuted(c),
                        )
                      : Wrap(
                          spacing: 4,
                          children: [
                            if (g.status != 'active')
                              TextButton(
                                onPressed: isOffline || _busyMutation
                                    ? null
                                    : () => _mutateScopeBotGrant(
                                        scope,
                                        (api) => api.patchBotGrant(
                                          g.tokenId,
                                          g.grantId,
                                          status: 'active',
                                        ),
                                      ),
                                child: Text(
                                  g.status == 'paused'
                                      ? l10n.botResumeBtn
                                      : l10n.botGrantApproveBtn,
                                ),
                              ),
                            if (g.status == 'active')
                              TextButton(
                                onPressed: isOffline || _busyMutation
                                    ? null
                                    : () => _mutateScopeBotGrant(
                                        scope,
                                        (api) => api.patchBotGrant(
                                          g.tokenId,
                                          g.grantId,
                                          status: 'paused',
                                        ),
                                      ),
                                child: Text(l10n.botPauseBtn),
                              ),
                            TextButton(
                              onPressed: isOffline || _busyMutation
                                  ? null
                                  : () => _mutateScopeBotGrant(
                                      scope,
                                      (api) => api.revokeBotGrant(
                                        g.tokenId,
                                        g.grantId,
                                      ),
                                    ),
                              child: Text(
                                l10n.admRevoke,
                                style: TextStyle(color: c.danger),
                              ),
                            ),
                          ],
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}

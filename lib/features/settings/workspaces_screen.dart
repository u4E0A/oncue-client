import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

int _roleRank(ScopeMember member) {
  if (member.status == MemberStatus.shadow) return 3;
  return switch (member.role) {
    ScopeRole.owner => 0,
    ScopeRole.admin => 1,
    ScopeRole.member => 2,
  };
}

class WorkspacesSettingsScreen extends ConsumerStatefulWidget {
  const WorkspacesSettingsScreen({super.key, this.initialScopeId});

  final String? initialScopeId;

  @override
  ConsumerState<WorkspacesSettingsScreen> createState() =>
      _WorkspacesSettingsScreenState();
}

class _WorkspacesSettingsScreenState
    extends ConsumerState<WorkspacesSettingsScreen> {
  String? _selectedScopeId;
  final _searchCtrl = TextEditingController();
  bool _searchingUsers = false;
  String? _searchError;
  List<DirectoryUser> _searchResults = const <DirectoryUser>[];
  ScopeInviteResponse? _latestInvite;
  bool _creatingInvite = false;
  bool _busyMutation = false;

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
      _latestInvite = null;
      _searchResults = const <DirectoryUser>[];
      _searchError = null;
      _searchCtrl.clear();
    });
  }

  Future<void> _openCreateWorkspaceDialog() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const WorkspaceEditorDialog(
        title: '新建团队工作区',
        nameKey: ValueKey('create-workspace-name-input'),
        submitKey: ValueKey('confirm-create-workspace-btn'),
        submitLabel: '创建',
        hintText: '例如：产品研发组',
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
      if (mounted) _selectScope(created.scopeId);
      _showSnack('已创建工作区「${created.name}」');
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
      if (mounted) _selectScope(claim.scopeId);
      _showSnack(
        claim.reclaimedTasks > 0
            ? '已加入工作区，并认领 ${claim.reclaimedTasks} 项待分配任务'
            : '已成功加入工作区',
      );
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
    final saved = await showDialog<(String, String)>(
      context: context,
      builder: (_) => WorkspaceEditorDialog(
        title: '编辑工作区',
        initialName: scope.name,
        initialColor: scope.accentColor,
        nameKey: const ValueKey('edit-workspace-name-input'),
        submitKey: const ValueKey('save-workspace-edit-btn'),
        submitLabel: '保存',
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
      _showSnack('工作区设置已更新');
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _generateInvite(Scope scope) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _creatingInvite = true);
    try {
      final inv = await api.createInvite(scope.scopeId);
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
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) {
      setState(() {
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
      if (mounted) setState(() => _searchResults = items);
    } on ApiProblemException catch (e) {
      if (mounted) setState(() => _searchError = e.userMessage);
    } finally {
      if (mounted) setState(() => _searchingUsers = false);
    }
  }

  Future<void> _addMember(Scope scope, DirectoryUser target) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      final res = await api.addRegisteredMember(
        scope.scopeId,
        targetUsername: target.username,
      );
      invalidateWorkspaceData(ref);
      await _searchUsers(scope);
      _showSnack(
        res.reclaimedTasks > 0
            ? '已添加「${res.member.displayName}」，并同步 ${res.reclaimedTasks} 项待分配任务'
            : '已添加成员「${res.member.displayName}」',
      );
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
      _showSnack('已将「${member.displayName}」设为${workspaceRoleLabel(nextRole)}');
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _removeMember(Scope scope, ScopeMember member) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: '移除成员',
      message:
          '确定将「${member.displayName}」移出「${scope.name}」吗？该成员在该工作区内的未完成指派任务将自动转为待认领。',
      confirmLabel: '确认移除',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => _busyMutation = true);
    try {
      final res = await api.removeMember(scope.scopeId, member.userId);
      invalidateWorkspaceData(ref);
      _showSnack(
        res.unassignedTasks > 0
            ? '已移除「${member.displayName}」，${res.unassignedTasks} 项指派任务已自动取消指派'
            : '已移除成员「${member.displayName}」',
      );
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _busyMutation = false);
    }
  }

  Future<void> _leaveWorkspace(Scope scope, User user) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: '退出工作区',
      message: '确定退出「${scope.name}」吗？退出后你将不再收到该工作区的任务与通知。',
      confirmLabel: '确认退出',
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
      _showSnack('已退出工作区「${scope.name}」');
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
    final c = context.oncueColors;
    final user = ref.watch(authControllerProvider.select((s) => s.user));
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final scopesAsync = ref.watch(scopesProvider);
    final membersAsync = ref.watch(membersByScopeProvider);
    final scopesData = scopesAsync.valueOrNull;
    final scopes = scopesData?.data ?? const <Scope>[];
    final isOffline =
        isOfflineSession || scopesData?.isFromOfflineCache == true;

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
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => GoRouter.maybeOf(context)?.go('/settings'),
              ),
        title: const Text('工作区与成员'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(scopesProvider);
          ref.invalidate(membersByScopeProvider);
          await ref.read(scopesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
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
                  message: formatFriendlyError(
                    scopesAsync.error!,
                    fallback: '无法加载工作区，请稍后重试',
                  ),
                  onRetry: () => ref.invalidate(scopesProvider),
                ),
              )
            else if (sortedScopes.isEmpty)
              const OnCueContentContainer(
                child: EmptyStateCard(
                  icon: Icons.workspaces_outline,
                  title: '暂无工作区',
                  subtitle: '可点击上方按钮新建团队工作区或输入邀请码加入。',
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
    final canManage = isOwner || myRole == ScopeRole.admin;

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
        const SizedBox(height: 12),
        WorkspaceInvitesCard(
          latestInvite: _latestInvite,
          creatingInvite: _creatingInvite,
          searchingUsers: _searchingUsers,
          disabled: isOffline || _busyMutation,
          searchController: _searchCtrl,
          searchError: _searchError,
          searchResults: _searchResults,
          onGenerateInvite: () => _generateInvite(scope),
          onSearchUsers: () => _searchUsers(scope),
          onAddMember: (u) => _addMember(scope, u),
          onCopiedInvite: () => _showSnack('已复制邀请码'),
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
      ),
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
            label: const Text('退出当前工作区'),
          ),
        ),
      ],
    ];
  }
}

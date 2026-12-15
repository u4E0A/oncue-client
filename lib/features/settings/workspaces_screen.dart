import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

const List<String> _kScopeAccentPresets = <String>[
  '#0E7490',
  '#2563EB',
  '#16A34A',
  '#D97706',
  '#DC2626',
  '#7C3AED',
];

String _roleLabel(ScopeRole role) => switch (role) {
  ScopeRole.owner => '负责人',
  ScopeRole.admin => '管理员',
  ScopeRole.member => '成员',
};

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
  bool _appliedInitialScope = false;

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
      builder: (_) => const _WorkspaceEditorDialog(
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
      if (mounted) {
        _selectScope(created.scopeId);
      }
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
      builder: (_) => _JoinByInviteDialog(api: api),
    );
    if (confirmedCode == null || !mounted) return;

    setState(() => _busyMutation = true);
    try {
      final claim = await api.acceptInvite(confirmedCode);
      invalidateWorkspaceData(ref);
      if (mounted) {
        _selectScope(claim.scopeId);
      }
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
      builder: (_) => _WorkspaceEditorDialog(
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
      if (mounted) {
        setState(() => _latestInvite = inv);
      }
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
      if (mounted) {
        setState(() => _searchResults = items);
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() => _searchError = e.userMessage);
      }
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
      _showSnack('已将「${member.displayName}」设为${_roleLabel(nextRole)}');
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
        ref.read(selectedScopeFilterProvider.notifier).state = 'ALL';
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
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final scopesAsync = ref.watch(scopesProvider);
    final membersAsync = ref.watch(membersByScopeProvider);
    final scopesData = scopesAsync.valueOrNull;
    final scopes = scopesData?.data ?? const <Scope>[];
    final isOffline =
        auth.isOfflineSession || scopesData?.isFromOfflineCache == true;

    if (!_appliedInitialScope && scopes.isNotEmpty) {
      _appliedInitialScope = true;
      final preferred = widget.initialScopeId;
      if (preferred != null &&
          scopes.any((s) => s.scopeId == preferred)) {
        _selectedScopeId = preferred;
      } else {
        _selectedScopeId = scopes.first.scopeId;
      }
    }

    final sortedScopes = [...scopes]
      ..sort((a, b) {
        final aPersonal = a.scopeId == user?.personalScopeId ? 0 : 1;
        final bPersonal = b.scopeId == user?.personalScopeId ? 0 : 1;
        return aPersonal.compareTo(bPersonal);
      });

    final selectedScope = sortedScopes.isEmpty
        ? null
        : sortedScopes.firstWhere(
            (s) => s.scopeId == _selectedScopeId,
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
                maxWidth: 980,
                child: OfflineCacheBanner(
                  cachedAt: scopesData?.cachedAt,
                  onRetry: () {
                    ref.invalidate(scopesProvider);
                    ref.invalidate(membersByScopeProvider);
                  },
                ),
              ),
            OnCueContentContainer(
              maxWidth: 980,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      key: const ValueKey('workspace-create-btn'),
                      onPressed: isOffline || _busyMutation
                          ? null
                          : _openCreateWorkspaceDialog,
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('新建工作区'),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('workspace-join-btn'),
                      onPressed: isOffline || _busyMutation
                          ? null
                          : _openJoinByInviteDialog,
                      icon: const Icon(Icons.vpn_key_outlined, size: 17),
                      label: const Text('通过邀请码加入'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (scopesAsync.isLoading && sortedScopes.isEmpty)
              const OnCueContentContainer(
                maxWidth: 980,
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (scopesAsync.hasError && sortedScopes.isEmpty)
              OnCueContentContainer(
                maxWidth: 980,
                child: ErrorRetryCard(
                  message: '无法加载工作区：${scopesAsync.error}',
                  onRetry: () => ref.invalidate(scopesProvider),
                ),
              )
            else if (sortedScopes.isEmpty)
              const OnCueContentContainer(
                maxWidth: 980,
                child: EmptyStateCard(
                  icon: Icons.workspaces_outline,
                  title: '暂无工作区',
                  subtitle: '可点击上方按钮新建团队工作区或输入邀请码加入。',
                ),
              )
            else ...[
              OnCueContentContainer(
                maxWidth: 980,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: sortedScopes.map((s) {
                      final isPersonal = s.scopeId == user?.personalScopeId;
                      final label = isPersonal ? '个人空间' : s.name;
                      final selected = selectedScope?.scopeId == s.scopeId;
                      return ChoiceChip(
                        avatar: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: parseHexColor(s.accentColor),
                            shape: BoxShape.circle,
                          ),
                        ),
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) => _selectScope(s.scopeId),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (selectedScope != null)
                ..._buildSelectedScopeSections(
                  context: context,
                  c: c,
                  user: user,
                  scope: selectedScope,
                  membersMap:
                      membersAsync.valueOrNull?.data ??
                      const <String, List<ScopeMember>>{},
                  membersLoading: membersAsync.isLoading,
                  isOffline: isOffline,
                ).map(
                  (section) => OnCueContentContainer(
                    maxWidth: 980,
                    child: section,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSelectedScopeSections({
    required BuildContext context,
    required OnCueColors c,
    required User? user,
    required Scope scope,
    required Map<String, List<ScopeMember>> membersMap,
    required bool membersLoading,
    required bool isOffline,
  }) {
    final isPersonal = scope.scopeId == user?.personalScopeId;
    if (isPersonal) {
      return [
        Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: c.brandSoft,
                child: Icon(Icons.person_outline, color: c.brand, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '个人空间',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.brandSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '仅自己可见',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: c.brand,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '个人空间用于整理只属于你自己的日程与待办。需要与他人协作分配任务时，可新建团队工作区或通过邀请码加入团队。',
                      style: TextStyle(fontSize: 13, color: c.inkSec),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ];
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: parseHexColor(scope.accentColor),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scope.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '你的身份：${_roleLabel(myRole)} · 共 ${members.length} 名成员',
                        style: TextStyle(fontSize: 12, color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                if (canManage)
                  OutlinedButton.icon(
                    key: const ValueKey('workspace-edit-btn'),
                    onPressed: isOffline || _busyMutation
                        ? null
                        : () => _openEditScopeDialog(scope),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('编辑'),
                  ),
              ],
            ),
          ),
        ),
        if (canManage) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '邀请与添加成员',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const Spacer(),
                      FilledButton.tonalIcon(
                        key: const ValueKey('workspace-create-invite-btn'),
                        onPressed: isOffline || _creatingInvite || _busyMutation
                            ? null
                            : () => _generateInvite(scope),
                        icon: const Icon(Icons.link, size: 16),
                        label: Text(_creatingInvite ? '生成中…' : '生成邀请码'),
                      ),
                    ],
                  ),
                  if (_latestInvite != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.brandSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: c.brand.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SelectableText(
                                  _latestInvite!.inviteCode,
                                  key: const ValueKey('generated-invite-code'),
                                  style: OnCueTextStyles.monoNum(
                                    TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  '有效期至 ${formatShortDateTime(_latestInvite!.expiresAt)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: c.inkSec,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: _latestInvite!.inviteCode),
                              );
                              _showSnack('已复制邀请码');
                            },
                            icon: const Icon(Icons.copy, size: 15),
                            label: const Text('复制'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('workspace-user-search-input'),
                          controller: _searchCtrl,
                          enabled: !isOffline && !_busyMutation,
                          decoration: const InputDecoration(
                            labelText: '搜索已注册成员（用户名或昵称）',
                            prefixIcon: Icon(Icons.search, size: 18),
                          ),
                          onSubmitted: (_) => _searchUsers(scope),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const ValueKey('workspace-user-search-btn'),
                        onPressed: isOffline || _searchingUsers || _busyMutation
                            ? null
                            : () => _searchUsers(scope),
                        child: Text(_searchingUsers ? '搜索中' : '搜索'),
                      ),
                    ],
                  ),
                  if (_searchError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _searchError!,
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ],
                  if (_searchResults.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ..._searchResults.map((u) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          u.displayName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.ink,
                          ),
                        ),
                        subtitle: Text(
                          '@${u.username}${u.emailMasked != null ? ' · ${u.emailMasked}' : ''}',
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                        trailing: u.alreadyInScope
                            ? Text(
                                '已在工作区',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.inkMuted,
                                ),
                              )
                            : TextButton(
                                key: ValueKey('add-user-${u.username}'),
                                onPressed: isOffline || _busyMutation
                                    ? null
                                    : () => _addMember(scope, u),
                                child: const Text('添加'),
                              ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '成员列表',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 8),
                if (membersLoading && members.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (members.isEmpty)
                  Text(
                    '暂无成员记录',
                    style: TextStyle(fontSize: 12, color: c.inkMuted),
                  )
                else
                  ...members.map((m) {
                    final isSelf = m.userId == user?.userId;
                    final isShadow = m.status == MemberStatus.shadow;
                    final canChangeRole =
                        isOwner &&
                        !isOffline &&
                        !isSelf &&
                        !isShadow &&
                        m.role != ScopeRole.owner;
                    final canRemove =
                        canManage &&
                        !isOffline &&
                        !isSelf &&
                        m.role != ScopeRole.owner &&
                        (isOwner ||
                            isShadow ||
                            m.role == ScopeRole.member);

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${m.displayName}${isSelf ? '（我）' : ''}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isShadow
                                  ? c.warnSoft
                                  : (m.role == ScopeRole.owner
                                        ? c.brandSoft
                                        : c.surfaceSubtle),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              isShadow ? '占位成员' : _roleLabel(m.role),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isShadow
                                    ? c.warn
                                    : (m.role == ScopeRole.owner
                                          ? c.brand
                                          : c.inkSec),
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: m.username != null && m.username!.isNotEmpty
                          ? Text(
                              '@${m.username}',
                              style: OnCueTextStyles.monoNum(
                                TextStyle(fontSize: 11, color: c.inkMuted),
                              ),
                            )
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canChangeRole)
                            PopupMenuButton<ScopeRole>(
                              key: ValueKey('role-menu-${m.userId}'),
                              tooltip: '调整角色',
                              enabled: !_busyMutation,
                              onSelected: (nextRole) {
                                if (nextRole != m.role) {
                                  _changeMemberRole(scope, m, nextRole);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: ScopeRole.admin,
                                  child: Text('设为管理员'),
                                ),
                                PopupMenuItem(
                                  value: ScopeRole.member,
                                  child: Text('设为普通成员'),
                                ),
                              ],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _roleLabel(m.role),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.brand,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      size: 16,
                                      color: c.brand,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (canRemove)
                            IconButton(
                              key: ValueKey('remove-member-${m.userId}'),
                              tooltip: '移除成员',
                              onPressed: _busyMutation
                                  ? null
                                  : () => _removeMember(scope, m),
                              icon: Icon(
                                Icons.person_remove_outlined,
                                size: 18,
                                color: c.danger,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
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

class _WorkspaceEditorDialog extends StatefulWidget {
  const _WorkspaceEditorDialog({
    required this.title,
    required this.nameKey,
    required this.submitKey,
    required this.submitLabel,
    this.initialName = '',
    this.initialColor,
    this.hintText,
  });

  final String title;
  final Key nameKey;
  final Key submitKey;
  final String submitLabel;
  final String initialName;
  final String? initialColor;
  final String? hintText;

  @override
  State<_WorkspaceEditorDialog> createState() => _WorkspaceEditorDialogState();
}

class _WorkspaceEditorDialogState extends State<_WorkspaceEditorDialog> {
  late final TextEditingController _nameCtrl;
  late String _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColor ?? _kScopeAccentPresets.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: widget.nameKey,
                controller: _nameCtrl,
                autofocus: true,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: '工作区名称',
                  hintText: widget.hintText,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '标识色',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _kScopeAccentPresets.map((hex) {
                  final active =
                      _selectedColor.toLowerCase() == hex.toLowerCase();
                  return InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => setState(() => _selectedColor = hex),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: parseHexColor(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active ? Colors.white : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: parseHexColor(
                                    hex,
                                  ).withValues(alpha: 0.45),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: widget.submitKey,
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop((name, _selectedColor));
          },
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

class _JoinByInviteDialog extends StatefulWidget {
  const _JoinByInviteDialog({required this.api});

  final OnCueApiClient api;

  @override
  State<_JoinByInviteDialog> createState() => _JoinByInviteDialogState();
}

class _JoinByInviteDialogState extends State<_JoinByInviteDialog> {
  final _codeCtrl = TextEditingController();
  InvitePreview? _preview;
  String? _errMsg;
  bool _loadingPreview = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final raw = _codeCtrl.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      _loadingPreview = true;
      _errMsg = null;
    });
    try {
      final res = await widget.api.previewInvite(raw);
      if (mounted) {
        setState(() => _preview = res);
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() {
          _preview = null;
          _errMsg = e.userMessage;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loadingPreview = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return AlertDialog(
      title: const Text('通过邀请码加入工作区'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('join-invite-code-input'),
                      controller: _codeCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: '邀请码',
                        hintText: '粘贴团队成员分享的邀请码',
                      ),
                      onSubmitted: (_) => _lookup(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    key: const ValueKey('preview-invite-btn'),
                    onPressed: _loadingPreview ? null : _lookup,
                    child: Text(_loadingPreview ? '查询中' : '查看'),
                  ),
                ],
              ),
              if (_errMsg != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errMsg!,
                  style: TextStyle(fontSize: 12, color: c.danger),
                ),
              ],
              if (_preview != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: c.brand.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _preview!.scopeName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '邀请人：${_preview!.inviterName}',
                        style: TextStyle(fontSize: 12, color: c.inkSec),
                      ),
                      if (_preview!.shadowDisplayName != null)
                        Text(
                          '将接管占位成员「${_preview!.shadowDisplayName}」'
                          '（${_preview!.shadowTaskCount} 项任务）',
                          style: TextStyle(fontSize: 12, color: c.brand),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('confirm-join-invite-btn'),
          onPressed: _preview == null
              ? null
              : () => Navigator.of(context).pop(_codeCtrl.text.trim()),
          child: const Text('确认加入'),
        ),
      ],
    );
  }
}

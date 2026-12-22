import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class WorkspaceInvitesCard extends StatelessWidget {
  const WorkspaceInvitesCard({
    super.key,
    required this.latestInvite,
    required this.creatingInvite,
    required this.searchingUsers,
    required this.disabled,
    required this.searchController,
    required this.searchError,
    required this.searchResults,
    required this.onGenerateInvite,
    required this.onSearchUsers,
    required this.onAddMember,
    required this.onCopiedInvite,
  });

  final ScopeInviteResponse? latestInvite;
  final bool creatingInvite;
  final bool searchingUsers;
  final bool disabled;
  final TextEditingController searchController;
  final String? searchError;
  final List<DirectoryUser> searchResults;
  final VoidCallback onGenerateInvite;
  final VoidCallback onSearchUsers;
  final ValueChanged<DirectoryUser> onAddMember;
  final VoidCallback onCopiedInvite;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('邀请与添加成员', style: OnCueTextStyles.sectionTitle(c)),
                const Spacer(),
                FilledButton.tonalIcon(
                  key: const ValueKey('workspace-create-invite-btn'),
                  onPressed: disabled || creatingInvite
                      ? null
                      : onGenerateInvite,
                  icon: const Icon(Icons.link, size: 16),
                  label: Text(creatingInvite ? '生成中…' : '生成邀请码'),
                ),
              ],
            ),
            if (latestInvite != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.brandSoft,
                  borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
                  border: Border.all(color: c.brand.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            latestInvite!.inviteCode,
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
                            '有效期至 ${formatShortDateTime(latestInvite!.expiresAt)}',
                            style: TextStyle(fontSize: 11, color: c.inkSec),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: latestInvite!.inviteCode),
                        );
                        onCopiedInvite();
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
                    controller: searchController,
                    enabled: !disabled,
                    decoration: const InputDecoration(
                      labelText: '搜索已注册成员（用户名或昵称）',
                      prefixIcon: Icon(Icons.search, size: 18),
                    ),
                    onSubmitted: (_) => onSearchUsers(),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('workspace-user-search-btn'),
                  onPressed: disabled || searchingUsers ? null : onSearchUsers,
                  child: Text(searchingUsers ? '搜索中' : '搜索'),
                ),
              ],
            ),
            if (searchError != null) ...[
              const SizedBox(height: 8),
              Text(
                searchError!,
                style: TextStyle(fontSize: 12, color: c.danger),
              ),
            ],
            if (searchResults.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...searchResults.map((u) {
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
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        )
                      : TextButton(
                          key: ValueKey('add-user-${u.username}'),
                          onPressed: disabled ? null : () => onAddMember(u),
                          child: const Text('添加'),
                        ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

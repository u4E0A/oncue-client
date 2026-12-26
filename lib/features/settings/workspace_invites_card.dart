import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class WorkspaceInvitesCard extends StatelessWidget {
  const WorkspaceInvitesCard({
    super.key,
    required this.latestInvite,
    this.outgoingInvites = const <ScopeTargetedInvite>[],
    this.onRevokeInvite,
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
  final List<ScopeTargetedInvite> outgoingInvites;
  final ValueChanged<ScopeTargetedInvite>? onRevokeInvite;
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
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.wsInvitesTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OnCueTextStyles.sectionTitle(c),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  key: const ValueKey('workspace-create-invite-btn'),
                  onPressed: disabled || creatingInvite
                      ? null
                      : onGenerateInvite,
                  icon: const Icon(Icons.link, size: 16),
                  label: Text(
                    creatingInvite
                        ? l10n.commonCreating
                        : l10n.wsCreateInviteBtn,
                  ),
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
                              OnCueTextStyles.sectionTitle(c),
                            ),
                          ),
                          Text(
                            l10n.wsInviteExpires(
                              formatShortDateTime(
                                latestInvite!.expiresAt,
                                locale: locale,
                              ),
                            ),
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
                      label: Text(l10n.commonCopy),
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
                    decoration: InputDecoration(
                      labelText: l10n.wsUserSearchLabel,
                      prefixIcon: const Icon(Icons.search, size: 18),
                    ),
                    onSubmitted: (_) => onSearchUsers(),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('workspace-user-search-btn'),
                  onPressed: disabled || searchingUsers ? null : onSearchUsers,
                  child: Text(
                    searchingUsers ? l10n.commonSearching : l10n.commonSearch,
                  ),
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
            if (outgoingInvites.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.wsPendingInvitesTitle,
                style: OnCueTextStyles.bodyMuted(c),
              ),
              for (final inv in outgoingInvites)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    inv.targetDisplayName ??
                        inv.targetUsername ??
                        inv.shadowDisplayName ??
                        inv.inviteId,
                  ),
                  subtitle: Text(l10n.wsInviteStatusPending),
                  trailing: onRevokeInvite == null
                      ? null
                      : TextButton(
                          onPressed: disabled
                              ? null
                              : () => onRevokeInvite!(inv),
                          child: Text(l10n.admRevoke),
                        ),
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
                      fontWeight: OnCueTextStyles.emphasisWeight,
                      color: c.ink,
                    ),
                  ),
                  subtitle: Text(
                    '@${u.username}${u.emailMasked != null ? ' · ${u.emailMasked}' : ''}',
                    style: TextStyle(fontSize: 11, color: c.inkMuted),
                  ),
                  trailing: u.alreadyInScope
                      ? Text(
                          l10n.wsAlreadyInScope,
                          style: TextStyle(fontSize: 11, color: c.inkMuted),
                        )
                      : TextButton(
                          key: ValueKey('add-user-${u.username}'),
                          onPressed: disabled ? null : () => onAddMember(u),
                          child: Text(l10n.commonAdd),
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

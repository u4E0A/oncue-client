import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import 'workspace_governance_card.dart';

class WorkspaceMembersCard extends StatelessWidget {
  const WorkspaceMembersCard({
    super.key,
    required this.members,
    this.onInviteShadow,
    required this.membersLoading,
    required this.currentUserId,
    required this.isOwner,
    required this.canManage,
    required this.isOffline,
    required this.busyMutation,
    required this.onChangeRole,
    required this.onRemoveMember,
  });

  final List<ScopeMember> members;
  final ValueChanged<ScopeMember>? onInviteShadow;
  final bool membersLoading;
  final String? currentUserId;
  final bool isOwner;
  final bool canManage;
  final bool isOffline;
  final bool busyMutation;
  final void Function(ScopeMember member, ScopeRole nextRole) onChangeRole;
  final ValueChanged<ScopeMember> onRemoveMember;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.wsMembersListTitle,
              style: OnCueTextStyles.sectionTitle(c),
            ),
            const SizedBox(height: 8),
            if (membersLoading && members.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (members.isEmpty)
              Text(l10n.wsMembersEmpty, style: OnCueTextStyles.bodyMuted(c))
            else
              ...members.map((m) {
                final isSelf = m.userId == currentUserId;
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
                    (isOwner || isShadow || m.role == ScopeRole.member);

                final details = [
                  if (m.username?.isNotEmpty == true) '@${m.username}',
                  if (OnCueTextStyles.isDesktop && !isShadow)
                    l10n.wsActiveBadge,
                  if (m.uniqueAliases.isNotEmpty)
                    l10n.wsAliases(m.uniqueAliases.join(', ')),
                ];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${m.displayName}${isSelf ? l10n.commonMeSuffix : ''}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: OnCueTextStyles.emphasisWeight,
                            color: c.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      OnCueBadge(
                        label: isShadow
                            ? l10n.wsShadowBadge
                            : workspaceRoleLabel(m.role, l10n),
                        color: isShadow
                            ? c.warn
                            : (m.role == ScopeRole.owner ? c.brand : c.inkSec),
                        backgroundColor: isShadow
                            ? c.warnSoft
                            : (m.role == ScopeRole.owner
                                  ? c.brandSoft
                                  : c.surfaceSubtle),
                        fontSize: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        borderRadius: 5,
                      ),
                    ],
                  ),
                  subtitle: details.isNotEmpty
                      ? Text(
                          details.join(' · '),
                          style: OnCueTextStyles.monoNum(
                            TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isShadow &&
                          onInviteShadow != null &&
                          canManage &&
                          !isOffline)
                        IconButton(
                          tooltip: l10n.wsCreateInviteBtn,
                          onPressed: busyMutation
                              ? null
                              : () => onInviteShadow!(m),
                          icon: Icon(Icons.link, size: 16, color: c.brand),
                        ),
                      if (canChangeRole)
                        PopupMenuButton<ScopeRole>(
                          key: ValueKey('role-menu-${m.userId}'),
                          tooltip: l10n.wsRoleMenuTooltip,
                          enabled: !busyMutation,
                          onSelected: (nextRole) {
                            if (nextRole != m.role) {
                              onChangeRole(m, nextRole);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: ScopeRole.admin,
                              child: Text(l10n.wsSetAdmin),
                            ),
                            PopupMenuItem(
                              value: ScopeRole.member,
                              child: Text(l10n.wsSetMember),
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
                                  workspaceRoleLabel(m.role, l10n),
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
                          tooltip: l10n.wsRemoveMemberConfirm,
                          onPressed: busyMutation
                              ? null
                              : () => onRemoveMember(m),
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
    );
  }
}

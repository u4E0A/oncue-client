import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../l10n/generated/app_localizations.dart';

String workspaceRoleLabel(ScopeRole role, AppLocalizations l10n) =>
    switch (role) {
      ScopeRole.owner => l10n.wsRoleOwner,
      ScopeRole.admin => l10n.wsRoleAdmin,
      ScopeRole.member => l10n.wsRoleMember,
    };

class WorkspaceGovernanceCard extends StatelessWidget {
  const WorkspaceGovernanceCard({
    super.key,
    required this.scope,
    required this.myRole,
    required this.memberCount,
    required this.canManage,
    required this.disabled,
    required this.onEdit,
  });

  final Scope scope;
  final ScopeRole myRole;
  final int memberCount;
  final bool canManage;
  final bool disabled;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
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
                  Text(scope.name, style: OnCueTextStyles.cardTitle(c)),
                  const SizedBox(height: 2),
                  Text(
                    [
                      l10n.wsGovernanceSummary(
                        workspaceRoleLabel(myRole, l10n),
                        memberCount,
                      ),
                      if (scope.organizationId != null)
                        l10n.wsOrgManagedBadge,
                    ].join(' · '),
                    style: OnCueTextStyles.bodyMuted(c),
                  ),
                ],
              ),
            ),
            if (canManage)
              OutlinedButton.icon(
                key: const ValueKey('workspace-edit-btn'),
                onPressed: disabled ? null : onEdit,
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: Text(l10n.commonEdit),
              ),
          ],
        ),
      ),
    );
  }
}

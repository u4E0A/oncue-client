import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';

String workspaceRoleLabel(ScopeRole role) => switch (role) {
  ScopeRole.owner => '负责人',
  ScopeRole.admin => '管理员',
  ScopeRole.member => '成员',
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
                    '你的身份：${workspaceRoleLabel(myRole)} · 共 $memberCount 名成员',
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
                label: const Text('编辑'),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';

class WorkspaceActionBar extends StatelessWidget {
  const WorkspaceActionBar({
    super.key,
    required this.disabled,
    required this.onCreateWorkspace,
    required this.onJoinByInvite,
  });

  final bool disabled;
  final VoidCallback onCreateWorkspace;
  final VoidCallback onJoinByInvite;

  @override
  Widget build(BuildContext context) {
    return OnCueContentContainer(
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const ValueKey('workspace-create-btn'),
              onPressed: disabled ? null : onCreateWorkspace,
              icon: const Icon(Icons.add, size: 17),
              label: const Text('新建工作区'),
            ),
            OutlinedButton.icon(
              key: const ValueKey('workspace-join-btn'),
              onPressed: disabled ? null : onJoinByInvite,
              icon: const Icon(Icons.vpn_key_outlined, size: 17),
              label: const Text('通过邀请码加入'),
            ),
          ],
        ),
      ),
    );
  }
}

class WorkspaceListPane extends StatelessWidget {
  const WorkspaceListPane({
    super.key,
    required this.scopes,
    required this.personalScopeId,
    required this.selectedScopeId,
    required this.onSelectScope,
  });

  final List<Scope> scopes;
  final String? personalScopeId;
  final String? selectedScopeId;
  final ValueChanged<String> onSelectScope;

  @override
  Widget build(BuildContext context) {
    return OnCueContentContainer(
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: scopes.map((s) {
            final isPersonal = s.scopeId == personalScopeId;
            final label = isPersonal ? '个人空间' : s.name;
            final selected = selectedScopeId == s.scopeId;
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
              onSelected: (_) => onSelectScope(s.scopeId),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class PersonalWorkspaceCard extends StatelessWidget {
  const PersonalWorkspaceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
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
                      OnCueBadge(
                        label: '仅自己可见',
                        color: c.brand,
                        backgroundColor: c.brandSoft,
                        borderRadius: OnCueTokens.radiusPill,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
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
    );
  }
}

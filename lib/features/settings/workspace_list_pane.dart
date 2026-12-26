import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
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
    final l10n = context.l10n;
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
              label: Text(l10n.wsCreateBtn),
            ),
            OutlinedButton.icon(
              key: const ValueKey('workspace-join-btn'),
              onPressed: disabled ? null : onJoinByInvite,
              icon: const Icon(Icons.vpn_key_outlined, size: 17),
              label: Text(l10n.wsJoinBtn),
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
    final l10n = context.l10n;
    return OnCueContentContainer(
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: scopes.map((s) {
            final isPersonal = s.scopeId == personalScopeId;
            final label = isPersonal ? l10n.commonPersonalSpace : s.name;
            final selected = selectedScopeId == s.scopeId;
            return ChoiceChip(
              showCheckmark: OnCueTextStyles.isDesktop ? false : null,
              selectedColor: OnCueTextStyles.isDesktop
                  ? context.oncueColors.ink
                  : null,
              labelStyle: OnCueTextStyles.isDesktop && selected
                  ? Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.oncueColors.surface)
                  : null,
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
    final l10n = context.l10n;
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.commonPersonalSpace,
                        style: OnCueTextStyles.listTitle(c),
                      ),
                      OnCueBadge(
                        label: l10n.wsPersonalOnlyMe,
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
                    l10n.wsPersonalDesc,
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

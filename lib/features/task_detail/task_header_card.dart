import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/task_rules.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';
import 'desktop_task_meta.dart';

class TaskHeaderCard extends StatelessWidget {
  const TaskHeaderCard({
    super.key,
    required this.task,
    this.members = const [],
    this.currentUserId = '',
    this.allowActions = false,
    required this.scope,
    required this.titleController,
    required this.isReadOnly,
    required this.onTitleChanged,
  });

  final TaskCard task;
  final List<ScopeMember> members;
  final String currentUserId;
  final bool allowActions;
  final Scope? scope;
  final TextEditingController titleController;
  final bool isReadOnly;
  final VoidCallback onTitleChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final stateMeta = TaskStateMeta.of(task.state, c, l10n: l10n);
    final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
    final scopeLabel = task.scopeId.startsWith('personal/')
        ? l10n.commonPersonalSpace
        : (scope?.localizedLabel(l10n) ?? task.scopeId);
    final titleUnits = visualWidth(titleController.text.trim());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          scopeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: OnCueTextStyles.emphasisWeight,
                            color: c.accentText(accent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OnCueBadge(
                        label: stateMeta.label,
                        color: stateMeta.color,
                        backgroundColor: stateMeta.badgeBackground,
                        borderRadius: 5,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.commonVersionTag(task.version),
                  style: OnCueTextStyles.monoNum(
                    TextStyle(fontSize: 11, color: c.inkFaint),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: titleController,
              enabled: !isReadOnly,
              maxLength: 30,
              style: TextStyle(
                fontSize: 17,
                fontWeight: OnCueTextStyles.headingWeight,
                color: c.ink,
              ),
              decoration: InputDecoration(
                counterText: '$titleUnits/$kMaxTitleVisualUnits',
              ),
              onChanged: (_) => onTitleChanged(),
            ),
            DesktopTaskMeta(
              task: task,
              currentUserId: currentUserId,
              members: members,
              allowActions: allowActions,
            ),
          ],
        ),
      ),
    );
  }
}

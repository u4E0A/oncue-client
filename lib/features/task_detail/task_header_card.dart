import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/task_rules.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';

class TaskHeaderCard extends StatelessWidget {
  const TaskHeaderCard({
    super.key,
    required this.task,
    required this.scope,
    required this.titleController,
    required this.isReadOnly,
    required this.onTitleChanged,
  });

  final TaskCard task;
  final Scope? scope;
  final TextEditingController titleController;
  final bool isReadOnly;
  final VoidCallback onTitleChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final stateMeta = TaskStateMeta.of(task.state, c);
    final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
    final scopeLabel = task.scopeId.startsWith('personal/')
        ? '个人空间'
        : (scope?.displayLabel ?? task.scopeId);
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
                Text(
                  scopeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accent,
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
                const Spacer(),
                Text(
                  'v${task.version}',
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
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
              decoration: InputDecoration(
                counterText: '$titleUnits/$kMaxTitleVisualUnits',
              ),
              onChanged: (_) => onTitleChanged(),
            ),
          ],
        ),
      ),
    );
  }
}

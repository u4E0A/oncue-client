import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/formatters.dart';

class TaskPendingDiffCard extends StatelessWidget {
  const TaskPendingDiffCard({
    super.key,
    required this.pendingDiff,
    required this.membersById,
    required this.tasksById,
  });

  final List<SubstantiveDiff> pendingDiff;
  final Map<String, ScopeMember> membersById;
  final Map<String, TaskCard> tasksById;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      key: const ValueKey('task-pending-diff-card'),
      padding: const EdgeInsets.all(OnCueTokens.spaceMd),
      decoration: BoxDecoration(
        color: c.confirmSoft,
        borderRadius: BorderRadius.circular(OnCueTokens.radiusLg),
        border: Border.all(color: c.confirmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '任务内容有变更，请核对后确认',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.confirm,
            ),
          ),
          const SizedBox(height: 6),
          ...pendingDiff.map((d) {
            final label = formatDiffFieldLabel(d.fieldName);
            final before = formatDiffValue(
              d.fieldName,
              d.before,
              membersMap: membersById,
              tasksMap: tasksById,
            );
            final after = formatDiffValue(
              d.fieldName,
              d.after,
              membersMap: membersById,
              tasksMap: tasksById,
            );
            return Text(
              '$label：$before → $after',
              style: TextStyle(fontSize: 12, color: c.inkSec),
            );
          }),
        ],
      ),
    );
  }
}

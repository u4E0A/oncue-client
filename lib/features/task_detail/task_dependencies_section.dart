import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';

class TaskDependenciesSection extends StatelessWidget {
  const TaskDependenciesSection({
    super.key,
    required this.dependsOn,
    required this.tasksById,
    required this.isReadOnly,
    required this.onOpenDependency,
    required this.onAddPressed,
    required this.onRemoveDependency,
  });

  final List<String> dependsOn;
  final Map<String, TaskCard> tasksById;
  final bool isReadOnly;
  final void Function(String taskId) onOpenDependency;
  final VoidCallback onAddPressed;
  final void Function(String taskId) onRemoveDependency;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Card(
      key: const ValueKey('task-dependencies-card'),
      child: Padding(
        padding: const EdgeInsets.all(OnCueTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '前置依赖（${dependsOn.length}）',
                  style: OnCueTextStyles.sectionTitle(c),
                ),
                const Spacer(),
                if (!isReadOnly)
                  TextButton.icon(
                    key: const ValueKey('task-add-dep-btn'),
                    onPressed: onAddPressed,
                    icon: const Icon(Icons.add_link, size: 16),
                    label: const Text('添加前置'),
                  ),
              ],
            ),
            if (dependsOn.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('暂无前置任务限制', style: OnCueTextStyles.bodyMuted(c)),
              )
            else ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: dependsOn.map((depId) {
                  final dep = tasksById[depId];
                  final stateMeta = dep != null
                      ? TaskStateMeta.of(dep.state, c)
                      : null;
                  return InputChip(
                    label: Text(
                      dep != null
                          ? '${dep.title} · ${stateMeta!.label}'
                          : '前置任务 ($depId)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    avatar: stateMeta != null
                        ? CircleAvatar(
                            radius: 4,
                            backgroundColor: stateMeta.color,
                          )
                        : null,
                    onPressed: () => onOpenDependency(depId),
                    onDeleted: isReadOnly
                        ? null
                        : () => onRemoveDependency(depId),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

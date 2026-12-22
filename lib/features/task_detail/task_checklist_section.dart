import 'package:material_ui/material_ui.dart';

import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';

class TaskChecklistSection extends StatelessWidget {
  const TaskChecklistSection({
    super.key,
    required this.stepControllers,
    required this.newStepController,
    required this.deliverableController,
    required this.isReadOnly,
    required this.onChanged,
    required this.onAddStep,
    required this.onRemoveStepAt,
  });

  final List<TextEditingController> stepControllers;
  final TextEditingController newStepController;
  final TextEditingController deliverableController;
  final bool isReadOnly;
  final VoidCallback onChanged;
  final VoidCallback onAddStep;
  final ValueChanged<int> onRemoveStepAt;

  @override
  Widget build(BuildContext context) {
    return OnCueSectionCard(
      title: '执行步骤（最多 3 项）',
      headerSpacing: OnCueTokens.spaceSm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < stepControllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stepControllers[i],
                      enabled: !isReadOnly,
                      maxLength: 25,
                      decoration: InputDecoration(
                        labelText: '步骤 ${i + 1}',
                        counterText: '',
                      ),
                      onChanged: (_) => onChanged(),
                    ),
                  ),
                  if (!isReadOnly)
                    IconButton(
                      onPressed: () => onRemoveStepAt(i),
                      icon: const Icon(Icons.close, size: 16),
                    ),
                ],
              ),
            ),
          if (!isReadOnly && stepControllers.length < 3)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: newStepController,
                    maxLength: 25,
                    decoration: const InputDecoration(
                      hintText: '添加新执行步骤…',
                      counterText: '',
                    ),
                    onChanged: (_) => onChanged(),
                    onSubmitted: (_) => onAddStep(),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  key: const ValueKey('task-add-step-btn'),
                  tooltip: '添加步骤',
                  onPressed: onAddStep,
                  icon: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
          const SizedBox(height: 12),
          TextField(
            controller: deliverableController,
            enabled: !isReadOnly,
            maxLength: 500,
            decoration: const InputDecoration(labelText: '交付物'),
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}

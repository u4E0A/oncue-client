import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/text_width.dart';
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
    final l10n = context.l10n;
    return OnCueSectionCard(
      title: l10n.taskStepsSection,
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
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: stepControllers[i],
                      builder: (context, val, _) {
                        final units = visualWidth(val.text.trim());
                        final over = units > kMaxChecklistItemVisualUnits;
                        return TextField(
                          controller: stepControllers[i],
                          enabled: !isReadOnly,
                          maxLength: kMaxChecklistItemVisualUnits,
                          decoration: InputDecoration(
                            labelText: l10n.taskStepLabel(i + 1),
                            counterText: '$units/$kMaxChecklistItemVisualUnits',
                            counterStyle: over
                                ? TextStyle(
                                    color: context.oncueColors.danger,
                                    fontSize: 10,
                                  )
                                : const TextStyle(fontSize: 10),
                          ),
                          onChanged: (_) => onChanged(),
                        );
                      },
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
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: newStepController,
                    builder: (context, val, _) {
                      final units = visualWidth(val.text.trim());
                      final over = units > kMaxChecklistItemVisualUnits;
                      return TextField(
                        controller: newStepController,
                        maxLength: kMaxChecklistItemVisualUnits,
                        decoration: InputDecoration(
                          hintText: l10n.taskStepHint,
                          counterText: val.text.isEmpty
                              ? ''
                              : '$units/$kMaxChecklistItemVisualUnits',
                          counterStyle: over
                              ? TextStyle(
                                  color: context.oncueColors.danger,
                                  fontSize: 10,
                                )
                              : const TextStyle(fontSize: 10),
                        ),
                        onChanged: (_) => onChanged(),
                        onSubmitted: (_) => onAddStep(),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  key: const ValueKey('task-add-step-btn'),
                  tooltip: l10n.taskStepAddTooltip,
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
            decoration: InputDecoration(labelText: l10n.fieldDeliverable),
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}

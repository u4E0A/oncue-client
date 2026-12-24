import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../workspace/workspace_providers.dart';

import 'task_detail_providers.dart';

class TaskHandoffSection extends ConsumerStatefulWidget {
  const TaskHandoffSection({
    super.key,
    required this.task,
    required this.scopeMembers,
  });
  final TaskCard task;
  final List<ScopeMember> scopeMembers;

  @override
  ConsumerState<TaskHandoffSection> createState() => _TaskHandoffSectionState();
}

class _TaskHandoffSectionState extends ConsumerState<TaskHandoffSection>
    with AutomaticKeepAliveClientMixin {
  String? _selectedMember;
  @override
  bool get wantKeepAlive => true;
  @override
  void didUpdateWidget(TaskHandoffSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task.taskId != widget.task.taskId ||
        oldWidget.task.assigneeId != widget.task.assigneeId ||
        !widget.scopeMembers.any((m) => m.userId == _selectedMember)) {
      _selectedMember = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final task = widget.task;
    final scopeMembers = widget.scopeMembers;
    final target = _selectedMember ?? task.assigneeId;
    final showTarget = target.isNotEmpty && target != task.assigneeId;
    final radar = showTarget
        ? ref
              .watch(
                handoffRadarProvider((scopeId: task.scopeId, userId: target)),
              )
              .asData
              ?.value
        : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.taskHandoffSection,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey(
                'handoff-${task.taskId}-${task.assigneeId}-${scopeMembers.length}',
              ),
              isExpanded: true,
              initialValue: scopeMembers.any((m) => m.userId == target)
                  ? target
                  : null,
              decoration: InputDecoration(labelText: l10n.taskHandoffSelect),
              items: scopeMembers
                  .map(
                    (m) => DropdownMenuItem(
                      value: m.userId,
                      child: Text(m.displayName),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedMember = v),
            ),
            if (showTarget) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.brandSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      radar != null
                          ? (radar.suggestedSlots.isNotEmpty
                                ? l10n.taskHandoffRadarSlot(
                                    radar.activeTaskCount,
                                    formatShortDateTime(
                                      radar.suggestedSlots.first.startAt,
                                      locale: locale,
                                    ),
                                  )
                                : l10n.taskHandoffRadar(radar.activeTaskCount))
                          : l10n.taskHandoffSelected,
                      style: TextStyle(fontSize: 12, color: c.brandHover),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () => performTaskActionWithFeedback(
                          context: context,
                          ref: ref,
                          task: task,
                          action: TaskAction.handoff,
                          payload: {'to_user_id': target},
                        ),
                        child: Text(l10n.taskHandoffConfirm),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

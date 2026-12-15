import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

import 'task_detail_providers.dart';

typedef TaskScheduleDraft = ({
  TimeMode mode,
  DateTime? dueLocal,
  int durationMinutes,
});

TaskScheduleDraft scheduleForTask(TaskCard task) => (
  mode: task.timeMode,
  dueLocal: task.dueAt?.toLocal(),
  durationMinutes: task.durationMinutes,
);

class TaskScheduleSection extends ConsumerWidget {
  const TaskScheduleSection({
    super.key,
    required this.task,
    required this.draft,
    required this.isReadOnly,
    required this.onChanged,
  });
  final TaskCard task;
  final TaskScheduleDraft? draft;
  final bool isReadOnly;
  final ValueChanged<TaskScheduleDraft> onChanged;

  Future<void> _pickDueDateTime(
    BuildContext context,
    TaskScheduleDraft value,
  ) async {
    final initial =
        value.dueLocal ?? DateTime.now().add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !context.mounted) return;

    onChanged((
      mode: value.mode,
      dueLocal: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
      durationMinutes: value.durationMinutes,
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final value = draft ?? scheduleForTask(task);
    final (:mode, :dueLocal, :durationMinutes) = value;
    final preview =
        !isReadOnly &&
            draft != null &&
            mode == TimeMode.exact &&
            dueLocal != null
        ? ref
              .watch(
                taskPreviewProvider((
                  taskId: task.taskId,
                  dueAt: dueLocal,
                  durationMinutes: durationMinutes,
                )),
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
              '时间与排期影响预览',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButton<TimeMode>(
              segments: const [
                ButtonSegment(value: TimeMode.exact, label: Text('指定时间')),
                ButtonSegment(value: TimeMode.flexible, label: Text('本周弹性')),
                ButtonSegment(value: TimeMode.tbd, label: Text('待定')),
              ],
              selected: {mode},
              onSelectionChanged: isReadOnly
                  ? null
                  : (sel) => onChanged((
                      mode: sel.first,
                      dueLocal: dueLocal,
                      durationMinutes: durationMinutes,
                    )),
            ),
            if (mode == TimeMode.exact) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isReadOnly
                          ? null
                          : () => _pickDueDateTime(context, value),
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text(
                        formatShortDateTime(dueLocal),
                        style: OnCueTextStyles.monoNum(
                          const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Builder(
                    builder: (context) {
                      final durations = <int>{
                        15,
                        30,
                        45,
                        60,
                        90,
                        120,
                        180,
                        if (durationMinutes > 0) durationMinutes,
                      }.toList()..sort();
                      final safeDuration = durationMinutes > 0
                          ? durationMinutes
                          : 60;
                      return DropdownButton<int>(
                        value: safeDuration,
                        items: durations
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text('$m 分钟'),
                              ),
                            )
                            .toList(),
                        onChanged: isReadOnly
                            ? null
                            : (v) {
                                if (v == null) return;
                                onChanged((
                                  mode: mode,
                                  dueLocal: dueLocal,
                                  durationMinutes: v,
                                ));
                              },
                      );
                    },
                  ),
                ],
              ),
            ],
            if (preview != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (preview.hasHardConflict || preview.causesCascade)
                      ? c.warnSoft
                      : c.readySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  preview.hasHardConflict
                      ? '目标时段与已锁定日程冲突，无法保存'
                      : preview.causesCascade
                      ? '将带动 ${preview.downstreamImpacts.where((d) => d.requiresShift).length} 项后续任务顺延'
                      : '余量充足，无需顺延后续任务',
                  style: TextStyle(
                    fontSize: 12,
                    color: (preview.hasHardConflict || preview.causesCascade)
                        ? c.warn
                        : c.ready,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

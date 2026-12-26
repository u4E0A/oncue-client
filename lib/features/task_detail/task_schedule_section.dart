import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/ripple_impact_banner.dart';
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
    final now = DateTime.now();
    final picked = await pickLocalDateTime(
      context,
      initial: value.dueLocal ?? now.add(const Duration(hours: 1)),
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !context.mounted) return;

    onChanged((
      mode: value.mode,
      dueLocal: picked,
      durationMinutes: value.durationMinutes,
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = context.appLocale;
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
              l10n.taskScheduleSection,
              style: OnCueTextStyles.sectionTitle(c),
            ),
            const SizedBox(height: 10),
            SegmentedButton<TimeMode>(
              segments: [
                ButtonSegment(
                  value: TimeMode.exact,
                  label: Text(
                    l10n.timeModeExact,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ButtonSegment(
                  value: TimeMode.flexible,
                  label: Text(
                    l10n.timeModeFlexible,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ButtonSegment(
                  value: TimeMode.tbd,
                  label: Text(
                    l10n.timeModeTbd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
                        dueLocal == null
                            ? l10n.schedChooseStart
                            : formatShortDateTime(dueLocal, locale: locale),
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
                                child: Text(l10n.commonMinutesShort(m)),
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
            if (!isReadOnly && mode == TimeMode.exact)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.desktopQuickTime,
                    style: OnCueTextStyles.bodyMuted(c),
                  ),
                  for (final tomorrow in [false, true])
                    TextButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final base = dueLocal != null && dueLocal.isAfter(now)
                            ? dueLocal
                            : now;
                        final start = tomorrow
                            ? DateTime(now.year, now.month, now.day + 1, 10)
                            : DateTime(
                                base.year,
                                base.month,
                                base.day,
                                base.hour,
                                base.minute,
                              ).add(const Duration(hours: 1));
                        onChanged((
                          mode: mode,
                          dueLocal: start,
                          durationMinutes: durationMinutes,
                        ));
                      },
                      child: Text(
                        tomorrow ? l10n.dateTomorrowChip : l10n.desktopPlusHour,
                      ),
                    ),
                ],
              ),
            if (preview != null) ...[
              const SizedBox(height: 10),
              RippleImpactBanner(impact: preview),
            ],
          ],
        ),
      ),
    );
  }
}

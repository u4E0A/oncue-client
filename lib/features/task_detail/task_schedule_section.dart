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
  DateTime? flexWindowEndLocal,
});

TaskScheduleDraft scheduleForTask(TaskCard task) => (
  mode: task.timeMode,
  dueLocal: task.dueAt?.toLocal(),
  durationMinutes: task.durationMinutes > 0 ? task.durationMinutes : 60,
  flexWindowEndLocal: task.flexWindowEnd?.toLocal(),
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
      durationMinutes: value.durationMinutes > 0
          ? value.durationMinutes.clamp(1, kMaxTaskDurationMinutes)
          : 60,
      flexWindowEndLocal: value.flexWindowEndLocal,
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final value = draft ?? scheduleForTask(task);
    final (:mode, :dueLocal, :durationMinutes, :flexWindowEndLocal) = value;
    final safeDuration = durationMinutes > 0
        ? durationMinutes.clamp(1, kMaxTaskDurationMinutes)
        : 60;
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
                  durationMinutes: safeDuration,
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
                      durationMinutes: safeDuration,
                      flexWindowEndLocal: flexWindowEndLocal,
                    )),
            ),
            if (mode == TimeMode.flexible) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('task-flex-window-btn'),
                    onPressed: isReadOnly
                        ? null
                        : () async {
                            final now = DateTime.now();
                            final picked = await pickLocalDateTime(
                              context,
                              initial:
                                  flexWindowEndLocal ??
                                  now.add(const Duration(days: 2)),
                              firstDate: DateTime(
                                now.year,
                                now.month,
                                now.day,
                              ),
                              lastDate: now.add(const Duration(days: 365)),
                            );
                            if (picked == null || !context.mounted) return;
                            onChanged((
                              mode: mode,
                              dueLocal: dueLocal,
                              durationMinutes: safeDuration,
                              flexWindowEndLocal: picked,
                            ));
                          },
                    icon: const Icon(Icons.event_outlined, size: 15),
                    label: Text(
                      flexWindowEndLocal == null
                          ? l10n.fieldFlexWindowEnd
                          : l10n.schedFlexWindowBefore(
                              formatShortDateTime(
                                flexWindowEndLocal,
                                locale: locale,
                                l10n: l10n,
                              ),
                            ),
                      style: OnCueTextStyles.monoNum(
                        const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  if (!isReadOnly && flexWindowEndLocal != null)
                    IconButton(
                      key: const ValueKey('task-flex-window-clear'),
                      tooltip: l10n.schedFlexWindowClear,
                      onPressed: () => onChanged((
                        mode: mode,
                        dueLocal: dueLocal,
                        durationMinutes: safeDuration,
                        flexWindowEndLocal: null,
                      )),
                      icon: const Icon(Icons.close, size: 16),
                    ),
                ],
              ),
            ],
            if (mode != TimeMode.exact) ...[
              const SizedBox(height: 10),
              Builder(
                builder: (context) {
                  final durations = <int>{
                    ...kTaskDurationPresets,
                    safeDuration,
                  }.toList()..sort();
                  return Row(
                    children: [
                      Text(
                        l10n.fieldDurationMinutes,
                        style: TextStyle(fontSize: 12, color: c.inkMuted),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: safeDuration,
                        items: durations
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(formatDurationPreset(m, l10n)),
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
                                  flexWindowEndLocal: flexWindowEndLocal,
                                ));
                              },
                      ),
                    ],
                  );
                },
              ),
            ],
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
                        ...kTaskDurationPresets,
                        safeDuration,
                      }.toList()..sort();
                      return DropdownButton<int>(
                        value: safeDuration,
                        items: durations
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(formatDurationPreset(m, l10n)),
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
                                  flexWindowEndLocal: flexWindowEndLocal,
                                ));
                              },
                      );
                    },
                  ),
                ],
              ),
              if (dueLocal != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('task-end-time-btn'),
                      onPressed: isReadOnly
                          ? null
                          : () async {
                              final currentEnd = dueLocal.add(
                                Duration(minutes: safeDuration),
                              );
                              final maxEnd = dueLocal.add(
                                const Duration(minutes: kMaxTaskDurationMinutes),
                              );
                              final picked = await pickLocalDateTime(
                                context,
                                initial: currentEnd,
                                firstDate: DateTime(
                                  dueLocal.year,
                                  dueLocal.month,
                                  dueLocal.day,
                                ),
                                lastDate: DateTime(
                                  maxEnd.year,
                                  maxEnd.month,
                                  maxEnd.day,
                                ),
                              );
                              if (picked == null || !context.mounted) return;
                              final diffMin = picked
                                  .difference(dueLocal)
                                  .inMinutes;
                              if (diffMin < 1 ||
                                  diffMin > kMaxTaskDurationMinutes) {
                                showOnCueSnackBar(
                                  context,
                                  l10n.schedEndTimeRangeErr,
                                );
                                return;
                              }
                              onChanged((
                                mode: mode,
                                dueLocal: dueLocal,
                                durationMinutes: diffMin,
                                flexWindowEndLocal: flexWindowEndLocal,
                              ));
                            },
                      icon: const Icon(Icons.event_available, size: 15),
                      label: Text(
                        '${l10n.fieldEndTime} · ${formatShortDateTime(dueLocal.add(Duration(minutes: safeDuration)), locale: locale, l10n: l10n)}',
                        style: OnCueTextStyles.monoNum(
                          const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    if (taskCrossesLocalMidnight(dueLocal, safeDuration))
                      OnCueBadge(
                        label: l10n.schedOvernightTag(
                          formatClockHHMM(
                            dueLocal
                                        .add(Duration(minutes: safeDuration))
                                        .hour *
                                    60 +
                                dueLocal
                                    .add(Duration(minutes: safeDuration))
                                    .minute,
                          ),
                        ),
                        color: c.brand,
                        backgroundColor: c.brandSoft,
                        borderColor: c.brandBorder,
                        fontSize: 11,
                      ),
                  ],
                ),
              ],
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
                          durationMinutes: safeDuration,
                          flexWindowEndLocal: flexWindowEndLocal,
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

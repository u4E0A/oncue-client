import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class WeekGridView extends StatefulWidget {
  const WeekGridView({
    super.key,
    required this.tasks,
    required this.scopesById,
    required this.onOpenTask,
  });

  final List<TaskCard> tasks;
  final Map<String, Scope> scopesById;
  final void Function(String taskId) onOpenTask;

  @override
  State<WeekGridView> createState() => _WeekGridViewState();
}

class _WeekGridViewState extends State<WeekGridView> {
  int _weekOffset = 0;

  static const int _startHour = 8;
  static const int _endHour = 22;
  static const double _hourHeight = 56.0;
  static const double _timeColWidth = 52.0;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final now = DateTime.now();
    final days = getWeekDays(_weekOffset, now: now);
    final rangeLabel = '${days.first.dateLabel} – ${days.last.dateLabel}';
    final totalHours = _endHour - _startHour + 1;
    final totalHeight = totalHours * _hourHeight;
    final nowMin = now.hour * 60 + now.minute;
    final nowTop = ((nowMin - _startHour * 60) / 60.0) * _hourHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton.outlined(
              tooltip: '上一周',
              onPressed: () => setState(() => _weekOffset -= 1),
              icon: const Icon(Icons.chevron_left, size: 18),
            ),
            const SizedBox(width: 6),
            OutlinedButton(
              onPressed: () => setState(() => _weekOffset = 0),
              child: const Text('本周'),
            ),
            const SizedBox(width: 6),
            IconButton.outlined(
              tooltip: '下一周',
              onPressed: () => setState(() => _weekOffset += 1),
              icon: const Icon(Icons.chevron_right, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              rangeLabel,
              style: OnCueTextStyles.monoNum(
                TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final gridWidth = max(780.0, constraints.maxWidth - 2);
            final dayColWidth = (gridWidth - _timeColWidth) / 7.0;

            return Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.hair),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: gridWidth,
                  child: Column(
                    children: [
                      // 7-day header
                      Container(
                        decoration: BoxDecoration(
                          color: c.sidebar,
                          border: Border(bottom: BorderSide(color: c.hair)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: _timeColWidth,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 8,
                                ),
                                child: Text(
                                  '时间',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: c.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                            ...days.map((d) {
                              return Container(
                                width: dayColWidth,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: d.isToday
                                      ? c.brandSoft.withValues(alpha: 0.7)
                                      : null,
                                  border: Border(
                                    left: BorderSide(color: c.hair),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        d.shortLabel,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: d.isToday ? c.brand : c.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: d.isToday ? c.brand : null,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        d.dateLabel,
                                        style: OnCueTextStyles.monoNum(
                                          TextStyle(
                                            fontSize: 10,
                                            fontWeight: d.isToday
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: d.isToday
                                                ? Colors.white
                                                : c.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      // Scrollable time grid
                      SizedBox(
                        height: min(540.0, totalHeight),
                        child: SingleChildScrollView(
                          child: SizedBox(
                            height: totalHeight,
                            child: Row(
                              children: [
                                // Hour labels
                                Container(
                                  width: _timeColWidth,
                                  color: c.canvas,
                                  child: Stack(
                                    children: List.generate(totalHours, (i) {
                                      final h = _startHour + i;
                                      return Positioned(
                                        top: max(2.0, i * _hourHeight - 7),
                                        right: 6,
                                        child: Text(
                                          '${h.toString().padLeft(2, '0')}:00',
                                          style: OnCueTextStyles.monoNum(
                                            TextStyle(
                                              fontSize: 10,
                                              color: c.inkFaint,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                // 7 Day columns
                                ...days.map((d) {
                                  final dayTasks = widget.tasks
                                      .where(
                                        (t) =>
                                            t.dueAt != null &&
                                            t.timeMode != TimeMode.flexible &&
                                            toLocalDateKey(t.dueAt!) ==
                                                d.isoDate,
                                      )
                                      .toList();
                                  final lanes = computeDayLanes(dayTasks);

                                  return Container(
                                    width: dayColWidth,
                                    decoration: BoxDecoration(
                                      color: d.isToday
                                          ? c.brandSoft.withValues(alpha: 0.25)
                                          : c.surface,
                                      border: Border(
                                        left: BorderSide(color: c.hair),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        // Hour grid lines
                                        Column(
                                          children: List.generate(
                                            totalHours,
                                            (_) => Container(
                                              height: _hourHeight,
                                              decoration: BoxDecoration(
                                                border: Border(
                                                  bottom: BorderSide(
                                                    color: c.hair.withValues(
                                                      alpha: 0.65,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Current time needle
                                        if (d.isToday &&
                                            nowTop >= 0 &&
                                            nowTop <= totalHeight)
                                          Positioned(
                                            top: nowTop,
                                            left: 0,
                                            right: 0,
                                            child: Container(
                                              height: 1.5,
                                              color: c.brand,
                                            ),
                                          ),
                                        // Task blocks
                                        ...dayTasks.map((t) {
                                          final dt = t.dueAt!.toLocal();
                                          final startMin =
                                              dt.hour * 60 + dt.minute;
                                          final top = max(
                                            0.0,
                                            ((startMin - _startHour * 60) /
                                                        60.0) *
                                                    _hourHeight +
                                                2,
                                          );
                                          final height = max(
                                            44.0,
                                            (t.durationMinutes / 60.0) *
                                                    _hourHeight -
                                                4,
                                          );
                                          final lane =
                                              lanes[t.taskId] ??
                                              const DayLaneInfo(
                                                lane: 0,
                                                laneCount: 1,
                                              );
                                          final slotW =
                                              dayColWidth / lane.laneCount;
                                          final left = lane.lane * slotW + 2;
                                          final width = max(24.0, slotW - 4);
                                          final sc = widget.scopesById[t.scopeId];
                                          final accent = parseHexColor(
                                            sc?.accentColor,
                                            fallback: c.brand,
                                          );
                                          final meta = TaskStateMeta.of(
                                            t.state,
                                            c,
                                          );

                                          return Positioned(
                                            top: top,
                                            left: left,
                                            width: width,
                                            height: height,
                                            child: Material(
                                              color: t.state == TaskState.waiting
                                                  ? c.surfaceSubtle
                                                  : c.surface,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: InkWell(
                                                onTap: () =>
                                                    widget.onOpenTask(t.taskId),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    border: Border.all(
                                                      color: c.hairStrong,
                                                    ),
                                                  ),
                                                  clipBehavior: Clip.antiAlias,
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        width: 3,
                                                        color: accent,
                                                      ),
                                                      Expanded(
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 5,
                                                                vertical: 3,
                                                              ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Text(
                                                                t.title,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: TextStyle(
                                                                  fontSize: 11,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: c.ink,
                                                                ),
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      formatTimeRange(
                                                                        t.dueAt,
                                                                        t.durationMinutes,
                                                                        t.timeMode,
                                                                      ),
                                                                      maxLines:
                                                                          1,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                      style: OnCueTextStyles.monoNum(
                                                                        TextStyle(
                                                                          fontSize:
                                                                              9,
                                                                          color:
                                                                              c.inkMuted,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  if (t.rigidity ==
                                                                      Rigidity
                                                                          .hardLock)
                                                                    Icon(
                                                                      Icons
                                                                          .lock,
                                                                      size: 10,
                                                                      color: meta
                                                                          .color,
                                                                    ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

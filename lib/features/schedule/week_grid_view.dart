import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import 'week_grid_header.dart';
import 'week_task_block.dart';

class WeekGridView extends StatefulWidget {
  const WeekGridView({
    super.key,
    required this.tasks,
    this.members,
    required this.scopesById,
    required this.onOpenTask,
    this.isReadOnly = false,
    this.onCreateAtSlot,
    this.weekOffset,
    this.onWeekOffsetChanged,
  });

  final List<TaskCard> tasks;
  final Map<String, ScopeMember>? members;
  final Map<String, Scope> scopesById;
  final void Function(String taskId) onOpenTask;
  final bool isReadOnly;
  final void Function(DateTime slotLocal)? onCreateAtSlot;
  final int? weekOffset;
  final ValueChanged<int>? onWeekOffsetChanged;

  @override
  State<WeekGridView> createState() => _WeekGridViewState();
}

class _WeekGridViewState extends State<WeekGridView> {
  late final Timer _clock;
  int _localWeekOffset = 0;
  int _mobileSpan = 3;

  int get _activeWeekOffset => widget.weekOffset ?? _localWeekOffset;

  void _updateWeekOffset(int next) {
    final handler = widget.onWeekOffsetChanged;
    if (handler != null) {
      handler(next);
    } else {
      setState(() => _localWeekOffset = next);
    }
  }

  final _verticalCtrl = ScrollController();
  final _headerHorizCtrl = ScrollController();
  final _bodyHorizCtrl = ScrollController();
  bool _syncingHoriz = false;
  bool _didInitialScroll = false;

  static const int _defaultStartHour = 8;
  static const int _defaultEndHour = 22;
  static const double _hourHeight = 56.0;
  static const double _timeColWidth = 52.0;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
    _headerHorizCtrl.addListener(_syncFromHeader);
    _bodyHorizCtrl.addListener(_syncFromBody);
  }

  void _syncFromHeader() {
    if (_syncingHoriz || !_bodyHorizCtrl.hasClients) return;
    _syncingHoriz = true;
    _bodyHorizCtrl.jumpTo(_headerHorizCtrl.offset);
    _syncingHoriz = false;
  }

  void _syncFromBody() {
    if (_syncingHoriz || !_headerHorizCtrl.hasClients) return;
    _syncingHoriz = true;
    _headerHorizCtrl.jumpTo(_bodyHorizCtrl.offset);
    _syncingHoriz = false;
  }

  @override
  void dispose() {
    _clock.cancel();
    _headerHorizCtrl.removeListener(_syncFromHeader);
    _bodyHorizCtrl.removeListener(_syncFromBody);
    _headerHorizCtrl.dispose();
    _bodyHorizCtrl.dispose();
    _verticalCtrl.dispose();
    super.dispose();
  }

  ({int startHour, int endHour}) _computeHourRange(List<WeekDayInfo> days) {
    final visibleDates = {for (final d in days) d.isoDate};
    var minHour = _defaultStartHour;
    var maxHour = _defaultEndHour;
    for (final t in widget.tasks) {
      if (t.dueAt == null || t.timeMode == TimeMode.flexible) continue;
      final dt = t.dueAt!.toLocal();
      if (!visibleDates.contains(toLocalDateKey(dt))) continue;
      final startMin = dt.hour * 60 + dt.minute;
      final endMin = startMin + max(15, t.durationMinutes);
      minHour = min(minHour, startMin ~/ 60);
      maxHour = max(maxHour, max(0, endMin - 1) ~/ 60);
    }
    final clampedMin = max(0, minHour);
    final clampedMax = min(23, max(clampedMin, maxHour));
    return (startHour: clampedMin, endHour: clampedMax);
  }

  void _scheduleAutoScroll({
    required int startHour,
    required int nowMin,
    required double totalHeight,
    required double viewportHeight,
  }) {
    if (_didInitialScroll) return;
    _didInitialScroll = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_verticalCtrl.hasClients) return;
      final anchorMin = max(startHour * 60, nowMin - 90);
      final targetOffset = ((anchorMin - startHour * 60) / 60.0) * _hourHeight;
      final maxScroll = max(0.0, totalHeight - viewportHeight);
      if (maxScroll <= 0) return;
      _verticalCtrl.jumpTo(targetOffset.clamp(0.0, maxScroll));
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final now = DateTime.now();
    final days = getWeekDays(
      _activeWeekOffset,
      now: now,
      locale: context.appLocale,
    );
    final rangeLabel = '${days.first.dateLabel} – ${days.last.dateLabel}';
    final (:startHour, :endHour) = _computeHourRange(days);
    final totalHours = endHour - startHour + 1;
    final totalHeight = totalHours * _hourHeight;
    final nowMin = now.hour * 60 + now.minute;
    final nowTop = ((nowMin - startHour * 60) / 60.0) * _hourHeight;
    final viewportHeight = max(
      260.0,
      min(totalHeight, MediaQuery.sizeOf(context).height - 280),
    );
    _scheduleAutoScroll(
      startHour: startHour,
      nowMin: nowMin,
      totalHeight: totalHeight,
      viewportHeight: viewportHeight,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 720;
        final List<WeekDayInfo> visibleDays;
        if (!isNarrow || _mobileSpan == 7) {
          visibleDays = days;
        } else {
          final todayIdx = days.indexWhere((d) => d.isToday);
          final anchor = todayIdx >= 0 ? todayIdx : 0;
          final startIdx = anchor.clamp(0, 7 - _mobileSpan);
          visibleDays = days.sublist(startIdx, startIdx + _mobileSpan);
        }

        final availGridW = max(180.0, constraints.maxWidth - _timeColWidth - 2);
        final tasksByDay = <String, List<TaskCard>>{};
        for (final task in widget.tasks) {
          if (task.timeMode == TimeMode.flexible || task.dueAt == null) {
            continue;
          }
          (tasksByDay[toLocalDateKey(task.dueAt!)] ??= []).add(task);
        }
        final lanesByDay = {
          for (final d in visibleDays)
            d.isoDate: computeDayLanes(
              tasksByDay[d.isoDate] ?? const [],
              minVisualMinutes: (46 * 60 / _hourHeight).ceil(),
            ),
        };
        final maxLanes = lanesByDay.values
            .expand((lanes) => lanes.values)
            .fold<int>(1, (n, t) => max(n, t.laneCount));
        final minColWidth = max(
          isNarrow && _mobileSpan == 7 ? 112.0 : 0.0,
          maxLanes * 54.0,
        );
        final dayColWidth = max(minColWidth, availGridW / visibleDays.length);
        final columnsTotalWidth = dayColWidth * visibleDays.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WeekGridNavBar(
              rangeLabel: rangeLabel,
              isNarrow: isNarrow,
              mobileSpan: _mobileSpan,
              onPrevWeek: () => _updateWeekOffset(_activeWeekOffset - 1),
              onResetWeek: () => _updateWeekOffset(0),
              onNextWeek: () => _updateWeekOffset(_activeWeekOffset + 1),
              onMobileSpanChanged: (span) => setState(() => _mobileSpan = span),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(OnCueTokens.radiusLg),
                border: Border.all(color: c.hair),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  WeekGridDayHeaderRow(
                    timeColWidth: _timeColWidth,
                    columnsTotalWidth: columnsTotalWidth,
                    dayColWidth: dayColWidth,
                    visibleDays: visibleDays,
                    scrollController: _headerHorizCtrl,
                  ),
                  SizedBox(
                    height: viewportHeight,
                    child: SingleChildScrollView(
                      controller: _verticalCtrl,
                      child: SizedBox(
                        height: totalHeight,
                        child: Row(
                          children: [
                            _TimeAxisColumn(
                              width: _timeColWidth,
                              startHour: startHour,
                              totalHours: totalHours,
                              hourHeight: _hourHeight,
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                controller: _bodyHorizCtrl,
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: columnsTotalWidth,
                                  child: Row(
                                    children: visibleDays.map((d) {
                                      return _WeekDayColumn(
                                        day: d,
                                        dayTasks:
                                            tasksByDay[d.isoDate] ?? const [],
                                        lanes: lanesByDay[d.isoDate]!,
                                        dayColWidth: dayColWidth,
                                        startHour: startHour,
                                        totalHours: totalHours,
                                        totalHeight: totalHeight,
                                        hourHeight: _hourHeight,
                                        nowTop: nowTop,
                                        scopesById: widget.scopesById,
                                        members: widget.members,
                                        isReadOnly: widget.isReadOnly,
                                        onCreateAtSlot: widget.onCreateAtSlot,
                                        onOpenTask: widget.onOpenTask,
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TimeAxisColumn extends StatelessWidget {
  const _TimeAxisColumn({
    required this.width,
    required this.startHour,
    required this.totalHours,
    required this.hourHeight,
  });

  final double width;
  final int startHour;
  final int totalHours;
  final double hourHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      width: width,
      color: c.canvas,
      child: Stack(
        children: List.generate(totalHours, (i) {
          final h = startHour + i;
          return Positioned(
            top: max(2.0, i * hourHeight - 7),
            right: 6,
            child: Text(
              '${h.toString().padLeft(2, '0')}:00',
              style: OnCueTextStyles.monoNum(
                TextStyle(fontSize: 10, color: c.inkFaint),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _WeekDayColumn extends StatelessWidget {
  const _WeekDayColumn({
    required this.day,
    required this.dayTasks,
    required this.lanes,
    required this.dayColWidth,
    required this.startHour,
    required this.totalHours,
    required this.totalHeight,
    required this.hourHeight,
    required this.nowTop,
    this.members,
    required this.scopesById,
    required this.isReadOnly,
    required this.onCreateAtSlot,
    required this.onOpenTask,
  });

  final WeekDayInfo day;
  final List<TaskCard> dayTasks;
  final Map<String, DayLaneInfo> lanes;
  final double dayColWidth;
  final int startHour;
  final int totalHours;
  final double totalHeight;
  final double hourHeight;
  final double nowTop;
  final Map<String, ScopeMember>? members;
  final Map<String, Scope> scopesById;
  final bool isReadOnly;
  final void Function(DateTime slotLocal)? onCreateAtSlot;
  final void Function(String taskId) onOpenTask;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      width: dayColWidth,
      decoration: BoxDecoration(
        color: day.isToday ? c.brandSoft.withValues(alpha: 0.25) : c.surface,
        border: Border(left: BorderSide(color: c.hair)),
      ),
      child: Stack(
        children: [
          Column(
            children: List.generate(totalHours, (i) {
              final cellHour = startHour + i;
              final slotLocal = DateTime(
                day.dateObj.year,
                day.dateObj.month,
                day.dateObj.day,
                cellHour,
              );
              return InkWell(
                onTap: (!isReadOnly && onCreateAtSlot != null)
                    ? () => onCreateAtSlot!(slotLocal)
                    : null,
                child: Container(
                  height: hourHeight,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: c.hair.withValues(alpha: 0.65)),
                    ),
                  ),
                ),
              );
            }),
          ),
          if (day.isToday && nowTop >= 0 && nowTop <= totalHeight)
            Positioned(
              top: nowTop,
              left: 0,
              right: 0,
              child: Container(height: 1.5, color: c.brand),
            ),
          ...dayTasks.map((t) {
            final dt = t.dueAt!.toLocal();
            final startMin = dt.hour * 60 + dt.minute;
            final top = max(
              0.0,
              ((startMin - startHour * 60) / 60.0) * hourHeight + 2,
            );
            final height = max(
              44.0,
              (t.durationMinutes / 60.0) * hourHeight - 4,
            );
            final lane =
                lanes[t.taskId] ?? const DayLaneInfo(lane: 0, laneCount: 1);
            final slotW = dayColWidth / lane.laneCount;
            final left = lane.lane * slotW + 2;
            final width = max(1.0, slotW - 4);
            return WeekTaskBlock(
              task: t,
              owner: members == null
                  ? null
                  : taskOwnerLabel(t, members!, context.l10n),
              scope: scopesById[t.scopeId],
              top: top,
              left: left,
              width: width,
              height: height,
              onTap: () => onOpenTask(t.taskId),
            );
          }),
        ],
      ),
    );
  }
}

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
    this.isReadOnly = false,
    this.onCreateAtSlot,
  });

  final List<TaskCard> tasks;
  final Map<String, Scope> scopesById;
  final void Function(String taskId) onOpenTask;
  final bool isReadOnly;
  final void Function(DateTime slotLocal)? onCreateAtSlot;

  @override
  State<WeekGridView> createState() => _WeekGridViewState();
}

class _WeekGridViewState extends State<WeekGridView> {
  int _weekOffset = 0;
  int _mobileSpan = 3;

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
    final days = getWeekDays(_weekOffset, now: now);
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
        final minColWidth = isNarrow && _mobileSpan == 7 ? 112.0 : 0.0;
        final dayColWidth = max(minColWidth, availGridW / visibleDays.length);
        final columnsTotalWidth = dayColWidth * visibleDays.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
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
                    const SizedBox(width: 10),
                    Text(
                      rangeLabel,
                      style: OnCueTextStyles.monoNum(
                        TextStyle(fontSize: 12, color: c.inkMuted),
                      ),
                    ),
                  ],
                ),
                if (isNarrow)
                  SegmentedButton<int>(
                    key: const ValueKey('week-mobile-span-switcher'),
                    segments: const [
                      ButtonSegment(value: 1, label: Text('1日')),
                      ButtonSegment(value: 3, label: Text('3日')),
                      ButtonSegment(value: 7, label: Text('7日')),
                    ],
                    selected: {_mobileSpan},
                    onSelectionChanged: (sel) =>
                        setState(() => _mobileSpan = sel.first),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.hair),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Header row with sticky top-left "时间" corner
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
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _headerHorizCtrl,
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: columnsTotalWidth,
                              child: Row(
                                children: visibleDays.map((d) {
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
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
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
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Body with sticky time column + synchronized horizontal day grid
                  SizedBox(
                    height: viewportHeight,
                    child: SingleChildScrollView(
                      controller: _verticalCtrl,
                      child: SizedBox(
                        height: totalHeight,
                        child: Row(
                          children: [
                            Container(
                              width: _timeColWidth,
                              color: c.canvas,
                              child: Stack(
                                children: List.generate(totalHours, (i) {
                                  final h = startHour + i;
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
                            Expanded(
                              child: SingleChildScrollView(
                                controller: _bodyHorizCtrl,
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: columnsTotalWidth,
                                  child: Row(
                                    children: visibleDays.map((d) {
                                      final dayTasks = widget.tasks
                                          .where(
                                            (t) =>
                                                t.dueAt != null &&
                                                t.timeMode !=
                                                    TimeMode.flexible &&
                                                toLocalDateKey(t.dueAt!) ==
                                                    d.isoDate,
                                          )
                                          .toList();
                                      final lanes = computeDayLanes(dayTasks);

                                      return Container(
                                        width: dayColWidth,
                                        decoration: BoxDecoration(
                                          color: d.isToday
                                              ? c.brandSoft.withValues(
                                                  alpha: 0.25,
                                                )
                                              : c.surface,
                                          border: Border(
                                            left: BorderSide(color: c.hair),
                                          ),
                                        ),
                                        child: Stack(
                                          children: [
                                            Column(
                                              children: List.generate(
                                                totalHours,
                                                (i) {
                                                  final cellHour =
                                                      startHour + i;
                                                  final slotLocal = DateTime(
                                                    d.dateObj.year,
                                                    d.dateObj.month,
                                                    d.dateObj.day,
                                                    cellHour,
                                                  );
                                                  return InkWell(
                                                    onTap:
                                                        (!widget.isReadOnly &&
                                                            widget.onCreateAtSlot !=
                                                                null)
                                                        ? () => widget
                                                              .onCreateAtSlot!(
                                                            slotLocal,
                                                          )
                                                        : null,
                                                    child: Container(
                                                      height: _hourHeight,
                                                      decoration: BoxDecoration(
                                                        border: Border(
                                                          bottom: BorderSide(
                                                            color: c.hair
                                                                .withValues(
                                                                  alpha: 0.65,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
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
                                            ...dayTasks.map((t) {
                                              final dt = t.dueAt!.toLocal();
                                              final startMin =
                                                  dt.hour * 60 + dt.minute;
                                              final top = max(
                                                0.0,
                                                ((startMin - startHour * 60) /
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
                                              final left =
                                                  lane.lane * slotW + 2;
                                              final width = max(
                                                24.0,
                                                slotW - 4,
                                              );
                                              final sc =
                                                  widget.scopesById[t.scopeId];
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
                                                  color:
                                                      t.state ==
                                                          TaskState.waiting
                                                      ? c.surfaceSubtle
                                                      : c.surface,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: InkWell(
                                                    onTap: () =>
                                                        widget.onOpenTask(
                                                          t.taskId,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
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
                                                      clipBehavior:
                                                          Clip.antiAlias,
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
                                                                    horizontal:
                                                                        5,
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
                                                                      fontSize:
                                                                          11,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color:
                                                                          c.ink,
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
                                                                              TextOverflow.ellipsis,
                                                                          style: OnCueTextStyles.monoNum(
                                                                            TextStyle(
                                                                              fontSize: 9,
                                                                              color: c.inkMuted,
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
                                                                          size:
                                                                              10,
                                                                          color:
                                                                              meta.color,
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

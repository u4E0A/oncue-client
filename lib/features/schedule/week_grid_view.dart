import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import 'schedule_people.dart';
import 'week_drag.dart';
import 'week_grid_header.dart';
import 'week_task_block.dart';

typedef _Preview = ({TaskCard task, DateTime start, int duration, int day});

class WeekGridView extends StatefulWidget {
  const WeekGridView({
    super.key,
    required this.tasks,
    this.membersByScope = const {},
    this.currentUserId = '',
    this.showAssignee = false,
    required this.scopesById,
    required this.onOpenTask,
    this.isReadOnly = false,
    this.onCreateAtSlot,
    this.weekOffset,
    this.onReschedule,
    this.onPreview,
    this.inFlight = const {},
    this.onWeekOffsetChanged,
  });

  final List<TaskCard> tasks;
  final Map<String, Map<String, ScopeMember>> membersByScope;
  final String currentUserId;
  final bool showAssignee;
  final Map<String, Scope> scopesById;
  final void Function(String taskId) onOpenTask;
  final bool isReadOnly;
  final void Function(DateTime slotLocal)? onCreateAtSlot;
  final int? weekOffset;
  final Future<RippleImpact?> Function(TaskCard, DateTime, int)? onPreview;
  final Future<void> Function(TaskCard, DateTime, int)? onReschedule;
  final Set<String> inFlight;
  final ValueChanged<int>? onWeekOffsetChanged;

  @override
  State<WeekGridView> createState() => _WeekGridViewState();
}

class _WeekGridViewState extends State<WeekGridView> {
  late final Timer _clock;
  int _localWeekOffset = 0;
  int _mobileSpan = 3;
  int? _selectedDay;
  _Preview? _preview;
  Timer? _debounce;
  RippleImpact? _impact;
  int _revision = 0;
  int? _lastStartHour;

  bool _movable(TaskCard t) =>
      widget.onReschedule != null &&
      !widget.isReadOnly &&
      widget.currentUserId.isNotEmpty &&
      !widget.inFlight.contains(t.taskId) &&
      t.timeMode == TimeMode.exact &&
      t.dueAt != null &&
      t.state != TaskState.done &&
      t.state != TaskState.cancelledNotice &&
      (t.assigneeId == widget.currentUserId ||
          t.scopeId == 'personal/${widget.currentUserId}');

  @override
  void didUpdateWidget(WeekGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final active = _preview;
    if (active != null &&
        (widget.weekOffset != oldWidget.weekOffset ||
            !_movable(active.task) ||
            !widget.tasks.contains(active.task))) {
      _clearDrag();
    }
  }

  void _clearDrag() {
    _debounce?.cancel();
    ++_revision;
    _preview = null;
    _impact = null;
  }

  void _endDrag(bool commit) {
    final p = _preview;
    if (p == null) return;
    setState(_clearDrag);
    if (commit && _movable(p.task) && widget.tasks.contains(p.task)) {
      unawaited(widget.onReschedule!(p.task, p.start, p.duration));
    }
  }

  void _drag(_Preview? next) {
    if (next == _preview) return;
    setState(() {
      _clearDrag();
      _preview = next;
    });
    if (next == null || widget.onPreview == null) return;
    final revision = _revision;
    _debounce = Timer(const Duration(milliseconds: 200), () async {
      try {
        final result = await widget.onPreview?.call(
          next.task,
          next.start,
          next.duration,
        );
        if (mounted && revision == _revision) setState(() => _impact = result);
      } catch (_) {
        // The final drop performs a fresh mandatory preview and reports errors.
      }
    });
  }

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
    _clearDrag();
    _clock.cancel();
    _headerHorizCtrl.removeListener(_syncFromHeader);
    _bodyHorizCtrl.removeListener(_syncFromBody);
    _headerHorizCtrl.dispose();
    _bodyHorizCtrl.dispose();
    _verticalCtrl.dispose();
    super.dispose();
  }

  ({int startHour, int endHour}) _computeHourRange(
    Map<String, List<DayTimeSegment<TaskCard>>> segmentsByDay, {
    List<DayTimeSegment<TaskCard>> previewSegments = const [],
    List<DayTimeSegment<TaskCard>> rippleSegments = const [],
  }) {
    var minHour = _defaultStartHour;
    var maxHour = _defaultEndHour;
    for (final daySegments in segmentsByDay.values) {
      for (final seg in daySegments) {
        minHour = min(minHour, seg.startMin ~/ 60);
        maxHour = max(maxHour, max(0, seg.endMin - 1) ~/ 60);
      }
    }
    for (final seg in previewSegments) {
      minHour = min(minHour, seg.startMin ~/ 60);
      maxHour = max(maxHour, max(0, seg.endMin - 1) ~/ 60);
    }
    for (final seg in rippleSegments) {
      minHour = min(minHour, seg.startMin ~/ 60);
      maxHour = max(maxHour, max(0, seg.endMin - 1) ~/ 60);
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
    final allWeekDateKeys = {for (final d in days) d.isoDate};
    final segmentsByDay = projectTasksToWeekSegments(
      widget.tasks,
      allWeekDateKeys,
    );
    final p = _preview;
    final previewSegments = p == null
        ? const <DayTimeSegment<TaskCard>>[]
        : projectIntervalToDaySegments<TaskCard>(
            id: p.task.taskId,
            item: p.task,
            startLocal: p.start,
            endLocal: p.start.add(Duration(minutes: p.duration)),
          ).where((s) => allWeekDateKeys.contains(s.dayKey)).toList();
    final rippleSegments = <DayTimeSegment<TaskCard>>[];
    final tasksById = {for (final t in widget.tasks) t.taskId: t};
    if (_impact != null) {
      for (final imp in _impact!.downstreamImpacts) {
        final proj = imp.projectedDueAt;
        if (!imp.requiresShift || proj == null) continue;
        final target = tasksById[imp.taskId];
        if (target == null) continue;
        final projLocal = proj.toLocal();
        rippleSegments.addAll(
          projectIntervalToDaySegments<TaskCard>(
            id: 'ripple:${target.taskId}',
            item: target,
            startLocal: projLocal,
            endLocal: projLocal.add(
              Duration(minutes: max(15, target.durationMinutes)),
            ),
          ).where((s) => allWeekDateKeys.contains(s.dayKey)),
        );
      }
    }
    final (:startHour, :endHour) = _computeHourRange(
      segmentsByDay,
      previewSegments: previewSegments,
      rippleSegments: rippleSegments,
    );
    if (_lastStartHour != null && _lastStartHour != startHour) {
      final deltaPx = (_lastStartHour! - startHour) * _hourHeight;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_verticalCtrl.hasClients || deltaPx == 0) return;
        final next = (_verticalCtrl.offset + deltaPx).clamp(
          0.0,
          _verticalCtrl.position.maxScrollExtent,
        );
        _verticalCtrl.jumpTo(next);
      });
    }
    _lastStartHour = startHour;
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
          final anchor = _selectedDay ?? (todayIdx >= 0 ? todayIdx : 0);
          final startIdx = anchor.clamp(0, 7 - _mobileSpan);
          visibleDays = days.sublist(startIdx, startIdx + _mobileSpan);
        }

        final availGridW = max(180.0, constraints.maxWidth - _timeColWidth - 2);
        final lanesByDay = {
          for (final d in visibleDays)
            d.isoDate: computeSegmentLanes(
              segmentsByDay[d.isoDate] ?? const [],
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
        final color = _impact?.hasHardConflict == true
            ? c.danger
            : _impact?.causesCascade == true ||
                  _impact?.hasNegotiableConflict == true
            ? c.warn
            : c.brand;
        final l = context.l10n;
        final hasHandle = visibleDays.any(
          (d) => (segmentsByDay[d.isoDate] ?? const []).any(
            (seg) => _movable(seg.item),
          ),
        );
        Widget draggable(DayTimeSegment<TaskCard> seg, Widget child) {
          final task = seg.item;
          if (!_movable(task)) return child;
          return WeekDragHandle(
            canMove: !seg.continuesBefore,
            canResize: !seg.continuesAfter,
            onEnd: _endDrag,
            onUpdate: (offset, resize) {
              final old = task.dueAt!.toLocal();
              final index = visibleDays.indexWhere(
                (d) => d.isoDate == toLocalDateKey(old),
              );
              final delta = (offset.dy * 4 / _hourHeight).round() * 15;
              if (resize) {
                if (delta == 0) {
                  _drag(null);
                  return;
                }
                final duration = (task.durationMinutes + delta).clamp(
                  15,
                  kMaxTaskDurationMinutes,
                );
                _drag(
                  duration == task.durationMinutes
                      ? null
                      : (
                          task: task,
                          start: old,
                          duration: duration,
                          day: index >= 0 ? index : 0,
                        ),
                );
                return;
              }
              if (index < 0) return;
              final day = (index + (offset.dx / dayColWidth).round()).clamp(
                0,
                visibleDays.length - 1,
              );
              if (day == index && delta == 0) {
                _drag(null);
                return;
              }
              final date = visibleDays[day].dateObj;
              final minutes = (old.hour * 60 + old.minute + delta).clamp(
                0,
                23 * 60 + 45,
              );
              final start = DateTime(
                date.year,
                date.month,
                date.day,
                0,
                minutes.toInt(),
              );
              _drag(
                start == old
                    ? null
                    : (
                        task: task,
                        start: start,
                        duration: task.durationMinutes,
                        day: day,
                      ),
              );
            },
            child: child,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WeekGridNavBar(
              weekOffset: _activeWeekOffset,
              rangeLabel: rangeLabel,
              isNarrow: isNarrow,
              mobileSpan: _mobileSpan,
              onPrevWeek: () => _updateWeekOffset(_activeWeekOffset - 1),
              onResetWeek: () {
                setState(() => _selectedDay = null);
                _updateWeekOffset(0);
              },
              onNextWeek: () => _updateWeekOffset(_activeWeekOffset + 1),
              onMobileSpanChanged: (span) => setState(() => _mobileSpan = span),
            ),
            if (isNarrow && _mobileSpan < 7)
              Row(
                children: [
                  for (final (i, day) in days.indexed)
                    Expanded(
                      child: TextButton(
                        key: ValueKey('week-day-$i'),
                        onPressed: () => setState(() => _selectedDay = i),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: visibleDays.contains(day)
                              ? c.brandSoft
                              : null,
                          foregroundColor:
                              day.isToday || visibleDays.contains(day)
                              ? c.brand
                              : c.inkMuted,
                        ),
                        child: Text(day.dateObj.day.toString()),
                      ),
                    ),
                ],
              ),
            if (hasHandle)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  p == null
                      ? (OnCueTextStyles.isDesktop
                            ? l.weekMoveHint
                            : l.weekTouchHint)
                      : [
                          formatShortDateTime(
                            p.start,
                            locale: context.appLocale,
                            l10n: l,
                          ),
                          l.commonMinutesShort(p.duration),
                          if (_impact?.hasHardConflict == true)
                            l.negImpactHardConflict
                          else if (_impact?.causesCascade == true)
                            l.rippleCascade(
                              _impact!.downstreamImpacts
                                  .where((d) => d.requiresShift)
                                  .length,
                            )
                          else if (_impact?.hasNegotiableConflict == true)
                            l.rippleNegotiable,
                        ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: p == null ? c.inkMuted : color,
                  ),
                ),
              ),
            const SizedBox(height: 8),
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
                                  child: Stack(
                                    children: [
                                      Row(
                                        children: visibleDays.map((d) {
                                          return _WeekDayColumn(
                                            day: d,
                                            draggable: draggable,
                                            daySegments:
                                                segmentsByDay[d.isoDate] ??
                                                const [],
                                            lanes: lanesByDay[d.isoDate]!,
                                            dayColWidth: dayColWidth,
                                            startHour: startHour,
                                            totalHours: totalHours,
                                            totalHeight: totalHeight,
                                            hourHeight: _hourHeight,
                                            nowTop: nowTop,
                                            scopesById: widget.scopesById,
                                            membersByScope:
                                                widget.membersByScope,
                                            currentUserId: widget.currentUserId,
                                            showAssignee: widget.showAssignee,
                                            isReadOnly: widget.isReadOnly,
                                            onCreateAtSlot:
                                                widget.onCreateAtSlot,
                                            onOpenTask: widget.onOpenTask,
                                          );
                                        }).toList(),
                                      ),
                                      for (final rSeg in rippleSegments)
                                        Builder(
                                          builder: (_) {
                                            final colIdx = visibleDays
                                                .indexWhere(
                                                  (d) =>
                                                      d.isoDate == rSeg.dayKey,
                                                );
                                            if (colIdx < 0) {
                                              return const SizedBox.shrink();
                                            }
                                            final rawTop = max(
                                              0.0,
                                              ((rSeg.startMin -
                                                          startHour * 60) /
                                                      60.0) *
                                                  _hourHeight,
                                            );
                                            final segDur = max(
                                              15,
                                              rSeg.endMin - rSeg.startMin,
                                            );
                                            final heightPx = min(
                                              max(24.0, totalHeight - 2),
                                              max(
                                                segDur < 45 ? 24.0 : 30.0,
                                                segDur * _hourHeight / 60.0,
                                              ),
                                            );
                                            final topPx = min(
                                              rawTop,
                                              max(
                                                0.0,
                                                totalHeight - heightPx - 2,
                                              ),
                                            );
                                            return Positioned(
                                              top: topPx,
                                              left: colIdx * dayColWidth + 2,
                                              width: dayColWidth - 4,
                                              height: heightPx,
                                              child: IgnorePointer(
                                                child: CustomPaint(
                                                  foregroundPainter:
                                                      DashedSplitBorderPainter(
                                                        color: c.warn,
                                                        dashedTop: true,
                                                        dashedBottom: true,
                                                      ),
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 4,
                                                          vertical: 2,
                                                        ),
                                                    color: c.warnSoft
                                                        .withValues(alpha: 0.9),
                                                    child: Text(
                                                      '→ ${rSeg.item.title}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color: c.warn,
                                                        fontWeight:
                                                            OnCueTextStyles
                                                                .emphasisWeight,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      if (p != null) ...[
                                        if (previewSegments.every(
                                          (seg) => !visibleDays.any(
                                            (d) => d.isoDate == seg.dayKey,
                                          ),
                                        ))
                                          Positioned(
                                            top: 2,
                                            left: 2,
                                            width: max(40.0, dayColWidth - 4),
                                            height: 24,
                                            child: IgnorePointer(
                                              child: Container(
                                                key: const ValueKey(
                                                  'week-preview',
                                                ),
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: color.withValues(
                                                    alpha: 0.2,
                                                  ),
                                                  border: Border.all(
                                                    color: color,
                                                    width: 1.5,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  formatClockRangeFromMinutes(
                                                    p.start.hour * 60 +
                                                        p.start.minute,
                                                    p.duration,
                                                    locale: context.appLocale,
                                                    l10n: l,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: color,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        for (final seg in previewSegments)
                                          Builder(
                                            builder: (_) {
                                              final colIdx = visibleDays
                                                  .indexWhere(
                                                    (d) =>
                                                        d.isoDate == seg.dayKey,
                                                  );
                                              if (colIdx < 0) {
                                                return const SizedBox.shrink();
                                              }
                                              final rawTop = max(
                                                0.0,
                                                ((seg.startMin -
                                                            startHour * 60) /
                                                        60.0) *
                                                    _hourHeight,
                                              );
                                              final segDur = max(
                                                15,
                                                seg.endMin - seg.startMin,
                                              );
                                              final heightPx = min(
                                                max(24.0, totalHeight - 2),
                                                max(
                                                  segDur < 45 ? 24.0 : 30.0,
                                                  segDur * _hourHeight / 60.0,
                                                ),
                                              );
                                              final topPx = min(
                                                rawTop,
                                                max(
                                                  0.0,
                                                  totalHeight - heightPx - 2,
                                                ),
                                              );
                                              const r = Radius.circular(6);
                                              return Positioned(
                                                top: topPx,
                                                left: colIdx * dayColWidth + 1,
                                                width: dayColWidth - 2,
                                                height: heightPx,
                                                child: IgnorePointer(
                                                  child: CustomPaint(
                                                    foregroundPainter:
                                                        (seg.continuesBefore ||
                                                            seg.continuesAfter)
                                                        ? DashedSplitBorderPainter(
                                                            color: color,
                                                            dashedTop: seg
                                                                .continuesBefore,
                                                            dashedBottom: seg
                                                                .continuesAfter,
                                                            strokeWidth: 1.5,
                                                          )
                                                        : null,
                                                    child: Container(
                                                      key: ValueKey(
                                                        seg.continuesBefore
                                                            ? 'week-preview-continuation-${seg.dayKey}'
                                                            : 'week-preview',
                                                      ),
                                                      alignment:
                                                          Alignment.topCenter,
                                                      decoration: BoxDecoration(
                                                        color: color.withValues(
                                                          alpha: 0.2,
                                                        ),
                                                        border: Border(
                                                          left: BorderSide(
                                                            color: color,
                                                            width: 1.5,
                                                          ),
                                                          right: BorderSide(
                                                            color: color,
                                                            width: 1.5,
                                                          ),
                                                          top: seg
                                                                  .continuesBefore
                                                              ? BorderSide.none
                                                              : BorderSide(
                                                                  color: color,
                                                                  width: 1.5,
                                                                ),
                                                          bottom: seg
                                                                  .continuesAfter
                                                              ? BorderSide.none
                                                              : BorderSide(
                                                                  color: color,
                                                                  width: 1.5,
                                                                ),
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.vertical(
                                                              top:
                                                                  seg.continuesBefore
                                                                  ? Radius.zero
                                                                  : r,
                                                              bottom:
                                                                  seg.continuesAfter
                                                                  ? Radius.zero
                                                                  : r,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        seg.continuesBefore
                                                            ? '↳ ${l.weekContinuedFromPrev} · 00:00–${formatClockHHMM(seg.endMin)}'
                                                            : formatClockRangeFromMinutes(
                                                                p.start.hour *
                                                                        60 +
                                                                    p
                                                                        .start
                                                                        .minute,
                                                                p.duration,
                                                                locale: context
                                                                    .appLocale,
                                                                l10n: l,
                                                              ),
                                                        style: TextStyle(
                                                          backgroundColor:
                                                              c.surface,
                                                          fontSize: 11,
                                                          color: color,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                      ],
                                    ],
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
    required this.daySegments,
    required this.draggable,
    required this.lanes,
    required this.dayColWidth,
    required this.startHour,
    required this.totalHours,
    required this.totalHeight,
    required this.hourHeight,
    required this.nowTop,
    required this.membersByScope,
    required this.currentUserId,
    required this.showAssignee,
    required this.scopesById,
    required this.isReadOnly,
    required this.onCreateAtSlot,
    required this.onOpenTask,
  });

  final WeekDayInfo day;
  final Widget Function(DayTimeSegment<TaskCard> seg, Widget child) draggable;
  final List<DayTimeSegment<TaskCard>> daySegments;
  final Map<String, DayLaneInfo> lanes;
  final double dayColWidth;
  final int startHour;
  final int totalHours;
  final double totalHeight;
  final double hourHeight;
  final double nowTop;
  final Map<String, Map<String, ScopeMember>> membersByScope;
  final String currentUserId;
  final bool showAssignee;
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
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (!isReadOnly && onCreateAtSlot != null)
                    ? (d) => onCreateAtSlot!(
                        slotLocal.add(
                          Duration(
                            minutes:
                                15 *
                                (d.localPosition.dy * 4 / hourHeight)
                                    .floor()
                                    .clamp(0, 3),
                          ),
                        ),
                      )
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
          ...daySegments.map((seg) {
            final t = seg.item;
            final rawTop = max(
              0.0,
              ((seg.startMin - startHour * 60) / 60.0) * hourHeight + 2,
            );
            final segMinutes = max(15, seg.endMin - seg.startMin);
            final height = min(
              max(24.0, totalHeight - 2),
              max(
                segMinutes < 45 ? 24.0 : 44.0,
                (segMinutes / 60.0) * hourHeight - 4,
              ),
            );
            final top = min(rawTop, max(0.0, totalHeight - height - 2));
            final lane =
                lanes[seg.segmentKey] ?? const DayLaneInfo(lane: 0, laneCount: 1);
            final slotW = dayColWidth / lane.laneCount;
            final left = lane.lane * slotW + 2;
            final width = max(1.0, slotW - 4);
            return WeekTaskBlock(
              key: ValueKey((seg.segmentKey, t.version)),
              dragWrapper: (child) => draggable(seg, child),
              task: t,
              segment: seg,
              owner: schedulePeopleLabel(
                t,
                membersByScope[t.scopeId] ?? const {},
                context.l10n,
                currentUserId: currentUserId,
                showAssignee: showAssignee,
              ),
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

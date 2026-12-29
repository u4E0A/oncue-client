import 'dart:math';
import 'dart:ui';

import 'package:intl/intl.dart';

import '../../l10n/generated/app_localizations.dart';
import '../l10n/app_locale.dart';
import '../models/models.dart';

const List<String> kIanaTimezoneOptions = [
  'Asia/Shanghai',
  'Asia/Hong_Kong',
  'Asia/Taipei',
  'Asia/Singapore',
  'Asia/Tokyo',
  'UTC',
  'Europe/London',
  'Europe/Berlin',
  'America/New_York',
  'America/Los_Angeles',
];

String _weekdayShort(DateTime dt, Locale locale) {
  final tag = toIntlLocale(locale);
  return DateFormat.E(tag).format(dt);
}

String _monthDay(DateTime dt, Locale locale) {
  final tag = toIntlLocale(locale);
  return DateFormat.MMMd(tag).format(dt);
}

String _numericMonthDay(DateTime dt, Locale locale) {
  final tag = toIntlLocale(locale);
  return DateFormat('MM/dd', tag).format(dt);
}

class WeekDayInfo {
  const WeekDayInfo({
    required this.isoDate,
    required this.shortLabel,
    required this.dateLabel,
    required this.fullLabel,
    required this.isToday,
    required this.dateObj,
  });

  final String isoDate;
  final String shortLabel;
  final String dateLabel;
  final String fullLabel;
  final bool isToday;
  final DateTime dateObj;
}

String toLocalDateKey(DateTime dt) {
  final local = dt.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime getMondayOfWeek(DateTime ref, int weekOffset) {
  final local = ref.toLocal();
  final base = DateTime(local.year, local.month, local.day);
  final diffToMon = 1 - base.weekday;
  return DateTime(base.year, base.month, base.day + diffToMon + weekOffset * 7);
}

List<WeekDayInfo> getWeekDays(
  int weekOffset, {
  DateTime? now,
  Locale locale = const Locale('en'),
}) {
  final current = (now ?? DateTime.now()).toLocal();
  final todayKey = toLocalDateKey(current);
  final monday = getMondayOfWeek(current, weekOffset);
  return List.generate(7, (i) {
    final d = DateTime(monday.year, monday.month, monday.day + i);
    final isoDate = toLocalDateKey(d);
    final shortLabel = _weekdayShort(d, locale);
    final dateLabel = _numericMonthDay(d, locale);
    final fullLabel = '$shortLabel · ${_monthDay(d, locale)}';
    return WeekDayInfo(
      isoDate: isoDate,
      shortLabel: shortLabel,
      dateLabel: dateLabel,
      fullLabel: fullLabel,
      isToday: isoDate == todayKey,
      dateObj: d,
    );
  });
}

class DayHeading {
  const DayHeading({required this.title, required this.isToday});

  final String title;
  final bool isToday;
}

DayHeading formatDayHeading(
  String isoDateKey, {
  DateTime? now,
  Locale locale = const Locale('en'),
  AppLocalizations? l10n,
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  if (isoDateKey == 'TBD') {
    return DayHeading(title: tr.dateTbdFull, isToday: false);
  }
  final cur = (now ?? DateTime.now()).toLocal();
  final todayKey = toLocalDateKey(cur);
  final tomorrowKey = toLocalDateKey(
    DateTime(cur.year, cur.month, cur.day + 1),
  );
  final parts = isoDateKey.split('-').map(int.parse).toList();
  final dateObj = DateTime(parts[0], parts[1], parts[2]);
  final wd = _weekdayShort(dateObj, locale);
  final md = _monthDay(dateObj, locale);
  if (isoDateKey == todayKey) {
    return DayHeading(title: '${tr.dateToday} · $wd · $md', isToday: true);
  }
  if (isoDateKey == tomorrowKey) {
    return DayHeading(title: '${tr.dateTomorrow} · $wd · $md', isToday: false);
  }
  return DayHeading(title: '$wd · $md', isToday: false);
}

const int kMaxTaskDurationMinutes = 24 * 60;

const List<int> kTaskDurationPresets = <int>[
  15,
  30,
  45,
  60,
  90,
  120,
  180,
  240,
  360,
  480,
  720,
];

DateTime nextLocalMidnight(DateTime d) {
  final local = d.toLocal();
  return DateTime(local.year, local.month, local.day + 1);
}

bool taskCrossesLocalMidnight(DateTime? dueAt, int durationMin) {
  if (dueAt == null || durationMin <= 0) return false;
  final start = dueAt.toLocal();
  final end = start.add(Duration(minutes: durationMin));
  return end.isAfter(nextLocalMidnight(start));
}

String formatClockHHMM(int minutesOfDay) {
  final clamped = minutesOfDay.clamp(0, 1440);
  if (clamped == 1440) return '24:00';
  final hh = (clamped ~/ 60).toString().padLeft(2, '0');
  final mm = (clamped % 60).toString().padLeft(2, '0');
  return '$hh:$mm';
}

String formatClockRangeFromMinutes(
  int startMin,
  int durationMin, {
  Locale locale = const Locale('en'),
  AppLocalizations? l10n,
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  final safeStart = max(0, startMin);
  final safeDur = max(1, durationMin);
  final endTotal = safeStart + safeDur;
  final sh = formatClockHHMM(safeStart % 1440);
  if (endTotal == 1440) return '$sh–24:00';
  if (endTotal > 1440) {
    return '$sh–${tr.dateNextDayShort} ${formatClockHHMM(endTotal % 1440)}';
  }
  return '$sh–${formatClockHHMM(endTotal)}';
}

String formatDurationPreset(int minutes, AppLocalizations l10n) {
  if (minutes >= 60 && minutes % 60 == 0) {
    final hours = minutes ~/ 60;
    return l10n.localeName.toLowerCase().startsWith('zh')
        ? '$hours 小时'
        : '${hours}h';
  }
  if (minutes > 60 && minutes % 30 == 0) {
    final hours = minutes / 60.0;
    final label = hours == hours.roundToDouble()
        ? hours.toInt().toString()
        : hours.toStringAsFixed(1);
    return l10n.localeName.toLowerCase().startsWith('zh')
        ? '$label 小时'
        : '${label}h';
  }
  return l10n.commonMinutesShort(minutes);
}

String formatTimeRange(
  DateTime? dueAt,
  int durationMin,
  TimeMode timeMode, {
  Locale locale = const Locale('en'),
  AppLocalizations? l10n,
  bool showShortRanges = false,
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  if (timeMode == TimeMode.flexible) return tr.dateFlexible;
  if (dueAt == null || timeMode == TimeMode.tbd) return tr.dateTbd;
  final start = dueAt.toLocal();
  final sh = start.hour.toString().padLeft(2, '0');
  final sm = start.minute.toString().padLeft(2, '0');
  final end = start.add(Duration(minutes: max(0, durationMin)));
  final nextMidnight = nextLocalMidnight(start);
  if (end.isAtSameMomentAs(nextMidnight)) {
    return '$sh:$sm–24:00';
  }
  final eh = end.hour.toString().padLeft(2, '0');
  final em = end.minute.toString().padLeft(2, '0');
  if (end.isAfter(nextMidnight)) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final dayDiff = (endDay.difference(startDay).inHours / 24).round();
    if (dayDiff >= 2) {
      final zh = tr.localeName.toLowerCase().startsWith('zh');
      return '$sh:$sm–+$dayDiff${zh ? '天' : 'd'} $eh:$em';
    }
    return '$sh:$sm–${tr.dateNextDayShort} $eh:$em';
  }
  if (durationMin == 60 ||
      durationMin <= 0 ||
      (!showShortRanges && durationMin < 60)) {
    return '$sh:$sm';
  }
  return '$sh:$sm–$eh:$em';
}

String formatShortDateTime(
  DateTime? dt, {
  Locale locale = const Locale('en'),
  AppLocalizations? l10n,
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  if (dt == null) return tr.dateTbd;
  final d = dt.toLocal();
  final wd = _weekdayShort(d, locale);
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  final md = locale.languageCode.toLowerCase() == 'zh'
      ? '${d.month}/${d.day}'
      : DateFormat('MMM d', toIntlLocale(locale)).format(d);
  return '$md $wd $hh:$mm';
}

String formatMinutesOfDay(int minutes) {
  final clamped = minutes.clamp(0, 1439);
  final hh = (clamped ~/ 60).toString().padLeft(2, '0');
  final mm = (clamped % 60).toString().padLeft(2, '0');
  return '$hh:$mm';
}

String formatTodayStamp({
  DateTime? now,
  Locale locale = const Locale('en'),
  AppLocalizations? l10n,
}) {
  final d = (now ?? DateTime.now()).toLocal();
  return '${_numericMonthDay(d, locale)} ${_weekdayShort(d, locale)}';
}

class DayTaskGroup {
  const DayTaskGroup({required this.dayKey, required this.items});

  final String dayKey;
  final List<TaskCard> items;
}

List<DayTaskGroup> groupTasksByDay(List<TaskCard> tasks) {
  final sorted = [...tasks]
    ..sort((a, b) {
      final ta = a.dueAt?.millisecondsSinceEpoch ?? 0x7fffffffffffffff;
      final tb = b.dueAt?.millisecondsSinceEpoch ?? 0x7fffffffffffffff;
      return ta.compareTo(tb);
    });

  final groups = <String, List<TaskCard>>{};
  for (final t in sorted) {
    final key = (t.dueAt != null && t.timeMode != TimeMode.tbd)
        ? toLocalDateKey(t.dueAt!)
        : 'TBD';
    (groups[key] ??= []).add(t);
  }
  return groups.entries
      .map((e) => DayTaskGroup(dayKey: e.key, items: e.value))
      .toList();
}

class DayLaneInfo {
  const DayLaneInfo({required this.lane, required this.laneCount});

  final int lane;
  final int laneCount;
}

class DayTimeSegment<T> {
  const DayTimeSegment({
    required this.segmentKey,
    required this.itemId,
    required this.dayKey,
    required this.startMin,
    required this.endMin,
    required this.continuesBefore,
    required this.continuesAfter,
    required this.item,
  });

  final String segmentKey;
  final String itemId;
  final String dayKey;
  final int startMin;
  final int endMin;
  final bool continuesBefore;
  final bool continuesAfter;
  final T item;
}

List<DayTimeSegment<T>> projectIntervalToDaySegments<T>({
  required String id,
  required T item,
  required DateTime startLocal,
  required DateTime endLocal,
}) {
  final start = startLocal.toLocal();
  final end = endLocal.toLocal();
  final startMin0 = start.hour * 60 + start.minute;
  if (!end.isAfter(start)) {
    final dayKey = toLocalDateKey(start);
    return [
      DayTimeSegment<T>(
        segmentKey: '$id@$dayKey',
        itemId: id,
        dayKey: dayKey,
        startMin: startMin0.clamp(0, 1439),
        endMin: min(1440, startMin0 + 1),
        continuesBefore: false,
        continuesAfter: false,
        item: item,
      ),
    ];
  }

  final out = <DayTimeSegment<T>>[];
  var cursor = start;
  while (cursor.isBefore(end)) {
    final dayKey = toLocalDateKey(cursor);
    final midnight = nextLocalMidnight(cursor);
    final continuesBefore = cursor.isAfter(start);
    final continuesAfter = end.isAfter(midnight);
    final startMin = continuesBefore ? 0 : cursor.hour * 60 + cursor.minute;
    final elapsedMin = max(1, (continuesAfter ? midnight : end).difference(cursor).inMinutes);
    final wallEndMin = end.hour * 60 + end.minute;
    final endMin = continuesAfter
        ? 1440
        : end.isAtSameMomentAs(midnight)
        ? 1440
        : wallEndMin > startMin
        ? wallEndMin
        : min(1440, startMin + elapsedMin);
    out.add(
      DayTimeSegment<T>(
        segmentKey: '$id@$dayKey',
        itemId: id,
        dayKey: dayKey,
        startMin: startMin.clamp(0, 1439),
        endMin: endMin.clamp(1, 1440),
        continuesBefore: continuesBefore,
        continuesAfter: continuesAfter,
        item: item,
      ),
    );
    if (!continuesAfter) break;
    cursor = midnight;
  }
  return out;
}

List<DayTimeSegment<TaskCard>> projectTaskToDaySegments(TaskCard task) {
  if (task.timeMode != TimeMode.exact || task.dueAt == null) {
    return const [];
  }
  final start = task.dueAt!.toLocal();
  final end = start.add(Duration(minutes: max(1, task.durationMinutes)));
  return projectIntervalToDaySegments<TaskCard>(
    id: task.taskId,
    item: task,
    startLocal: start,
    endLocal: end,
  );
}

Map<String, List<DayTimeSegment<TaskCard>>> projectTasksToWeekSegments(
  List<TaskCard> tasks,
  Set<String> visibleDateKeys,
) {
  final byDay = <String, List<DayTimeSegment<TaskCard>>>{};
  for (final task in tasks) {
    for (final seg in projectTaskToDaySegments(task)) {
      if (!visibleDateKeys.contains(seg.dayKey)) continue;
      (byDay[seg.dayKey] ??= []).add(seg);
    }
  }
  return byDay;
}

class _Interval {
  const _Interval(this.key, this.startMin, this.endMin);

  final String key;
  final int startMin;
  final int endMin;
}

Map<String, DayLaneInfo> computeSegmentLanes<T>(
  List<DayTimeSegment<T>> segments, {
  int minVisualMinutes = 15,
}) {
  final result = <String, DayLaneInfo>{};
  final intervals =
      segments
          .map(
            (seg) => _Interval(
              seg.segmentKey,
              seg.startMin,
              min(1440, max(seg.startMin + minVisualMinutes, seg.endMin)),
            ),
          )
          .toList()
        ..sort((a, b) {
          final c1 = a.startMin.compareTo(b.startMin);
          if (c1 != 0) return c1;
          final c2 = b.endMin.compareTo(a.endMin);
          if (c2 != 0) return c2;
          return a.key.compareTo(b.key);
        });

  if (intervals.isEmpty) return result;

  final clusters = <List<_Interval>>[];
  var current = <_Interval>[intervals.first];
  var clusterEnd = intervals.first.endMin;

  for (var i = 1; i < intervals.length; i++) {
    final item = intervals[i];
    if (item.startMin < clusterEnd) {
      current.add(item);
      clusterEnd = max(clusterEnd, item.endMin);
    } else {
      clusters.add(current);
      current = [item];
      clusterEnd = item.endMin;
    }
  }
  clusters.add(current);

  for (final cluster in clusters) {
    final laneEnds = <int>[];
    final assigned = <({String key, int lane})>[];

    for (final item in cluster) {
      var laneIdx = laneEnds.indexWhere((end) => end <= item.startMin);
      if (laneIdx == -1) {
        laneIdx = laneEnds.length;
        laneEnds.add(item.endMin);
      } else {
        laneEnds[laneIdx] = item.endMin;
      }
      assigned.add((key: item.key, lane: laneIdx));
    }

    final laneCount = max(1, laneEnds.length);
    for (final a in assigned) {
      result[a.key] = DayLaneInfo(lane: a.lane, laneCount: laneCount);
    }
  }

  return result;
}

Map<String, DayLaneInfo> computeDayLanes(
  List<TaskCard> dayTasks, {
  int minVisualMinutes = 15,
}) {
  final segments = dayTasks.where((t) => t.dueAt != null).map((t) {
    final dt = t.dueAt!.toLocal();
    final startMin = dt.hour * 60 + dt.minute;
    final endMin = min<int>(1440, max<int>(startMin + 1, startMin + max<int>(15, t.durationMinutes)));
    return DayTimeSegment<TaskCard>(
      segmentKey: t.taskId,
      itemId: t.taskId,
      dayKey: toLocalDateKey(dt),
      startMin: startMin,
      endMin: endMin,
      continuesBefore: false,
      continuesAfter: false,
      item: t,
    );
  }).toList();
  return computeSegmentLanes(segments, minVisualMinutes: minVisualMinutes);
}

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
  return base.add(Duration(days: diffToMon + weekOffset * 7));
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
    final d = monday.add(Duration(days: i));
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
    DateTime(cur.year, cur.month, cur.day).add(const Duration(days: 1)),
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

String formatTimeRange(
  DateTime? dueAt,
  int durationMin,
  TimeMode timeMode, {
  bool showShortRanges = false,
  Locale locale = const Locale('en'),
  AppLocalizations? l10n,
}) {
  final tr = l10n ?? lookupAppL10n(locale);
  if (timeMode == TimeMode.flexible) return tr.dateFlexible;
  if (dueAt == null || timeMode == TimeMode.tbd) return tr.dateTbd;
  final start = dueAt.toLocal();
  final sh = start.hour.toString().padLeft(2, '0');
  final sm = start.minute.toString().padLeft(2, '0');
  if (durationMin == 60 ||
      durationMin <= 0 ||
      (!showShortRanges && durationMin < 60)) {
    return '$sh:$sm';
  }
  final end = start.add(Duration(minutes: durationMin));
  final eh = end.hour.toString().padLeft(2, '0');
  final em = end.minute.toString().padLeft(2, '0');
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

class _Interval {
  const _Interval(this.taskId, this.startMin, this.endMin);

  final String taskId;
  final int startMin;
  final int endMin;
}

Map<String, DayLaneInfo> computeDayLanes(
  List<TaskCard> dayTasks, {
  int minVisualMinutes = 15,
}) {
  final result = <String, DayLaneInfo>{};
  final intervals =
      dayTasks.where((t) => t.dueAt != null).map((t) {
        final dt = t.dueAt!.toLocal();
        final startMin = dt.hour * 60 + dt.minute;
        final endMin = max<int>(
          startMin + minVisualMinutes,
          startMin + max<int>(15, t.durationMinutes),
        );
        return _Interval(t.taskId, startMin, endMin);
      }).toList()..sort((a, b) {
        final c1 = a.startMin.compareTo(b.startMin);
        if (c1 != 0) return c1;
        final c2 = b.endMin.compareTo(a.endMin);
        if (c2 != 0) return c2;
        return a.taskId.compareTo(b.taskId);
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
    final assigned = <({String taskId, int lane})>[];

    for (final item in cluster) {
      var laneIdx = laneEnds.indexWhere((end) => end <= item.startMin);
      if (laneIdx == -1) {
        laneIdx = laneEnds.length;
        laneEnds.add(item.endMin);
      } else {
        laneEnds[laneIdx] = item.endMin;
      }
      assigned.add((taskId: item.taskId, lane: laneIdx));
    }

    final laneCount = max(1, laneEnds.length);
    for (final a in assigned) {
      result[a.taskId] = DayLaneInfo(lane: a.lane, laneCount: laneCount);
    }
  }

  return result;
}

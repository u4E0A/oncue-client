import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_locale.dart';
import '../models/models.dart';
import '../utils/date_utils.dart';

bool _reminderTimeZonesInitialized = false;

void ensureReminderTimeZonesInitialized() {
  if (_reminderTimeZonesInitialized) return;
  tz_data.initializeTimeZones();
  _reminderTimeZonesInitialized = true;
}

tz.Location _resolveTimezoneLocation(String timezoneName) {
  ensureReminderTimeZonesInitialized();
  final clean = timezoneName.trim();
  if (clean.isEmpty || clean.toUpperCase() == 'UTC' || clean == 'Etc/UTC') {
    return tz.UTC;
  }
  try {
    return tz.getLocation(clean);
  } catch (_) {
    try {
      return tz.getLocation('Asia/Shanghai');
    } catch (_) {
      return tz.UTC;
    }
  }
}

int _resolveWorkStartMin({
  required String workPreset,
  required int workStartMin,
  required int workEndMin,
}) {
  if (workPreset == 'CUSTOM' || workStartMin != 540 || workEndMin != 1080) {
    return workStartMin;
  }
  if (workPreset == 'DEV_10_20') return 600;
  return 540;
}

class PlannedReminder {
  const PlannedReminder({
    required this.notificationId,
    required this.taskId,
    required this.title,
    required this.body,
    required this.fireAt,
    required this.dueAt,
    required this.candidateAt,
    this.isImmediate = false,
  });

  final int notificationId;
  final String taskId;
  final String title;
  final String body;
  final DateTime fireAt;
  final DateTime dueAt;
  final DateTime candidateAt;
  final bool isImmediate;
}

/// Extracts ordered unique dedup keys shared across SSE events and unread
/// notification catch-up (`unot_*`, `ntf_*`, `broadcast_id`).
List<String> notificationDedupeKeysFromPayload(
  Map<String, dynamic> payload, {
  int? eventId,
}) {
  final keys = <String>[];
  void addKey(Object? raw) {
    final clean = raw?.toString().trim() ?? '';
    if (clean.isNotEmpty && !keys.contains(clean)) {
      keys.add(clean);
    }
  }

  addKey(payload['notif_id']);
  addKey(payload['pending_notif_id']);
  addKey(payload['broadcast_id']);
  if (keys.isEmpty && eventId != null) {
    keys.add('evt_$eventId');
  }
  return keys;
}

/// Extracts ordered unique dedup keys from an unread `UserNotificationItem`.
List<String> notificationDedupeKeysForItem(UserNotificationItem item) {
  final keys = <String>[];
  void addKey(Object? raw) {
    final clean = raw?.toString().trim() ?? '';
    if (clean.isNotEmpty && !keys.contains(clean)) {
      keys.add(clean);
    }
  }

  addKey(item.notifId);
  addKey(item.detail['pending_notif_id']);
  addKey(item.detail['broadcast_id']);
  return keys;
}

/// Deterministic 31-bit non-negative notification ID from an arbitrary key.
int stableReminderId(String key) {
  var hash = 0x811c9dc5;
  for (final codeUnit in key.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

/// Resolves an incoming OnCue notification or SSE payload into a GoRouter path.
String resolveNotificationRoute({
  String? actionType,
  String? actionTargetId,
  Map<String, dynamic>? payload,
  String? kind,
}) {
  final normalizedKind = (kind ?? payload?['kind']?.toString() ?? '')
      .trim()
      .toUpperCase();
  final normalizedAction = (actionType ?? '').trim().toUpperCase();

  if (normalizedKind.startsWith('BILLING_') ||
      normalizedAction == 'BILLING' ||
      normalizedAction == 'OPEN_BILLING') {
    return '/billing';
  }

  if (normalizedAction == 'SETTINGS_ACCOUNT' ||
      normalizedAction == 'OPEN_SETTINGS_ACCOUNT') {
    return '/settings';
  }

  final targetId = (actionTargetId ?? '').trim();
  if ((normalizedAction == 'TASK' ||
          normalizedAction == 'OPEN_TASK' ||
          normalizedAction == 'TASK_DETAIL') &&
      targetId.isNotEmpty) {
    return '/tasks/$targetId';
  }

  final payloadTaskId = payload?['task_id']?.toString().trim() ?? '';
  if (payloadTaskId.isNotEmpty) {
    return '/tasks/$payloadTaskId';
  }

  if (normalizedKind.contains('REBALANCE') ||
      normalizedKind.contains('NEGOTIATION') ||
      normalizedAction == 'INBOX' ||
      normalizedAction == 'OPEN_INBOX' ||
      (payload?['rebalance_id']?.toString().trim().isNotEmpty ?? false)) {
    return '/inbox';
  }

  if (normalizedKind.contains('FACT') ||
      normalizedAction == 'FACTS' ||
      normalizedAction == 'OPEN_FACTS') {
    return '/facts';
  }

  return '/notifications';
}

/// Normalizes notification click payloads into router paths while preserving
/// backwards compatibility with bare `taskId` strings.
String normalizeNotificationPayloadToRoute(String payload) {
  final trimmed = payload.trim();
  if (trimmed.isEmpty) return '/notifications';
  if (trimmed.startsWith('/')) return trimmed;
  return '/tasks/$trimmed';
}

/// Pure reminder schedule planner using the user's `due_soon_minutes` lead
/// time, reminder state/mode rules, and IANA timezone-aware quiet hours deferral.
List<PlannedReminder> computeReminderSchedule(
  List<TaskCard> tasks, {
  required DateTime now,
  required int dueSoonMinutes,
  int? quietStartMin,
  int? quietEndMin,
  int workStartMin = 540,
  String timezone = 'Asia/Shanghai',
  String workPreset = 'STANDARD_9_18',
  int workEndMin = 1080,
  Locale locale = const Locale('en'),
}) {
  if (dueSoonMinutes <= 0) return const <PlannedReminder>[];
  final l10n = lookupAppL10n(locale);
  final lead = Duration(minutes: dueSoonMinutes);
  final nowUtc = now.toUtc();
  final plans = <PlannedReminder>[];

  for (final task in tasks) {
    if (task.timeMode != TimeMode.exact || task.dueAt == null) continue;
    if (task.state != TaskState.ready &&
        task.state != TaskState.pendingConfirm) {
      continue;
    }

    final dueUtc = task.dueAt!.toUtc();
    if (!dueUtc.isAfter(nowUtc)) continue;

    final candidateUtc = dueUtc.subtract(lead);
    final inWindow = !candidateUtc.isAfter(nowUtc);
    if (inWindow && dueUtc.difference(nowUtc) <= const Duration(seconds: 5)) {
      continue;
    }
    var isImmediate = inWindow;
    var fireUtc = inWindow ? nowUtc.add(const Duration(seconds: 5)) : candidateUtc;

    if (quietStartMin != null &&
        quietEndMin != null &&
        quietStartMin != quietEndMin) {
      final loc = _resolveTimezoneLocation(timezone);
      final fireInTz = tz.TZDateTime.from(fireUtc, loc);
      final minuteOfDay = fireInTz.hour * 60 + fireInTz.minute;
      final bool inQuiet;
      final DateTime targetDate;
      if (quietStartMin > quietEndMin) {
        inQuiet = minuteOfDay >= quietStartMin || minuteOfDay < quietEndMin;
        targetDate = minuteOfDay >= quietStartMin
            ? DateTime.utc(fireInTz.year, fireInTz.month, fireInTz.day + 1)
            : DateTime.utc(fireInTz.year, fireInTz.month, fireInTz.day);
      } else {
        inQuiet = minuteOfDay >= quietStartMin && minuteOfDay < quietEndMin;
        targetDate = DateTime.utc(fireInTz.year, fireInTz.month, fireInTz.day);
      }
      if (inQuiet) {
        final effWorkStart = _resolveWorkStartMin(
          workPreset: workPreset,
          workStartMin: workStartMin,
          workEndMin: workEndMin,
        );
        final wakeMin = effWorkStart > quietEndMin ? effWorkStart : quietEndMin;
        final wakeInTz = tz.TZDateTime(
          loc,
          targetDate.year,
          targetDate.month,
          targetDate.day,
          wakeMin ~/ 60,
          wakeMin % 60,
        );
        fireUtc = wakeInTz.toUtc();
        isImmediate = false;
        if (!fireUtc.isBefore(dueUtc)) continue;
        if (!fireUtc.isAfter(nowUtc)) {
          if (dueUtc.difference(nowUtc) <= const Duration(seconds: 5)) {
            continue;
          }
          fireUtc = nowUtc.add(const Duration(seconds: 5));
          isImmediate = true;
        }
      }
    }

    if (!fireUtc.isBefore(dueUtc)) continue;

    final dueLocal = dueUtc.toLocal();
    final formattedDue = formatShortDateTime(
      dueLocal,
      locale: locale,
      l10n: l10n,
    );
    final body = l10n.reminderDueBody(formattedDue, dueSoonMinutes);

    plans.add(
      PlannedReminder(
        notificationId: stableReminderId(task.taskId),
        taskId: task.taskId,
        title: 'OnCue · ${task.title}',
        body: body,
        fireAt: fireUtc.toLocal(),
        dueAt: dueLocal,
        candidateAt: candidateUtc.toLocal(),
        isImmediate: isImmediate,
      ),
    );
  }

  plans.sort((a, b) => a.fireAt.compareTo(b.fireAt));
  return plans;
}

abstract class ReminderService {
  int get sessionEpoch => 0;

  void updateLocale(Locale locale) {}

  Future<void> initialize({
    void Function(String taskId)? onTapTask,
    void Function(String routePath)? onTapRoute,
  });

  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
    int? quietStartMin,
    int? quietEndMin,
    int workStartMin = 540,
    String timezone = 'Asia/Shanghai',
    String workPreset = 'STANDARD_9_18',
    int workEndMin = 1080,
  });

  Future<void> cancelForTask(String taskId);

  Future<bool> showInstantNotification({
    required String dedupeKey,
    Iterable<String> dedupeKeys = const <String>[],
    required String title,
    required String body,
    required String routePayload,
  });

  Future<bool> sendTestNotification();

  Future<bool> canScheduleExactAlarms();

  Future<void> requestExactAlarmPermission();

  Future<void> cancelAll();
}

abstract class NotificationDriver {
  void updateLocale(Locale locale) {}
  Future<void> initialize({void Function(String? payload)? onSelect});
  Future<void> schedule(PlannedReminder item);
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  });
  Future<void> cancel(int id);
  Future<void> cancelAll();
  Future<bool> canScheduleExactAlarms();
  Future<void> requestExactAlarmPermission();
}

class FlutterLocalNotificationDriver implements NotificationDriver {
  FlutterLocalNotificationDriver([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Locale _locale = const Locale('en');

  @override
  void updateLocale(Locale locale) {
    _locale = locale;
  }

  void _ensureTimeZones() {
    ensureReminderTimeZonesInitialized();
  }

  @override
  Future<void> initialize({void Function(String? payload)? onSelect}) async {
    _ensureTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
      windows: WindowsInitializationSettings(
        appName: 'OnCue',
        appUserModelId: 'io.github.u4e0a.oncue',
        guid: '8b8c9d4e-2a7e-4d5e-9a45-4c1b2d8a3f90',
      ),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (resp) {
        onSelect?.call(resp.payload);
      },
    );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> requestExactAlarmPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  @override
  Future<void> schedule(PlannedReminder item) async {
    _ensureTimeZones();
    final scheduled = tz.TZDateTime.from(item.fireAt.toUtc(), tz.UTC);
    final exactAllowed = await canScheduleExactAlarms();
    final scheduleMode = exactAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final l10n = lookupAppL10n(_locale);
    await _plugin.zonedSchedule(
      id: item.notificationId,
      title: item.title,
      body: item.body,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'oncue_due_reminders',
          l10n.reminderDueChannelName,
          channelDescription: l10n.reminderDueChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
        windows: const WindowsNotificationDetails(),
      ),
      androidScheduleMode: scheduleMode,
      payload: '/tasks/${item.taskId}',
    );
  }

  @override
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    final l10n = lookupAppL10n(_locale);
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'oncue_live_notifications',
          l10n.reminderLiveChannelName,
          channelDescription: l10n.reminderLiveChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
        windows: const WindowsNotificationDetails(),
      ),
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}

class _ScheduledReminderRecord {
  const _ScheduledReminderRecord({
    required this.dueAtMs,
    required this.fireAtMs,
    required this.title,
    this.isImmediate = false,
  });

  final int dueAtMs;
  final int fireAtMs;
  final String title;
  final bool isImmediate;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'dueAtMs': dueAtMs,
    'fireAtMs': fireAtMs,
    'title': title,
    'isImmediate': isImmediate,
  };

  static _ScheduledReminderRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final due = raw['dueAtMs'];
    final fire = raw['fireAtMs'];
    final title = raw['title'];
    final imm = raw['isImmediate'];
    if (due is num && fire is num && title is String) {
      return _ScheduledReminderRecord(
        dueAtMs: due.toInt(),
        fireAtMs: fire.toInt(),
        title: title,
        isImmediate: imm is bool ? imm : false,
      );
    }
    return null;
  }
}

/// Manages local due-soon reminders and instant notifications synced with the
/// user's schedule and SSE / background catch-up events.
class LocalReminderService implements ReminderService {
  LocalReminderService({
    NotificationDriver? driver,
    DateTime Function()? clock,
    this._prefs,
    Locale locale = const Locale('en'),
  }) : _driver = driver ?? FlutterLocalNotificationDriver(),
       _clock = clock ?? DateTime.now,
       _locale = locale {
    _driver.updateLocale(locale);
    _loadPersistedIds();
  }

  static const _scheduledIdsKey = 'oncue_scheduled_reminder_ids_v1';
  static const _scheduledRecordsKey = 'oncue_scheduled_reminder_records_v1';

  final NotificationDriver _driver;
  final DateTime Function() _clock;
  final SharedPreferences? _prefs;
  Locale _locale;
  bool _initialized = false;
  int _epoch = 0;
  Future<void> _opChain = Future<void>.value();
  final Set<int> _scheduledIds = <int>{};
  final Map<String, _ScheduledReminderRecord> _scheduledRecords =
      <String, _ScheduledReminderRecord>{};
  final Set<String> _shownInstantKeys = <String>{};
  final Map<String, Future<bool>> _inFlightInstant = <String, Future<bool>>{};

  @override
  int get sessionEpoch => _epoch;

  void _recordShownKeys(Iterable<String> keys) {
    for (final key in keys) {
      if (key.isEmpty) continue;
      _shownInstantKeys.add(key);
    }
    while (_shownInstantKeys.length > 400) {
      _shownInstantKeys.remove(_shownInstantKeys.first);
    }
  }

  Future<void> _serialized(Future<void> Function() action) {
    final next = _opChain.catchError((_) {}).then((_) => action());
    _opChain = next;
    return next;
  }

  @override
  void updateLocale(Locale locale) {
    _locale = locale;
    _driver.updateLocale(locale);
  }

  void _loadPersistedIds() {
    final raw = _prefs?.getString(_scheduledIdsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is num) {
              _scheduledIds.add(item.toInt());
            }
          }
        }
      } catch (_) {}
    }
    final rawRecs = _prefs?.getString(_scheduledRecordsKey);
    if (rawRecs != null && rawRecs.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawRecs);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final rec = _ScheduledReminderRecord.fromJson(entry.value);
            if (rec != null) {
              _scheduledRecords[entry.key.toString()] = rec;
            }
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _persistScheduledIds() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_scheduledIdsKey, jsonEncode(_scheduledIds.toList()));
    await prefs.setString(
      _scheduledRecordsKey,
      jsonEncode(
        _scheduledRecords.map((key, value) => MapEntry(key, value.toJson())),
      ),
    );
  }

  @override
  Future<void> initialize({
    void Function(String taskId)? onTapTask,
    void Function(String routePath)? onTapRoute,
  }) async {
    if (_initialized) return;
    try {
      await _driver.initialize(
        onSelect: (payload) {
          if (payload == null || payload.isEmpty) return;
          final route = normalizeNotificationPayloadToRoute(payload);
          onTapRoute?.call(route);
          if (onTapTask != null && route.startsWith('/tasks/')) {
            final taskId = route.substring('/tasks/'.length);
            if (taskId.isNotEmpty) {
              onTapTask(taskId);
            }
          }
        },
      );
      _initialized = true;
    } on MissingPluginException {
      _initialized = false;
    } on UnimplementedError {
      _initialized = false;
    } on PlatformException {
      _initialized = false;
    }
  }

  @override
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
    int? quietStartMin,
    int? quietEndMin,
    int workStartMin = 540,
    String timezone = 'Asia/Shanghai',
    String workPreset = 'STANDARD_9_18',
    int workEndMin = 1080,
  }) {
    final startEpoch = _epoch;
    return _serialized(() async {
      if (!_initialized || _epoch != startEpoch) return;
      final now = _clock();
      final nowMs = now.toUtc().millisecondsSinceEpoch;
      final plans = computeReminderSchedule(
        tasks,
        now: now,
        dueSoonMinutes: dueSoonMinutes,
        quietStartMin: quietStartMin,
        quietEndMin: quietEndMin,
        workStartMin: workStartMin,
        timezone: timezone,
        workPreset: workPreset,
        workEndMin: workEndMin,
        locale: _locale,
      );
      final eligibleTaskIds = <String>{
        for (final t in tasks)
          if (t.timeMode == TimeMode.exact &&
              t.dueAt != null &&
              (t.state == TaskState.ready ||
                  t.state == TaskState.pendingConfirm))
            t.taskId,
      };
      final nextIds = plans.map((p) => p.notificationId).toSet();
      final nextTaskIds = plans.map((p) => p.taskId).toSet();
      final staleIds = _scheduledIds.difference(nextIds).toList();

      for (final stale in staleIds) {
        if (_epoch != startEpoch) return;
        try {
          await _driver.cancel(stale);
        } catch (_) {}
        _scheduledIds.remove(stale);
      }
      _scheduledRecords.removeWhere(
        (tid, rec) =>
            rec.dueAtMs <= nowMs ||
            !eligibleTaskIds.contains(tid) ||
            (rec.fireAtMs > nowMs && !nextTaskIds.contains(tid)),
      );

      for (final item in plans) {
        if (_epoch != startEpoch) return;
        final dueAtMs = item.dueAt.toUtc().millisecondsSinceEpoch;
        final fireAtMs = item.fireAt.toUtc().millisecondsSinceEpoch;
        final existing = _scheduledRecords[item.taskId];
        if (existing != null && existing.dueAtMs == dueAtMs) {
          if (existing.fireAtMs <= nowMs) {
            _scheduledIds.remove(item.notificationId);
            continue;
          }
          if (existing.isImmediate &&
              item.isImmediate &&
              existing.title == item.title &&
              _scheduledIds.contains(item.notificationId)) {
            continue;
          }
          if (existing.fireAtMs == fireAtMs &&
              existing.isImmediate == item.isImmediate &&
              existing.title == item.title &&
              _scheduledIds.contains(item.notificationId)) {
            continue;
          }
        }
        try {
          await _driver.schedule(item);
          if (_epoch != startEpoch) {
            try {
              await _driver.cancel(item.notificationId);
            } catch (_) {}
            return;
          }
          _scheduledIds.add(item.notificationId);
          _scheduledRecords[item.taskId] = _ScheduledReminderRecord(
            dueAtMs: dueAtMs,
            fireAtMs: fireAtMs,
            title: item.title,
            isImmediate: item.isImmediate,
          );
        } catch (_) {}
      }
      if (_epoch == startEpoch) {
        await _persistScheduledIds();
      }
    });
  }

  @override
  Future<void> cancelForTask(String taskId) {
    final id = stableReminderId(taskId);
    _scheduledIds.remove(id);
    _scheduledRecords.remove(taskId);
    return _serialized(() async {
      await _persistScheduledIds();
      if (!_initialized) return;
      try {
        await _driver.cancel(id);
      } catch (_) {}
    });
  }

  @override
  Future<bool> showInstantNotification({
    required String dedupeKey,
    Iterable<String> dedupeKeys = const <String>[],
    required String title,
    required String body,
    required String routePayload,
  }) async {
    if (!_initialized) return false;
    final allKeys = <String>[];
    void addKey(String raw) {
      final clean = raw.trim();
      if (clean.isNotEmpty && !allKeys.contains(clean)) {
        allKeys.add(clean);
      }
    }

    addKey(dedupeKey);
    for (final k in dedupeKeys) {
      addKey(k);
    }

    final startEpoch = _epoch;
    if (allKeys.any(_shownInstantKeys.contains)) {
      _recordShownKeys(allKeys);
      return true;
    }

    Future<bool>? existingFuture;
    for (final k in allKeys) {
      final pending = _inFlightInstant[k];
      if (pending != null) {
        existingFuture = pending;
        break;
      }
    }
    if (existingFuture != null) {
      final addedAliases = <String>[];
      for (final k in allKeys) {
        if (!_inFlightInstant.containsKey(k)) {
          _inFlightInstant[k] = existingFuture;
          addedAliases.add(k);
        }
      }
      try {
        final ok = await existingFuture;
        if (ok && _epoch == startEpoch) {
          _recordShownKeys(allKeys);
          return true;
        }
        return false;
      } finally {
        for (final k in addedAliases) {
          if (identical(_inFlightInstant[k], existingFuture)) {
            unawaited(_inFlightInstant.remove(k));
          }
        }
      }
    }

    final completer = Completer<bool>();
    for (final k in allKeys) {
      _inFlightInstant[k] = completer.future;
    }
    var ok = false;
    try {
      await _driver.showInstant(
        id: stableReminderId('instant:${allKeys.isNotEmpty ? allKeys.first : dedupeKey}'),
        title: title,
        body: body,
        payload: routePayload,
      );
      ok = true;
      if (_epoch == startEpoch) {
        _recordShownKeys(allKeys);
      }
      return _epoch == startEpoch;
    } catch (_) {
      ok = false;
      return false;
    } finally {
      for (final k in allKeys) {
        if (identical(_inFlightInstant[k], completer.future)) {
          unawaited(_inFlightInstant.remove(k));
        }
      }
      if (!completer.isCompleted) {
        completer.complete(ok);
      }
    }
  }

  @override
  Future<bool> sendTestNotification() async {
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return false;
    try {
      final l10n = lookupAppL10n(_locale);
      await _driver.showInstant(
        id: stableReminderId('test:${_clock().millisecondsSinceEpoch}'),
        title: l10n.reminderTestTitle,
        body: l10n.reminderTestBody,
        payload: '/notifications',
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    try {
      return await _driver.canScheduleExactAlarms();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> requestExactAlarmPermission() async {
    try {
      await _driver.requestExactAlarmPermission();
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() {
    _epoch++;
    _scheduledIds.clear();
    _scheduledRecords.clear();
    _shownInstantKeys.clear();
    _inFlightInstant.clear();
    return _serialized(() async {
      await _persistScheduledIds();
      if (!_initialized) return;
      try {
        await _driver.cancelAll();
      } catch (_) {}
    });
  }
}

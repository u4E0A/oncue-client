import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';
import '../utils/date_utils.dart';

class PlannedReminder {
  const PlannedReminder({
    required this.notificationId,
    required this.taskId,
    required this.title,
    required this.body,
    required this.fireAt,
  });

  final int notificationId;
  final String taskId;
  final String title;
  final String body;
  final DateTime fireAt;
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

/// Pure reminder schedule planner using the user's `due_soon_minutes` lead time.
List<PlannedReminder> computeReminderSchedule(
  List<TaskCard> tasks, {
  required DateTime now,
  required int dueSoonMinutes,
}) {
  if (dueSoonMinutes <= 0) return const <PlannedReminder>[];
  final lead = Duration(minutes: dueSoonMinutes);
  final plans = <PlannedReminder>[];

  for (final task in tasks) {
    if (task.timeMode != TimeMode.exact || task.dueAt == null) continue;
    if (task.state == TaskState.done ||
        task.state == TaskState.cancelledNotice) {
      continue;
    }

    final dueLocal = task.dueAt!.toLocal();
    if (!dueLocal.isAfter(now)) continue;

    final candidate = dueLocal.subtract(lead);
    final fireAt = candidate.isAfter(now)
        ? candidate
        : now.add(const Duration(seconds: 5));
    if (!fireAt.isBefore(dueLocal) && dueSoonMinutes > 0) {
      if (dueLocal.difference(now) <= const Duration(seconds: 5)) continue;
    }

    final formattedDue = formatShortDateTime(dueLocal);
    final body = '日程将在 $formattedDue 开始（提前 $dueSoonMinutes 分钟提醒）';

    plans.add(
      PlannedReminder(
        notificationId: stableReminderId(task.taskId),
        taskId: task.taskId,
        title: 'OnCue · ${task.title}',
        body: body,
        fireAt: fireAt,
      ),
    );
  }

  plans.sort((a, b) => a.fireAt.compareTo(b.fireAt));
  return plans;
}

abstract class ReminderService {
  Future<void> initialize({
    void Function(String taskId)? onTapTask,
    void Function(String routePath)? onTapRoute,
  });

  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
  });

  Future<void> cancelForTask(String taskId);

  Future<void> showInstantNotification({
    required String dedupeKey,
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
  bool _tzInitialized = false;

  void _ensureTimeZones() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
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

    await _plugin.zonedSchedule(
      id: item.notificationId,
      title: item.title,
      body: item.body,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'oncue_due_reminders',
          '日程开始提醒',
          channelDescription: '日程开始前发送本地提醒',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
        windows: WindowsNotificationDetails(),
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
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'oncue_live_notifications',
          'OnCue 实时通知',
          channelDescription: '实时任务变更、套餐与系统通知',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
        windows: WindowsNotificationDetails(),
      ),
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}

/// Manages local due-soon reminders and instant notifications synced with the
/// user's schedule and SSE / background catch-up events.
class LocalReminderService implements ReminderService {
  LocalReminderService({
    NotificationDriver? driver,
    DateTime Function()? clock,
    this._prefs,
  }) : _driver = driver ?? FlutterLocalNotificationDriver(),
       _clock = clock ?? DateTime.now {
    _loadPersistedIds();
  }

  static const _scheduledIdsKey = 'oncue_scheduled_reminder_ids_v1';

  final NotificationDriver _driver;
  final DateTime Function() _clock;
  final SharedPreferences? _prefs;
  bool _initialized = false;
  final Set<int> _scheduledIds = <int>{};
  final Set<String> _shownInstantKeys = <String>{};

  void _loadPersistedIds() {
    final raw = _prefs?.getString(_scheduledIdsKey);
    if (raw == null || raw.isEmpty) return;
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

  Future<void> _persistScheduledIds() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _scheduledIdsKey,
      jsonEncode(_scheduledIds.toList()),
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
  }) async {
    if (!_initialized) return;
    final plans = computeReminderSchedule(
      tasks,
      now: _clock(),
      dueSoonMinutes: dueSoonMinutes,
    );
    final nextIds = plans.map((p) => p.notificationId).toSet();
    final staleIds = _scheduledIds.difference(nextIds).toList();

    for (final stale in staleIds) {
      try {
        await _driver.cancel(stale);
      } catch (_) {}
      _scheduledIds.remove(stale);
    }

    for (final item in plans) {
      try {
        await _driver.schedule(item);
        _scheduledIds.add(item.notificationId);
      } catch (_) {}
    }
    await _persistScheduledIds();
  }

  @override
  Future<void> cancelForTask(String taskId) async {
    final id = stableReminderId(taskId);
    _scheduledIds.remove(id);
    await _persistScheduledIds();
    if (!_initialized) return;
    try {
      await _driver.cancel(id);
    } catch (_) {}
  }

  @override
  Future<void> showInstantNotification({
    required String dedupeKey,
    required String title,
    required String body,
    required String routePayload,
  }) async {
    if (!_initialized) return;
    if (dedupeKey.isNotEmpty && _shownInstantKeys.contains(dedupeKey)) {
      return;
    }
    if (dedupeKey.isNotEmpty) {
      _shownInstantKeys.add(dedupeKey);
      if (_shownInstantKeys.length > 200) {
        _shownInstantKeys.remove(_shownInstantKeys.first);
      }
    }
    try {
      await _driver.showInstant(
        id: stableReminderId('instant:$dedupeKey'),
        title: title,
        body: body,
        payload: routePayload,
      );
    } catch (_) {}
  }

  @override
  Future<bool> sendTestNotification() async {
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return false;
    try {
      await _driver.showInstant(
        id: stableReminderId('test:${_clock().millisecondsSinceEpoch}'),
        title: 'OnCue 通知测试',
        body: '系统通知通道正常，日程和协作提醒将通过这里送达',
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
  Future<void> cancelAll() async {
    _scheduledIds.clear();
    _shownInstantKeys.clear();
    await _persistScheduledIds();
    if (!_initialized) return;
    try {
      await _driver.cancelAll();
    } catch (_) {}
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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

/// Deterministic 31-bit non-negative notification ID from a `task_id`.
int stableReminderId(String taskId) {
  var hash = 0x811c9dc5;
  for (final codeUnit in taskId.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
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
      // Only skip if lead-adjusted fireAt is after dueAt (e.g. <5s remaining).
      if (dueLocal.difference(now) <= const Duration(seconds: 5)) continue;
    }

    final formattedDue = formatShortDateTime(dueLocal);
    final body = dueSoonMinutes > 0
        ? '日程将在 $formattedDue 开始（提前 $dueSoonMinutes 分钟提醒）'
        : '日程将于 $formattedDue 到期';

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
  Future<void> initialize({void Function(String taskId)? onTapTask});
  Future<void> syncDueReminders(
    List<TaskCard> tasks, {
    required int dueSoonMinutes,
  });
  Future<void> cancelAll();
}

abstract class NotificationDriver {
  Future<void> initialize({void Function(String? payload)? onSelect});
  Future<void> schedule(PlannedReminder item);
  Future<void> cancel(int id);
  Future<void> cancelAll();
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
        appUserModelId: 'dev.oncue.client',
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
  Future<void> schedule(PlannedReminder item) async {
    _ensureTimeZones();
    final scheduled = tz.TZDateTime.from(item.fireAt.toUtc(), tz.UTC);
    await _plugin.zonedSchedule(
      id: item.notificationId,
      title: item.title,
      body: item.body,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'oncue_due_reminders',
          '日程到期提醒',
          channelDescription: '任务临近截止时间前自动发送本地提醒',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
        windows: WindowsNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: item.taskId,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}

/// Manages local due-soon reminders synced with the user's latest schedule.
class LocalReminderService implements ReminderService {
  LocalReminderService({
    NotificationDriver? driver,
    DateTime Function()? clock,
  }) : _driver = driver ?? FlutterLocalNotificationDriver(),
       _clock = clock ?? DateTime.now;

  final NotificationDriver _driver;
  final DateTime Function() _clock;
  bool _initialized = false;
  final Set<int> _scheduledIds = <int>{};

  @override
  Future<void> initialize({void Function(String taskId)? onTapTask}) async {
    if (_initialized) return;
    try {
      await _driver.initialize(
        onSelect: (payload) {
          if (payload != null && payload.isNotEmpty) {
            onTapTask?.call(payload);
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
  }

  @override
  Future<void> cancelAll() async {
    _scheduledIds.clear();
    if (!_initialized) return;
    try {
      await _driver.cancelAll();
    } catch (_) {}
  }
}

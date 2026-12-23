import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/task_item.dart';

class NotificationService {
  NotificationService({this.enabled = true});

  static const _channelId = 'task_reminders';
  static const _channelName = 'Task reminders';
  static const _channelDescription = 'Scheduled alerts for upcoming assignments';

  final bool enabled;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Deterministic positive 31-bit integer ID from task string ID.
  static int notificationIdFor(String taskId) {
    var hash = 0x811c9dc5;
    for (final code in taskId.codeUnits) {
      hash ^= code;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  Future<void> init() async {
    if (!enabled || _initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings();
      const linuxSettings =
          LinuxInitializationSettings(defaultActionName: 'Open reminder');
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Headless tests / unsupported platforms safely stay no-op.
      _initialized = false;
    }
  }

  Future<bool> requestPermission() async {
    if (!enabled || !_initialized || kIsWeb) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> syncTaskReminder(TaskItem task) async {
    if (!enabled || !_initialized || kIsWeb) return;
    final id = notificationIdFor(task.id);
    final reminder = task.reminderAt;

    if (task.isCompleted || reminder == null || !reminder.isAfter(DateTime.now())) {
      await cancelTaskReminder(task.id);
      return;
    }

    try {
      final scheduled = tz.TZDateTime.from(reminder, tz.local);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        id: id,
        title: task.title,
        body: '${task.subject} · ${task.priority.label} priority',
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: task.id,
      );
    } catch (_) {
      // Keep persistence flow unaffected if OS rejects scheduling.
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (!enabled || !_initialized || kIsWeb) return;
    try {
      await _plugin.cancel(id: notificationIdFor(taskId));
    } catch (_) {
      // Ignore cancel failures on unsupported platforms.
    }
  }

  Future<void> rescheduleAll(List<TaskItem> tasks) async {
    if (!enabled || !_initialized || kIsWeb) return;
    try {
      await _plugin.cancelAll();
      for (final task in tasks) {
        if (task.hasActiveReminder()) {
          await syncTaskReminder(task);
        }
      }
    } catch (_) {
      // Safe no-op on platforms without scheduling support.
    }
  }
}

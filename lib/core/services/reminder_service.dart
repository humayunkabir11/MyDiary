import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Schedules local notifications for routines, tasks and events.
/// All calls are best-effort: failures never break the app.
class ReminderService {
  ReminderService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _channel = AndroidNotificationDetails(
    'mydiary_reminders',
    'Reminders',
    channelDescription: 'Routine, task and event reminders',
    importance: Importance.high,
    priority: Priority.high,
  );

  static Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('UTC'));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings();
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );
      // Android 13+ requires runtime notification permission
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
      _ready = true;
    } catch (e) {
      debugPrint('ReminderService init failed: $e');
    }
  }

  static int _idFor(String key) => key.hashCode & 0x7FFFFFFF;

  static NotificationDetails get _details => const NotificationDetails(
        android: _channel,
        iOS: DarwinNotificationDetails(),
      );

  /// One-shot reminder at [when].
  static Future<void> scheduleOnce({
    required String key,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    if (!_ready || !when.isAfter(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        _idFor(key),
        title,
        body,
        tz.TZDateTime.from(when, tz.local),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('scheduleOnce failed: $e');
    }
  }

  /// Daily repeating reminder at a fixed time (for routines).
  static Future<void> scheduleDaily({
    required String key,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    if (!_ready) return;
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day,
          hour, minute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        _idFor(key),
        title,
        body,
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('scheduleDaily failed: $e');
    }
  }

  static Future<void> cancel(String key) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(_idFor(key));
    } catch (_) {}
  }

  /// Convenience: schedule a reminder [minutesBefore] a date+optional time.
  static Future<void> scheduleForDateTime({
    required String key,
    required String title,
    required String body,
    required DateTime date,
    String? time, // HH:mm
    int minutesBefore = 0,
  }) async {
    var when = DateTime(date.year, date.month, date.day);
    if (time != null && time.contains(':')) {
      final p = time.split(':');
      when = when.add(Duration(
          hours: int.tryParse(p[0]) ?? 9, minutes: int.tryParse(p[1]) ?? 0));
    } else {
      when = when.add(const Duration(hours: 9)); // default 9 AM
    }
    when = when.subtract(Duration(minutes: minutesBefore));
    await scheduleOnce(key: key, title: title, body: body, when: when);
  }
}

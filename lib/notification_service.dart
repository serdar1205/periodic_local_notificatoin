import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

import 'message_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  bool isInitialized = false;

  /// Initialize notifications & restore alarm if enabled
  Future<void> initialize() async {
    await setupFlutterNotifications();

    final isEnabled = await getNotificationStatus();
    if (isEnabled) {
      final interval = await getNotificationInterval();
      await scheduleAlarmNotification(interval);
    }
  }

  /// Flutter local notifications setup
  Future<void> setupFlutterNotifications() async {
    if (isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await flutterLocalNotificationsPlugin.initialize(settings);
    isInitialized = true;
  }

  /// Switch state
  Future<bool> getNotificationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? false;
  }

  Future<void> setNotificationStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);

    if (!value) {
      await cancelScheduledNotifications();
    }
  }

  /// Interval in minutes
  Future<int> getNotificationInterval() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('notification_interval') ?? 60;
  }

  Future<void> setNotificationInterval(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_interval', minutes);
  }

  /// Schedule background alarm (runs even if app killed)
  Future<void> scheduleAlarmNotification(int minutes) async {
    await cancelScheduledNotifications();

    await AndroidAlarmManager.periodic(
      Duration(minutes: minutes),
      123, // unique ID
      alarmCallback, // top-level function
      wakeup: true,
      rescheduleOnReboot: true,
    );
  }

  /// Cancel alarms
  Future<void> cancelScheduledNotifications() async {
    await AndroidAlarmManager.cancel(123);
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Show notification (can be used in foreground if needed)
  @pragma('vm:entry-point')
  static Future<void> showSimpleNotification() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'alarm_channel',
        'Alarm Notifications',
        channelDescription: 'Used for background alarms',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      'Reminder',
      'Check your updates!',
      details,
    );
  }
  /// todo message
  // @pragma('vm:entry-point')
  // static Future<void> showNotification(String message) async {
  //   const details = NotificationDetails(
  //     android: AndroidNotificationDetails(
  //       'alarm_channel',
  //       'Alarm Notifications',
  //       channelDescription: 'Used for background alarms',
  //       importance: Importance.high,
  //       priority: Priority.high,
  //       icon: '@mipmap/ic_launcher',
  //     ),
  //     iOS: DarwinNotificationDetails(),
  //   );
  //
  //   await flutterLocalNotificationsPlugin.show(
  //     0,
  //     'Reminder',
  //     message,
  //     details,
  //   );
  // }

}

/// Top-level callback for AlarmManager
@pragma('vm:entry-point')
Future<void> alarmCallback() async {
  // Make sure plugin is initialized
  await NotificationService.instance.setupFlutterNotifications();
  await NotificationService.showSimpleNotification();
}

///todo with message
// @pragma('vm:entry-point')
// Future<void> alarmCallback() async {
//   // Initialize notifications if needed
//   await NotificationService.instance.setupFlutterNotifications();
//
//   // Get next message from MessageService
//   final message = MessageService.getNextMessage() ?? "Check your updates!";
//
//   await NotificationService.showNotification(message);
// }



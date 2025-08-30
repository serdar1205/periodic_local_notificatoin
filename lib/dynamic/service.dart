import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'tz_helper.dart';
import 'model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool isInitialized = false;

  Future<void> initialize() async {
    if (isInitialized) return;

    WidgetsFlutterBinding.ensureInitialized();
    await TimezoneHelper.initialize();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(settings);

    if (Platform.isAndroid) {
      final androidPlugin = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'daily_channel',
          'Daily Notifications',
          description: 'Daily notification channel',
          importance: Importance.high,
        ),
      );
    }

    // Request permissions
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    isInitialized = true;
  }

  Future<void> scheduleNotification(AppNotification notif) async {
    final parts = notif.time.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now))
      scheduled = scheduled.add(const Duration(days: 1));

    // Save state
    await _saveNotificationStatus(notif.id, true);

    // Schedule AndroidAlarmManager
    await AndroidAlarmManager.oneShotAt(
      scheduled,
      notif.id.hashCode,
      _alarmCallback,
      wakeup: true,
      exact: true,
      rescheduleOnReboot: true,
      params: {
        'id': notif.id,
        'title': notif.title,
        'description': notif.description,
      },
    );

    // Schedule zoned notification
    const androidDetails = AndroidNotificationDetails(
      'daily_channel',
      'Daily Notifications',
      channelDescription: 'Daily notification channel',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();

    await flutterLocalNotificationsPlugin.zonedSchedule(
      notif.id.hashCode,
      notif.title,
      notif.description,
      scheduled,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    print("Scheduled '${notif.title}' at $scheduled");
  }

  Future<void> cancelNotification(String id) async {
    await flutterLocalNotificationsPlugin.cancel(id.hashCode);
    await _saveNotificationStatus(id, false);
  }

  Future<void> _saveNotificationStatus(String id, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("notif_$id", enabled);
  }

  Future<bool> getNotificationStatus(String id) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("notif_$id") ?? false;
  }
}

/// Top-level callback for AndroidAlarmManager
@pragma('vm:entry-point')
Future<void> _alarmCallback(int id, Map<String, dynamic>? params) async {
  WidgetsFlutterBinding.ensureInitialized();
  await TimezoneHelper.initialize();

  final plugin = FlutterLocalNotificationsPlugin();
  const androidDetails = AndroidNotificationDetails(
    'daily_channel',
    'Daily Notifications',
    channelDescription: 'Daily notification channel',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );
  const iosDetails = DarwinNotificationDetails();

  await plugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );

  if (Platform.isAndroid) {
    final androidPlugin = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'daily_channel',
        'Daily Notifications',
        description: 'Daily notification channel',
        importance: Importance.high,
      ),
    );
  }

  await plugin.show(
    id,
    params?['title'] ?? 'Notification',
    params?['description'] ?? '',
    const NotificationDetails(android: androidDetails, iOS: iosDetails),
  );

  print("Alarm callback fired for ${params?['title']}");
}

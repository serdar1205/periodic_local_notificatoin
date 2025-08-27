import 'package:flutter/material.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:local_notif/ui.dart';
import 'notification_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// todo to store message and track index
  // await Hive.initFlutter();
  // await Hive.openBox('notifications');
  // await Hive.openBox('sent_index');//message

  await AndroidAlarmManager.initialize();
  await NotificationService.instance.initialize();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: NotificationSettingsPage(),
    );
  }
}

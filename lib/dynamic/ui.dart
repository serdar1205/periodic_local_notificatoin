import 'package:local_notif/dynamic/service.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'model.dart';

import 'package:flutter/services.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAndFetch();
  }

  Future<void> _initializeAndFetch() async {
    await NotificationService.instance.initialize();
    await _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    try {
      final jsonString = await rootBundle.loadString('assets/notifications.json');
      final jsonBody = json.decode(jsonString);
      final List data = jsonBody["data"];

      final notifs = data.map((e) => AppNotification.fromJson(e)).toList();

      // Auto-schedule enabled notifications
      for (final notif in notifs) {
        if (notif.isEnabled) {
          await NotificationService.instance.scheduleNotification(notif);
        }
      }

      setState(() {
        notifications = notifs;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error loading local JSON: $e");
    }
  }

  Future<void> _toggleNotification(AppNotification notif, bool value) async {
    if (value) {
      await NotificationService.instance.scheduleNotification(notif);
    } else {
      await NotificationService.instance.cancelNotification(notif.id);
    }

    setState(() {
      notif.isEnabled = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(notif.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${notif.time}\n${notif.description}"),
              isThreeLine: true,
              trailing: Switch(
                value: notif.isEnabled,
                onChanged: (value) => _toggleNotification(notif, value),
              ),
            ),
          );
        },
      ),
    );
  }
}

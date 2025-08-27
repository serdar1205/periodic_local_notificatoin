import 'package:flutter/material.dart';
import 'message_service.dart';
import 'notification_service.dart';

class NotificationSettingsPage extends StatefulWidget {
  @override
  _NotificationSettingsPageState createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _isEnabled = false;
  int _interval = 60;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    /// todo message init
    // MessageService.fetchAndStoreMessages();
  }

  Future<void> _loadPrefs() async {
    _isEnabled = await NotificationService.instance.getNotificationStatus();
    _interval = await NotificationService.instance.getNotificationInterval();
    setState(() {});
  }

  void _toggleSwitch(bool value) async {
    setState(() => _isEnabled = value);
    await NotificationService.instance.setNotificationStatus(value);

    if (value) {
      await NotificationService.instance.scheduleAlarmNotification(_interval);
    }
  }

  void _changeInterval(int? value) async {
    if (value == null) return;
    setState(() => _interval = value);
    await NotificationService.instance.setNotificationInterval(value);

    if (_isEnabled) {
      await NotificationService.instance.scheduleAlarmNotification(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notification Settings")),
      body: Column(
        children: [
          SwitchListTile(
            title: Text("Enable Notifications"),
            value: _isEnabled,
            onChanged: _toggleSwitch,
          ),
          DropdownButton<int>(
            value: _interval,
            items: const [
              DropdownMenuItem(value: 2, child: Text("Every 2 mins")),
              DropdownMenuItem(value: 60, child: Text("Every 1 hour")),
              DropdownMenuItem(value: 1440, child: Text("Every day")),
            ],
            onChanged: _changeInterval,
          ),
        ],
      ),
    );
  }
}

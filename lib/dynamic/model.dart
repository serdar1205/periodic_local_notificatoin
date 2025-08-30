class AppNotification {
  final String id;
  final String title;
  final String description;
  final String time;
  bool isEnabled;

  AppNotification({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.isEnabled,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['notification_type']['display_name'],
      description: json['notification_type']['description'],
      time: json['notification_type']['time'],
      isEnabled: json['is_enabled'],
    );
  }
}

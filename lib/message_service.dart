import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MessageService {
  static final Box messagesBox = Hive.box('notifications'); // stores messages
  static final Box sentIndexBox = Hive.box('sent_index'); // stores last sent index

  /// Fetch messages from backend and store locally
  static Future<void> fetchAndStoreMessages() async {
    final response = await http.get(Uri.parse('https://yourapi.com/messages'));
    if (response.statusCode == 200) {
      final List<dynamic> messages = jsonDecode(response.body);

      // Clear old messages and store new
      messagesBox.clear();
      for (var i = 0; i < messages.length; i++) {
        messagesBox.put(i, messages[i]['title']); // or full object if needed
      }

      // Reset sent index
      sentIndexBox.put('last_sent', -1);
    }
  }

  /// Get next message in rotation
  static String? getNextMessage() {
    if (messagesBox.isEmpty) return null;

    int lastSent = sentIndexBox.get('last_sent', defaultValue: -1)!;
    int nextIndex = (lastSent + 1) % messagesBox.length;

    sentIndexBox.put('last_sent', nextIndex);
    return messagesBox.get(nextIndex);
  }
}

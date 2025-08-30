import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class TimezoneHelper {
  static const _channel = MethodChannel('app/timezone');

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    String localTz;
    try {
      localTz = await _channel.invokeMethod<String>('getLocalTimezone') ?? 'UTC';
    } catch (e) {
      localTz = 'UTC';
    }
    tz.setLocalLocation(tz.getLocation(localTz));
    print('Local TZ: ${tz.local.name}');
  }
}

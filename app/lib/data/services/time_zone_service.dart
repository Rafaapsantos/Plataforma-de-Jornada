import 'package:flutter_timezone/flutter_timezone.dart';

class TimeZoneService {
  const TimeZoneService();

  Future<String?> deviceTimeZone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      return info.identifier.isEmpty ? null : info.identifier;
    } catch (_) {
      return null;
    }
  }
}

import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

abstract final class ZoneTime {
  static bool _ready = false;

  static void ensureInitialized() {
    if (_ready) return;
    tzdata.initializeTimeZones();
    _ready = true;
  }

  static DateTime inZone(DateTime utc, String zoneId) {
    ensureInitialized();
    try {
      return tz.TZDateTime.from(utc, tz.getLocation(zoneId));
    } catch (_) {
      return tz.TZDateTime.from(utc, tz.UTC);
    }
  }

  static DateTime fromWall(DateTime wall, String zoneId) {
    ensureInitialized();
    tz.Location location;
    try {
      location = tz.getLocation(zoneId);
    } catch (_) {
      location = tz.UTC;
    }
    return tz.TZDateTime(
      location,
      wall.year,
      wall.month,
      wall.day,
      wall.hour,
      wall.minute,
    ).toUtc();
  }

  static String time(DateTime utc, String zoneId) {
    return DateFormat('HH:mm').format(inZone(utc, zoneId));
  }

  static String city(String zoneId) {
    return zoneId.split('/').last.replaceAll('_', ' ');
  }

  static String duration(int seconds) {
    final minutes = seconds ~/ 60;
    final hours = minutes ~/ 60;
    final remainingMinutes = (minutes % 60).toString().padLeft(2, '0');
    return '${hours}h ${remainingMinutes}m';
  }
}

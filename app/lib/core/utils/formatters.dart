import 'package:intl/intl.dart';

import '../../domain/models/time_entry.dart';
import '../../enums/history_range.dart';
import '../../domain/models/history_period.dart';
import 'zone_time.dart';

abstract final class Formatters {
  static String firstName(String name) => name.split(' ').first;

  static String shortDate(String languageCode, DateTime date) {
    return toBeginningOfSentenceCase(
      DateFormat('EEE, d MMM', languageCode).format(date),
    )!;
  }

  static String longDate(String languageCode, DateTime date) {
    return toBeginningOfSentenceCase(
      DateFormat.MMMMEEEEd(languageCode).format(date),
    )!;
  }

  static String dayMonth(String languageCode, DateTime date) {
    return DateFormat.MMMd(languageCode).format(date);
  }

  static String fullDate(String languageCode, DateTime date) {
    return DateFormat.yMMMd(languageCode).format(date);
  }

  static String period(String languageCode, HistoryPeriod period) {
    return period.range == HistoryRange.month
        ? toBeginningOfSentenceCase(
            DateFormat.yMMMM(languageCode).format(period.from),
          )!
        : '${dayMonth(languageCode, period.from)} – ${dayMonth(languageCode, period.to)}';
  }

  static String clock(int hour, int minute) {
    return DateFormat('HH:mm').format(DateTime(0, 1, 1, hour, minute));
  }

  static String since(
    String languageCode,
    DateTime startedAtUtc,
    String zone,
  ) {
    return '${dayMonth(languageCode, ZoneTime.inZone(startedAtUtc, zone))}, ${ZoneTime.time(startedAtUtc, zone)}';
  }

  static String entryStamp(TimeEntry entry) {
    return '${ZoneTime.time(entry.occurredAtUtc, entry.timeZoneId)} · ${ZoneTime.city(entry.timeZoneId)}';
  }
}

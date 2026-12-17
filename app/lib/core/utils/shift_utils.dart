import '../../domain/models/shift.dart';
import '../../domain/models/shift_segment.dart';
import '../../domain/models/time_entry.dart';
import '../../domain/models/today_status.dart';
import '../../enums/entry_type.dart';
import '../../enums/segment_kind.dart';
import '../../enums/shift_state.dart';
import 'zone_time.dart';

abstract final class ShiftUtils {
  static bool isOpen(Shift shift) {
    return shift.state == ShiftState.working ||
        shift.state == ShiftState.onBreak;
  }

  static Shift? openShift(TodayStatus status) {
    for (final shift in status.shifts) {
      if (isOpen(shift)) return shift;
    }
    return null;
  }

  static List<TimeEntry> entries(TodayStatus status) {
    return [
      for (final shift in status.shifts) ...shift.entries,
    ]..sort(
      (first, second) => first.occurredAtUtc.compareTo(second.occurredAtUtc),
    );
  }

  static List<String> timeZoneIds(Shift shift) {
    final ids = <String>[];
    for (final entry in shift.entries) {
      if (!ids.contains(entry.timeZoneId)) ids.add(entry.timeZoneId);
    }
    return ids;
  }

  static String firstZone(Shift shift) {
    return shift.entries.isEmpty ? 'UTC' : shift.entries.first.timeZoneId;
  }

  static String lastZone(Shift shift) {
    return shift.entries.isEmpty ? 'UTC' : shift.entries.last.timeZoneId;
  }

  static String timeRange(Shift shift) {
    final start = ZoneTime.time(shift.startedAtUtc, firstZone(shift));
    final endedAt = shift.endedAtUtc;
    final end = endedAt == null
        ? (isOpen(shift) ? '…' : '?')
        : ZoneTime.time(endedAt, lastZone(shift));
    return '$start – $end';
  }

  static List<ShiftSegment> segments(Shift shift, DateTime nowUtc) {
    final entries = shift.entries;
    final result = <ShiftSegment>[];
    for (var index = 0; index < entries.length; index++) {
      final kind = switch (entries[index].type) {
        EntryType.clockIn || EntryType.breakEnd => SegmentKind.working,
        EntryType.breakStart => SegmentKind.onBreak,
        EntryType.clockOut => null,
      };
      if (kind == null) continue;
      final start = entries[index].occurredAtUtc;
      final end = index + 1 < entries.length
          ? entries[index + 1].occurredAtUtc
          : (isOpen(shift) ? nowUtc : start);
      final seconds = end.difference(start).inSeconds;
      if (seconds > 0) result.add(ShiftSegment(kind: kind, seconds: seconds));
    }
    return result;
  }
}

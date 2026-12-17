import '../../enums/entry_type.dart';

class TimeEntry {
  final String id;
  final EntryType type;
  final DateTime occurredAtUtc;
  final String timeZoneId;
  final String? note;

  const TimeEntry({
    required this.id,
    required this.type,
    required this.occurredAtUtc,
    required this.timeZoneId,
    this.note,
  });

  factory TimeEntry.fromJson(Map<String, Object?> json) {
    return TimeEntry(
      id: json['id'] as String,
      type: EntryType.fromValue(json['type'] as String?),
      occurredAtUtc: DateTime.parse(json['occurredAtUtc'] as String),
      timeZoneId: json['timeZoneId'] as String,
      note: json['note'] as String?,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'type': type.value,
      'occurredAtUtc': occurredAtUtc.toUtc().toIso8601String(),
      'timeZoneId': timeZoneId,
      'note': note,
    };
  }
}

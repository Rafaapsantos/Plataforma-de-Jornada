import '../../enums/entry_type.dart';

class AdjustmentRequest {
  final String shiftId;
  final String? entryId;
  final EntryType type;
  final DateTime requestedAtUtc;
  final String timeZoneId;
  final String reason;

  const AdjustmentRequest({
    required this.shiftId,
    required this.entryId,
    required this.type,
    required this.requestedAtUtc,
    required this.timeZoneId,
    required this.reason,
  });

  factory AdjustmentRequest.fromJson(Map<String, Object?> json) {
    return AdjustmentRequest(
      shiftId: json['shiftId'] as String,
      entryId: json['timeEntryId'] as String?,
      type: EntryType.fromValue(json['type'] as String?),
      requestedAtUtc: DateTime.parse(json['requestedAtUtc'] as String),
      timeZoneId: json['timeZoneId'] as String,
      reason: json['reason'] as String,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'shiftId': shiftId,
      'timeEntryId': ?entryId,
      'type': type.value,
      'requestedAtUtc': requestedAtUtc.toUtc().toIso8601String(),
      'timeZoneId': timeZoneId,
      'reason': reason,
    };
  }
}

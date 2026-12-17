import 'package:intl/intl.dart';

import '../../enums/adjustment_status.dart';
import '../../enums/entry_type.dart';

class Adjustment {
  final String id;
  final String userId;
  final String userName;
  final String shiftId;
  final DateTime workDate;

  final String? timeEntryId;
  final EntryType type;
  final DateTime? currentAtUtc;
  final String? currentTimeZoneId;
  final DateTime requestedAtUtc;
  final String timeZoneId;
  final String reason;
  final AdjustmentStatus status;
  final DateTime createdAtUtc;
  final String? decidedByName;
  final DateTime? decidedAtUtc;

  const Adjustment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.shiftId,
    required this.workDate,
    required this.timeEntryId,
    required this.type,
    required this.currentAtUtc,
    required this.currentTimeZoneId,
    required this.requestedAtUtc,
    required this.timeZoneId,
    required this.reason,
    required this.status,
    required this.createdAtUtc,
    required this.decidedByName,
    required this.decidedAtUtc,
  });

  factory Adjustment.fromJson(Map<String, Object?> json) {
    return Adjustment(
      id: json['id'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      shiftId: json['shiftId'] as String,
      workDate: DateTime.parse(json['workDate'] as String),
      timeEntryId: json['timeEntryId'] as String?,
      type: EntryType.fromValue(json['type'] as String?),
      currentAtUtc: DateTime.tryParse(json['currentAtUtc'] as String? ?? ''),
      currentTimeZoneId: json['currentTimeZoneId'] as String?,
      requestedAtUtc: DateTime.parse(json['requestedAtUtc'] as String),
      timeZoneId: json['timeZoneId'] as String,
      reason: json['reason'] as String,
      status: AdjustmentStatus.fromValue(json['status'] as String?),
      createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      decidedByName: json['decidedByName'] as String?,
      decidedAtUtc: DateTime.tryParse(json['decidedAtUtc'] as String? ?? ''),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'shiftId': shiftId,
      'workDate': DateFormat('yyyy-MM-dd').format(workDate),
      'timeEntryId': timeEntryId,
      'type': type.value,
      'currentAtUtc': currentAtUtc?.toUtc().toIso8601String(),
      'currentTimeZoneId': currentTimeZoneId,
      'requestedAtUtc': requestedAtUtc.toUtc().toIso8601String(),
      'timeZoneId': timeZoneId,
      'reason': reason,
      'status': status.value,
      'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
      'decidedByName': decidedByName,
      'decidedAtUtc': decidedAtUtc?.toUtc().toIso8601String(),
    };
  }
}

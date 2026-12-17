import '../../enums/entry_type.dart';
import '../../enums/shift_state.dart';

class TeamMember {
  final String userId;
  final String name;
  final String timeZoneId;
  final ShiftState? currentState;
  final int workedSeconds;
  final EntryType? lastType;
  final DateTime? lastAtUtc;
  final String? lastTimeZoneId;
  final bool isLongShift;
  final int pendingAdjustments;

  const TeamMember({
    required this.userId,
    required this.name,
    required this.timeZoneId,
    required this.currentState,
    required this.workedSeconds,
    required this.lastType,
    required this.lastAtUtc,
    required this.lastTimeZoneId,
    required this.isLongShift,
    required this.pendingAdjustments,
  });

  factory TeamMember.fromJson(Map<String, Object?> json) {
    return TeamMember(
      userId: json['userId'] as String,
      name: json['name'] as String,
      timeZoneId: json['timeZoneId'] as String,
      currentState: json['currentState'] == null
          ? null
          : ShiftState.fromValue(json['currentState'] as String),
      workedSeconds: (json['workedSeconds'] as num).toInt(),
      lastType: json['lastType'] == null
          ? null
          : EntryType.fromValue(json['lastType'] as String),
      lastAtUtc: DateTime.tryParse(json['lastAtUtc'] as String? ?? ''),
      lastTimeZoneId: json['lastTimeZoneId'] as String?,
      isLongShift: json['isLongShift'] as bool,
      pendingAdjustments: (json['pendingAdjustments'] as num).toInt(),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'userId': userId,
      'name': name,
      'timeZoneId': timeZoneId,
      'currentState': currentState?.value,
      'workedSeconds': workedSeconds,
      'lastType': lastType?.value,
      'lastAtUtc': lastAtUtc?.toUtc().toIso8601String(),
      'lastTimeZoneId': lastTimeZoneId,
      'isLongShift': isLongShift,
      'pendingAdjustments': pendingAdjustments,
    };
  }
}

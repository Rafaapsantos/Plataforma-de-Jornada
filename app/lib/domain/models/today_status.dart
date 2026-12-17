import '../../enums/entry_type.dart';
import '../../enums/shift_state.dart';
import 'shift.dart';

class TodayStatus {
  final ShiftState? currentState;
  final List<EntryType> allowedActions;
  final bool needsConfirmation;
  final int workedSeconds;
  final List<Shift> shifts;

  const TodayStatus({
    required this.currentState,
    required this.allowedActions,
    required this.needsConfirmation,
    required this.workedSeconds,
    required this.shifts,
  });

  factory TodayStatus.fromJson(Map<String, Object?> json) {
    return TodayStatus(
      currentState: json['currentState'] == null
          ? null
          : ShiftState.fromValue(json['currentState'] as String),
      allowedActions: [
        for (final action in json['allowedActions'] as List<Object?>)
          EntryType.fromValue(action as String),
      ],
      needsConfirmation: json['needsConfirmation'] as bool,
      workedSeconds: (json['workedSeconds'] as num).toInt(),
      shifts: [
        for (final shift in json['shifts'] as List<Object?>)
          Shift.fromJson(shift as Map<String, Object?>),
      ],
    );
  }

  Map<String, Object?> toJson() {
    return {
      'currentState': currentState?.value,
      'allowedActions': [for (final action in allowedActions) action.value],
      'needsConfirmation': needsConfirmation,
      'workedSeconds': workedSeconds,
      'shifts': [for (final shift in shifts) shift.toJson()],
    };
  }
}

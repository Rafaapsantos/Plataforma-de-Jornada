import 'package:intl/intl.dart';

import '../../enums/shift_state.dart';
import 'time_entry.dart';

class Shift {
  final String id;
  final DateTime workDate;
  final ShiftState state;
  final DateTime startedAtUtc;
  final DateTime? endedAtUtc;
  final int workedSeconds;
  final bool isLongShift;
  final List<TimeEntry> entries;

  const Shift({
    required this.id,
    required this.workDate,
    required this.state,
    required this.startedAtUtc,
    required this.endedAtUtc,
    required this.workedSeconds,
    required this.isLongShift,
    required this.entries,
  });

  factory Shift.fromJson(Map<String, Object?> json) {
    return Shift(
      id: json['id'] as String,
      workDate: DateTime.parse(json['workDate'] as String),
      state: ShiftState.fromValue(json['state'] as String?),
      startedAtUtc: DateTime.parse(json['startedAtUtc'] as String),
      endedAtUtc: DateTime.tryParse(json['endedAtUtc'] as String? ?? ''),
      workedSeconds: (json['workedSeconds'] as num).toInt(),
      isLongShift: json['isLongShift'] as bool,
      entries: [
        for (final entry in json['entries'] as List<Object?>)
          TimeEntry.fromJson(entry as Map<String, Object?>),
      ],
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'workDate': DateFormat('yyyy-MM-dd').format(workDate),
      'state': state.value,
      'startedAtUtc': startedAtUtc.toUtc().toIso8601String(),
      'endedAtUtc': endedAtUtc?.toUtc().toIso8601String(),
      'workedSeconds': workedSeconds,
      'isLongShift': isLongShift,
      'entries': [for (final entry in entries) entry.toJson()],
    };
  }
}

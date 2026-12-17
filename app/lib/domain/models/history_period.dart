import '../../enums/history_range.dart';

class HistoryPeriod {
  final HistoryRange range;
  final DateTime from;
  final DateTime to;

  const HistoryPeriod({
    required this.range,
    required this.from,
    required this.to,
  });

  factory HistoryPeriod.fromJson(Map<String, Object?> json) {
    return HistoryPeriod(
      range: HistoryRange.values.byName(json['range'] as String),
      from: DateTime.parse(json['from'] as String),
      to: DateTime.parse(json['to'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'range': range.name,
      'from': from.toIso8601String(),
      'to': to.toIso8601String(),
    };
  }
}

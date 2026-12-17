import '../../enums/segment_kind.dart';

class ShiftSegment {
  final SegmentKind kind;
  final int seconds;

  const ShiftSegment({required this.kind, required this.seconds});

  factory ShiftSegment.fromJson(Map<String, Object?> json) {
    return ShiftSegment(
      kind: SegmentKind.values.byName(json['kind'] as String),
      seconds: (json['seconds'] as num).toInt(),
    );
  }

  Map<String, Object?> toJson() => {'kind': kind.name, 'seconds': seconds};
}

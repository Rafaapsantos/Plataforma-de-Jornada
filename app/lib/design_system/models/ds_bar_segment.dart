import '../../enums/ds_bar_kind.dart';

class DsBarSegment {
  final DsBarKind kind;
  final int weight;

  const DsBarSegment(this.kind, this.weight);

  factory DsBarSegment.fromJson(Map<String, Object?> json) {
    return DsBarSegment(
      DsBarKind.values.byName(json['kind'] as String),
      json['weight'] as int,
    );
  }

  Map<String, Object?> toJson() => {'kind': kind.name, 'weight': weight};
}

import '../../enums/ds_button_variant.dart';

class DsDialogAction<T> {
  final String label;
  final T value;
  final DsButtonVariant variant;

  const DsDialogAction(
    this.label,
    this.value, {
    this.variant = DsButtonVariant.secondary,
  });

  factory DsDialogAction.fromJson(Map<String, Object?> json) {
    return DsDialogAction(
      json['label'] as String,
      json['value'] as T,
      variant: DsButtonVariant.values.byName(json['variant'] as String),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'label': label,
      'value': value,
      'variant': variant.name,
    };
  }
}

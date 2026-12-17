import '../../enums/ds_snackbar_kind.dart';

class DsSnackbarData {
  final DsSnackbarKind kind;
  final String title;
  final String message;
  final String actionLabel;

  const DsSnackbarData({
    required this.kind,
    required this.title,
    required this.message,
    required this.actionLabel,
  });

  factory DsSnackbarData.fromJson(Map<String, Object?> json) {
    return DsSnackbarData(
      kind: DsSnackbarKind.values.byName(json['kind'] as String),
      title: json['title'] as String,
      message: json['message'] as String,
      actionLabel: json['actionLabel'] as String,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'kind': kind.name,
      'title': title,
      'message': message,
      'actionLabel': actionLabel,
    };
  }
}

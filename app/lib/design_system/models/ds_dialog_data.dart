import '../../enums/ds_dialog_tone.dart';
import 'ds_dialog_action.dart';

class DsDialogData<T> {
  final DsDialogTone tone;
  final String title;
  final String message;
  final List<DsDialogAction<T>> actions;
  final bool dismissible;

  const DsDialogData({
    required this.tone,
    required this.title,
    required this.message,
    required this.actions,
    this.dismissible = true,
  });

  factory DsDialogData.fromJson(Map<String, Object?> json) {
    return DsDialogData(
      tone: DsDialogTone.values.byName(json['tone'] as String),
      title: json['title'] as String,
      message: json['message'] as String,
      actions: [
        for (final action in json['actions'] as List<Object?>)
          DsDialogAction<T>.fromJson(action as Map<String, Object?>),
      ],
      dismissible: json['dismissible'] as bool,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'tone': tone.name,
      'title': title,
      'message': message,
      'actions': [for (final action in actions) action.toJson()],
      'dismissible': dismissible,
    };
  }
}

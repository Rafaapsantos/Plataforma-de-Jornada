import 'package:flutter/material.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../enums/app_error.dart';

class PreferencesViewModel extends ChangeNotifier {
  final SettingsRepository _settings;

  PreferencesViewModel(this._settings);

  Locale? get locale => _settings.locale;
  ThemeMode get themeMode => _settings.themeMode;

  Future<AppError?> setLanguage(String code) async {
    try {
      await _settings.setLanguage(code);
      notifyListeners();
      return null;
    } on AppException catch (exception) {
      return exception.error;
    }
  }

  Future<AppError?> setThemeMode(ThemeMode mode) async {
    try {
      await _settings.setThemeMode(mode);
      notifyListeners();
      return null;
    } on AppException catch (exception) {
      return exception.error;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_exception.dart';
import '../../enums/app_error.dart';

class SettingsRepository {
  SettingsRepository(this._preferences) {
    final code = _preferences.getString(_languageKey);
    locale = code == null ? null : Locale(code);
    themeMode =
        ThemeMode.values.asNameMap()[_preferences.getString(_themeKey)] ??
        ThemeMode.system;
  }
  static const _languageKey = 'language';
  static const _themeKey = 'theme';
  final SharedPreferences _preferences;
  Locale? locale;
  ThemeMode themeMode = ThemeMode.system;

  Future<void> setLanguage(String code) async {
    try {
      await _preferences.setString(_languageKey, code);
      locale = Locale(code);
    } catch (_) {
      throw const AppException(AppError.unexpected);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      await _preferences.setString(_themeKey, mode.name);
      themeMode = mode;
    } catch (_) {
      throw const AppException(AppError.unexpected);
    }
  }
}

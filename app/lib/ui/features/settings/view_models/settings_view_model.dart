import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/foundation.dart';

import '../../../core/view_models/preferences_view_model.dart';
import '../../../core/view_models/session_view_model.dart';
import '../../../../domain/models/user.dart';
import '../../../../enums/app_error.dart';

class SettingsViewModel extends ChangeNotifier {
  final SessionViewModel _session;
  final PreferencesViewModel _preferences;

  SettingsViewModel(this._session, this._preferences) {
    _preferences.addListener(notifyListeners);
  }

  User? get user => _session.user;

  ThemeMode get themeMode => _preferences.themeMode;

  Future<AppError?> setLanguage(String code) => _preferences.setLanguage(code);

  Future<AppError?> setThemeMode(ThemeMode mode) {
    return _preferences.setThemeMode(mode);
  }

  Future<AppError?> signOut() => _session.signOut();

  @override
  void dispose() {
    _preferences.removeListener(notifyListeners);
    super.dispose();
  }
}

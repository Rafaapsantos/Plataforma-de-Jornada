import 'package:flutter/foundation.dart';

import '../../../../data/repositories/company_repository.dart';
import '../../../../domain/models/company.dart';
import '../../../core/view_models/preferences_view_model.dart';
import '../../../core/view_models/session_view_model.dart';
import '../../../../domain/models/app_exception.dart';
import '../../../../enums/app_error.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._session, this._preferences, this._companies);

  final SessionViewModel _session;
  final PreferencesViewModel _preferences;
  final CompanyRepository _companies;
  Company? _company;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _disposed = false;

  Company? get company => _company;

  bool get isLoading => _isLoading;

  bool get obscurePassword => _obscurePassword;

  Future<void> init() async {
    try {
      _company = await _companies.current();
    } catch (_) {
      _company = null;
    }
    if (!_disposed) notifyListeners();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<void> setLanguage(String code) => _preferences.setLanguage(code);

  Future<AppError?> signIn(String email, String password) async {
    if (_isLoading) return null;
    _setLoading(true);
    try {
      await _session.signIn(email.trim(), password);
      return null;
    } on AppException catch (exception) {
      return exception.error;
    } catch (_) {
      return AppError.unexpected;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;

    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

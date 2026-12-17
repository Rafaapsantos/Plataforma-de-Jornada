import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/user.dart';
import '../../../enums/app_error.dart';

class SessionViewModel extends ChangeNotifier {
  final AuthRepository _auth;

  SessionViewModel(this._auth);

  User? get user => _auth.user;

  Future<void> restore() async {
    await _auth.restoreSession();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signIn(email, password);
    notifyListeners();
  }

  Future<AppError?> signOut() async {
    try {
      await _auth.signOut();
      notifyListeners();
      return null;
    } on AppException catch (exception) {
      return exception.error;
    }
  }
}

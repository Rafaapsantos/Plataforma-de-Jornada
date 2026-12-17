import 'package:dio/dio.dart';

import '../../core/network/api_errors.dart';
import '../../domain/models/app_exception.dart';
import '../../domain/models/user.dart';
import '../../enums/app_error.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

class AuthRepository {
  final AuthService _service;
  final TokenStorage _tokens;
  User? user;

  AuthRepository(this._service, this._tokens);

  Future<void> restoreSession() async {
    try {
      final token = await _tokens.read();
      if (token == null) return;
      user = await _service.me();
    } on DioException catch (exception) {
      if (mapDioError(exception).error == AppError.unauthorized) {
        await _tokens.delete();
      }
    } catch (_) {
      user = null;
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      final session = await _service.login(email, password);
      await _tokens.write(session.token);
      user = session.user;
    } on DioException catch (exception) {
      throw mapDioError(exception);
    } catch (_) {
      throw const AppException(AppError.unexpected);
    }
  }

  Future<void> signOut() async {
    try {
      await _service.logout();
    } on DioException catch (_) {}

    try {
      await _tokens.delete();
      user = null;
    } catch (_) {
      throw const AppException(AppError.unexpected);
    }
  }
}

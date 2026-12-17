import 'package:dio/dio.dart';

import '../../domain/models/login_response.dart';
import '../../domain/models/user.dart';

class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  Future<LoginResponse> login(String email, String password) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return LoginResponse.fromJson(response.data!);
  }

  Future<void> logout() => _dio.post<void>('/auth/logout');

  Future<User> me() async {
    final response = await _dio.get<Map<String, Object?>>('/me');
    return User.fromJson(response.data!);
  }
}

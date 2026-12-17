import 'package:dio/dio.dart';

import '../../data/services/token_storage.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;
  final String Function() languageCode;
  final Future<void> Function() onUnauthorized;

  AuthInterceptor({
    required this.tokenStorage,
    required this.languageCode,
    required this.onUnauthorized,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStorage.read();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    options.headers['Accept-Language'] = languageCode();
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final path = err.requestOptions.path;
    final isSessionRoute = path == '/auth/login' || path == '/auth/logout';
    if (err.response?.statusCode == 401 && !isSessionRoute) {
      await onUnauthorized();
    }
    handler.next(err);
  }
}

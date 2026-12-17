import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  static const _fromEnvironment = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_fromEnvironment.isNotEmpty) return _fromEnvironment;
    final androidDevice =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return androidDevice ? 'http://10.0.2.2:5011' : 'http://localhost:5011';
  }
}

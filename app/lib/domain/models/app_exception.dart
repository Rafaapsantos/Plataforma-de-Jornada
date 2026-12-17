import '../../enums/app_error.dart';

class AppException implements Exception {
  final AppError error;

  const AppException(this.error);

  @override
  String toString() => 'AppException(${error.name})';
}

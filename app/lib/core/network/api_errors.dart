import 'package:dio/dio.dart';

import '../../domain/models/app_exception.dart';
import '../../enums/app_error.dart';

const _codes = {
  'invalid_sequence': AppError.invalidSequence,
  'long_shift_confirmation_required': AppError.longShiftConfirmationRequired,
  'confirmation_not_needed': AppError.confirmationNotNeeded,
  'concurrent_update': AppError.concurrentUpdate,
  'invalid_period': AppError.invalidPeriod,
  'invalid_adjustment': AppError.invalidAdjustment,
  'no_approver': AppError.noApprover,
  'duplicate_adjustment': AppError.duplicateAdjustment,
  'adjustment_not_found': AppError.adjustmentNotFound,
  'adjustment_not_allowed': AppError.adjustmentNotAllowed,
  'adjustment_already_decided': AppError.adjustmentAlreadyDecided,
};

AppException mapDioError(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const AppException(AppError.network);
    default:
  }
  if (exception.response?.statusCode == 429) {
    return const AppException(AppError.tooManyAttempts);
  }
  if (exception.response?.statusCode == 401) {
    final error = exception.requestOptions.path == '/auth/login'
        ? AppError.invalidCredentials
        : AppError.unauthorized;
    return AppException(error);
  }

  final body = exception.response?.data;
  final code = body is Map ? body['code'] : null;
  return AppException(_codes[code] ?? AppError.unexpected);
}

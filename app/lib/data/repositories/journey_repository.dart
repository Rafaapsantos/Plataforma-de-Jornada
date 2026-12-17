import 'package:dio/dio.dart';

import '../../core/network/api_errors.dart';
import '../../domain/models/shift.dart';
import '../../domain/models/today_status.dart';
import '../../enums/entry_type.dart';
import '../services/journey_service.dart';
import '../services/time_zone_service.dart';
import 'auth_repository.dart';

class JourneyRepository {
  final JourneyService _service;
  final TimeZoneService _timeZone;
  final AuthRepository _auth;

  JourneyRepository(this._service, this._timeZone, this._auth);

  Future<String> _zone() async {
    return await _timeZone.deviceTimeZone() ?? _auth.user?.timeZoneId ?? 'UTC';
  }

  Future<TodayStatus> today() async {
    try {
      final zone = await _zone();
      return await _service.today(zone);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<TodayStatus> register(EntryType type) async {
    try {
      final zone = await _zone();
      return await _service.register(type, zone);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<TodayStatus> continueWorking() async {
    try {
      final zone = await _zone();
      return await _service.continueWorking(zone);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<TodayStatus> forgotClockOut() async {
    try {
      final zone = await _zone();
      return await _service.forgotClockOut(zone);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<List<Shift>> history(DateTime from, DateTime to) async {
    try {
      return await _service.history(from, to);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }
}

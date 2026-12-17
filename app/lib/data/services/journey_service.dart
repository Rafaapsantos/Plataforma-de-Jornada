import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../domain/models/shift.dart';
import '../../domain/models/today_status.dart';
import '../../enums/entry_type.dart';

class JourneyService {
  final Dio _dio;

  JourneyService(this._dio);

  Future<TodayStatus> today(String timeZoneId) async {
    final response = await _dio.get<Map<String, Object?>>(
      '/time-entries/today',
      queryParameters: {'timeZoneId': timeZoneId},
    );
    return TodayStatus.fromJson(response.data!);
  }

  Future<TodayStatus> register(EntryType type, String timeZoneId) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/time-entries',
      data: {'type': type.value, 'timeZoneId': timeZoneId},
    );
    return TodayStatus.fromJson(response.data!);
  }

  Future<TodayStatus> continueWorking(String timeZoneId) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/shifts/current/continue',
      data: {'timeZoneId': timeZoneId},
    );
    return TodayStatus.fromJson(response.data!);
  }

  Future<TodayStatus> forgotClockOut(String timeZoneId) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/shifts/current/forgot',
      data: {'timeZoneId': timeZoneId},
    );
    return TodayStatus.fromJson(response.data!);
  }

  Future<List<Shift>> history(DateTime from, DateTime to) async {
    final response = await _dio.get<List<Object?>>(
      '/time-entries',
      queryParameters: {
        'from': DateFormat('yyyy-MM-dd').format(from),
        'to': DateFormat('yyyy-MM-dd').format(to),
      },
    );
    return [
      for (final json in response.data!)
        Shift.fromJson(json as Map<String, Object?>),
    ];
  }
}

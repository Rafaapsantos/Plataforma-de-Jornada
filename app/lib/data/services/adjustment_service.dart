import 'package:dio/dio.dart';

import '../../domain/models/adjustment.dart';
import '../../domain/models/adjustment_request.dart';
import '../../domain/models/team_member.dart';

class AdjustmentService {
  final Dio _dio;

  AdjustmentService(this._dio);

  Future<List<Adjustment>> mine() async {
    final response = await _dio.get<List<Object?>>('/adjustments');
    return _adjustments(response.data!);
  }

  Future<List<Adjustment>> forReview() async {
    final response = await _dio.get<List<Object?>>('/adjustments/review');
    return _adjustments(response.data!);
  }

  Future<Adjustment> request(AdjustmentRequest request) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/adjustments',
      data: request.toJson(),
    );
    return Adjustment.fromJson(response.data!);
  }

  Future<Adjustment> decide(String id, {required bool approve}) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/adjustments/$id/decision',
      data: {'approve': approve},
    );
    return Adjustment.fromJson(response.data!);
  }

  Future<List<TeamMember>> team() async {
    final response = await _dio.get<List<Object?>>('/team/today');
    return [
      for (final json in response.data!)
        TeamMember.fromJson(json as Map<String, Object?>),
    ];
  }

  List<Adjustment> _adjustments(List<Object?> data) {
    return [
      for (final json in data)
        Adjustment.fromJson(json as Map<String, Object?>),
    ];
  }
}

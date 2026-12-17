import 'package:dio/dio.dart';

import '../../core/network/api_errors.dart';
import '../../domain/models/adjustment.dart';
import '../../domain/models/adjustment_request.dart';
import '../../domain/models/team_member.dart';
import '../services/adjustment_service.dart';

class AdjustmentRepository {
  final AdjustmentService _service;

  AdjustmentRepository(this._service);

  Future<List<Adjustment>> mine() async {
    try {
      return await _service.mine();
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<List<Adjustment>> forReview() async {
    try {
      return await _service.forReview();
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<List<TeamMember>> team() async {
    try {
      return await _service.team();
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<Adjustment> request(AdjustmentRequest request) async {
    try {
      return await _service.request(request);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }

  Future<Adjustment> decide(String id, {required bool approve}) async {
    try {
      return await _service.decide(id, approve: approve);
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }
}

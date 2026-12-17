import 'package:dio/dio.dart';

import '../../domain/models/company.dart';

class CompanyService {
  final Dio _dio;

  CompanyService(this._dio);

  Future<Company> current() async {
    final response = await _dio.get<Map<String, Object?>>('/company');
    return Company.fromJson(response.data!);
  }
}

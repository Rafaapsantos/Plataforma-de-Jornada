import 'package:dio/dio.dart';

import '../../core/network/api_errors.dart';
import '../../domain/models/company.dart';
import '../services/company_service.dart';

class CompanyRepository {
  final CompanyService _service;

  CompanyRepository(this._service);

  Future<Company> current() async {
    try {
      return await _service.current();
    } on DioException catch (exception) {
      throw mapDioError(exception);
    }
  }
}

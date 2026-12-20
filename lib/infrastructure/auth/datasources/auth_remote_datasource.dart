import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource(this._apiClient);

  Future<Response?> loginCheck({
    required String userName,
    required String password,
  }) {
    return _apiClient.post(
      endPoint: ApiEndpoints.loginCheck,
      data: {
        'userName': userName,
        'password': password,
      },
    );
  }

  Future<Response> validateCompanyCode(String code) {
    return _apiClient.get(
      endPoint: '${ApiConfig.getCompanyUrl}?CompanyCode=$code',
    );
  }

  Future<Response> getCompanyDetails() {
    return _apiClient.get(endPoint: ApiEndpoints.getCompany);
  }
}

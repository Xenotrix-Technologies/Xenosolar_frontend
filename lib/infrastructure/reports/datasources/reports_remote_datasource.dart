import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class ReportsRemoteDataSource {
  final ApiClient _apiClient;

  ReportsRemoteDataSource(this._apiClient);

  Future<Response> fetchReport(
    String endPoint, {
    Map<String, dynamic>? queryParameters,
  }) =>
      _apiClient.get(endPoint: endPoint, queryParameters: queryParameters);
}

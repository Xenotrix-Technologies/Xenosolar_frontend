import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class FormsRemoteDataSource {
  final ApiClient _apiClient;

  FormsRemoteDataSource(this._apiClient);

  Future<Response> searchDepartments() => _apiClient.get(
      endPoint: '${ApiEndpoints.searchDepartment}?Search_department=');

  Future<Response> getCustomFields() =>
      _apiClient.get(endPoint: ApiEndpoints.getCustomField);

  Future<Response> searchFormData({String name = ''}) => _apiClient.get(
      endPoint: '${ApiEndpoints.searchFormData}?Form_Name=$name');

  Future<Response?> saveFormData(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveFormData, data: payload);

  Future<Response> getFormDataDetails(Map<String, dynamic> queryParams) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getFormDataDetails,
        queryParameters: queryParams,
      );

  Future<Response?> saveTaskFormData(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveTaskFormData, data: payload);

  Future<Response> getFormPrintPdf(Map<String, dynamic> queryParams) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getFormPrintPdf,
        queryParameters: queryParams,
        returnBytes: true,
      );
}

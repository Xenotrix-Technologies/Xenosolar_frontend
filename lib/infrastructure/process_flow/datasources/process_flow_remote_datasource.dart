import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class ProcessFlowRemoteDataSource {
  final ApiClient _apiClient;

  ProcessFlowRemoteDataSource(this._apiClient);

  Future<Response> getProcessFlowData() =>
      _apiClient.get(endPoint: ApiEndpoints.getProcessFlowData);

  Future<Response> getAllProcessFlow() =>
      _apiClient.get(endPoint: ApiEndpoints.getAllProcessFlow);

  Future<Response> getProcessFlowById(int flowId) =>
      _apiClient.get(endPoint: '${ApiEndpoints.getProcessFlowById}/$flowId');

  Future<Response> getTaskTypeByDepartment(int departmentId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getTaskTypeByDepartment}/$departmentId');

  Future<Response?> deleteProcessFlowById(int flowId) => _apiClient.post(
      endPoint: ApiEndpoints.deleteProcessFlowById,
      data: {'Flow_Id': flowId});

  Future<Response?> saveProcessFlow(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveProcessFlow, data: payload);
}

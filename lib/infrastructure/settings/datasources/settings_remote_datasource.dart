import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class SettingsRemoteDataSource {
  final ApiClient _apiClient;

  SettingsRemoteDataSource(this._apiClient);

  Future<Response> get(String endPoint, {Map<String, dynamic>? query}) =>
      _apiClient.get(endPoint: endPoint, queryParameters: query);

  Future<Response?> post(String endPoint, Map<String, dynamic> data) =>
      _apiClient.post(endPoint: endPoint, data: data);

  Future<Response?> delete(String endPoint) =>
      _apiClient.delete(endPoint: endPoint);

  Future<Response> getCompanyDetails() =>
      _apiClient.get(endPoint: ApiEndpoints.getCompany);

  Future<Response?> saveCompany(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveCompany, data: payload);

  Future<Response> searchUsers({String query = ''}) => _apiClient.get(
      endPoint: ApiEndpoints.searchUser,
      queryParameters: {'user_Details_Name': query});

  Future<Response?> saveUser(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.addUser, data: payload);

  Future<Response?> deleteUser(String userId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteUser}/$userId');

  Future<Response?> saveMenuPermission(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveMenuPermission, data: payload);
}

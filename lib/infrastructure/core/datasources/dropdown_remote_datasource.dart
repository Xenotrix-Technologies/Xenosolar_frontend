import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class DropDownRemoteDataSource {
  final ApiClient _apiClient;

  DropDownRemoteDataSource(this._apiClient);

  Future<Response> getEnquirySources() => _apiClient.get(
      endPoint: '${ApiEndpoints.enquirySource}?Enquiry_Source_Name=');

  Future<Response> getUserEnquirySource(String userId) =>
      _apiClient.get(endPoint: '${ApiEndpoints.getUserEnquirySource}/$userId');

  Future<Response> getEnquiryFor() =>
      _apiClient.get(endPoint: '${ApiEndpoints.enquiryFor}?Enquiry_For_Name=');

  Future<Response> getUserEnquiryFor(String userId) =>
      _apiClient.get(endPoint: '${ApiEndpoints.getUserEnquiryFor}/$userId');

  Future<Response> getUserDetails() => _apiClient.get(
        endPoint: ApiEndpoints.searchUserDetails,
        queryParameters: {'user_Details_Name': ''},
      );

  Future<Response> getStatus(String viewId) {
    final endPoint = viewId.isNotEmpty
        ? '${ApiEndpoints.searchStatus}?status_Name=&ViewIn_Id=$viewId&Page_Index=1&PageSize=1000'
        : '${ApiEndpoints.searchStatus}?status_Name=&Page_Index=1&PageSize=1000';
    return _apiClient.get(endPoint: endPoint);
  }

  Future<Response> getFollowUpStatusCustomer() => _apiClient.get(
        endPoint:
            '${ApiEndpoints.getFollowUpStatusCustomer}?status_Name=&Page_Index=1&PageSize=1000',
      );

  Future<Response> getTaskTypes({String enquiryForId = '0'}) => _apiClient.get(
        endPoint: ApiEndpoints.searchTaskType,
        queryParameters: {
          'Task_Type_Name': '',
          'Enquiry_For_Id': enquiryForId,
        },
      );

  Future<Response> getStatusByTaskTypeId(String taskTypeId, String viewInId) =>
      _apiClient.get(
        endPoint: '${ApiEndpoints.getStatusByTaskTypeId}/$taskTypeId/$viewInId',
      );

  Future<Response> getAmcStatuses() => _apiClient.get(
        endPoint: ApiEndpoints.searchAMCStatus,
        queryParameters: {'amc_status_Name': ''},
      );

  Future<Response> getDocumentTypes({String searchQuery = ''}) =>
      _apiClient.get(
        endPoint: ApiEndpoints.searchDocumentType,
        queryParameters: {'Document_Type_Name': searchQuery},
      );

  Future<Response> getLocations() => _apiClient.get(
        endPoint: ApiEndpoints.getLocation,
        queryParameters: {'Location_Name': ''},
      );

  Future<Response> getDistricts() =>
      _apiClient.get(endPoint: ApiEndpoints.getDistricts);

  Future<Response> getAmcDurations() =>
      _apiClient.get(endPoint: ApiEndpoints.amcDuration);

  Future<Response> getAmcIntervals() =>
      _apiClient.get(endPoint: ApiEndpoints.amcInterval);
}

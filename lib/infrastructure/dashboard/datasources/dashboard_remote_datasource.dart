import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class DashboardRemoteDataSource {
  final ApiClient _apiClient;

  DashboardRemoteDataSource(this._apiClient);

  Future<Response> fetchDashBoardTaskData() =>
      _apiClient.get(endPoint: ApiEndpoints.fetchDashBoardTaskData);

  Future<Response> getTaskInfoDashBoard({
    required int pageIndex1,
    required int pageIndex2,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getTaskInfoDashBoard,
        queryParameters: {
          'Page_Index1': pageIndex1,
          'Page_Index2': pageIndex2,
          'Is_Task_Created': '1',
        },
      );

  Future<Response> getLeadConversionChartData({
    required String fromDate,
    required String toDate,
    required int userId,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.enquirySourceConversionReport,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': fromDate.isNotEmpty ? '1' : '0',
          'User': userId,
        },
      );

  Future<Response> getLeadProgressionReport({
    required String fromDate,
    required String toDate,
    required int userId,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.leadProgressReport,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': fromDate.isNotEmpty ? '1' : '0',
          'User': userId,
        },
      );

  Future<Response> getLeadEnquiryReport({
    required String fromDate,
    required String toDate,
    required int userId,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.leadEnquiryReport,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': fromDate.isNotEmpty ? '1' : '0',
          'User': userId,
        },
      );

  Future<Response> getFollowUpSummary() => _apiClient.get(
        endPoint: ApiEndpoints.followUpSummary,
        queryParameters: {'User': ''},
      );

  Future<Response> getTaskAllocationSummary({
    required DateTime fromDate,
    required DateTime toDate,
    required bool isFilter,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.taskAllocationSummary,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': isFilter ? '1' : '0',
        },
      );

  Future<Response> getDashBoardCount({
    required DateTime fromDate,
    required DateTime toDate,
    required bool isFilter,
    String? keyword,
  }) {
    final body = <String, dynamic>{
      'Fromdate': fromDate,
      'Todate': toDate,
      'Is_Date': isFilter ? '1' : '0',
    };
    if (keyword != null && keyword.isNotEmpty) {
      body['Keyword'] = keyword;
    }
    return _apiClient.get(
      endPoint: ApiEndpoints.dashboardCount,
      queryParameters: body,
    );
  }

  Future<Response> getWorkSummary({
    required DateTime fromDate,
    required DateTime toDate,
    required bool isFilter,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.workSummary,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': isFilter ? '1' : '0',
        },
      );

  Future<Response> getLeadDashboardCount({
    required String fromDate,
    required String toDate,
    required int userId,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getLeadDashboard,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date': fromDate.isNotEmpty ? '1' : '0',
          'User': userId,
        },
      );

  Future<Response> getCustomerOutstandingSummary() =>
      _apiClient.get(endPoint: ApiEndpoints.getCustomerOutstandingSummary);

  Future<Response> getAmcNotifications({
    required String fromDate,
    required String toDate,
    required bool isDateCheck,
    required int userId,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.amcNotification,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': isDateCheck ? '1' : '0',
          'User_Id': userId,
        },
      );

  Future<Response> getPaymentReminders({
    required String fromDate,
    required String toDate,
    required bool isDateCheck,
    required int userId,
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getPaymentReminders,
        queryParameters: {
          'Fromdate': fromDate,
          'Todate': toDate,
          'Is_Date_Check': isDateCheck ? '1' : '0',
          'User_Id': userId,
        },
      );
}

import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class TasksRemoteDataSource {
  final ApiClient _apiClient;

  TasksRemoteDataSource(this._apiClient);

  Future<Response> searchTaskByCustomer({
    required String search,
    required String status,
    required String toUserId,
    required String isDate,
    required String fromDate,
    required String toDate,
    required String taskType,
    required String enquiryFor,
    required int pageIndex,
    required int pageSize,
    required int orderBy,
    required String sortOrder,
    required String entryType,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.searchTaskByCustomer}?Customer_Name=$search&Task_Status_Id=$status&To_User=$toUserId&Is_Date=$isDate&Fromdate=$fromDate&Todate=$toDate&Task_Type_Id=$taskType&Enquiry_For_Id=$enquiryFor&Page_Index=$pageIndex&PageSize=$pageSize&Order_By_=$orderBy&Order_Type_=$sortOrder&Entry_Type_=$entryType',
      );

  Future<Response> fetchTasksForExport({
    required String search,
    required String status,
    required String toUserId,
    required String isDate,
    required String fromDate,
    required String toDate,
    required String taskType,
    required String enquiryFor,
    required String entryType,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.exportTaskByCustomer}?Customer_Name=$search&Task_Status_Id=$status&To_User=$toUserId&Is_Date=$isDate&Fromdate=$fromDate&Todate=$toDate&Task_Type_Id=$taskType&Enquiry_For_Id=$enquiryFor&Entry_Type_=$entryType',
      );

  Future<Response?> changeTaskStatus(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.changeTaskStatus, data: payload);

  Future<Response?> saveTaskData(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveTaskData, data: payload);

  Future<Response> getTaskData(String taskId) =>
      _apiClient.get(endPoint: '${ApiEndpoints.getTaskData}/$taskId');

  Future<Response> fetchTaskHistory({
    required int userDetailsId,
    required int taskId,
    required String isDate,
    required String fromDate,
    required String toDate,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.getTaskHistory}?User_Details_Id=$userDetailsId&Task_Id=$taskId&Is_Date=$isDate&Fromdate=$fromDate&Todate=$toDate',
      );

  Future<Response?> updateTaskData(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.updateTaskData, data: payload);

  Future<Response> fetchTaskTypesOfProcessFlow({
    required int taskTypeId,
    required int statusId,
    required int customerId,
    bool withCustomFields = false,
  }) =>
      _apiClient.get(
        endPoint: withCustomFields
            ? ApiEndpoints.getTaskTypesOfProcessFlowWithCustomFields
            : ApiEndpoints.getTaskTypesOfProcessFlow,
        queryParameters: {
          'Task_Type_Id': taskTypeId,
          'Status_Id': statusId,
          'Customer_Id': customerId,
        },
      );

  Future<Response> getTaskSummary({
    required String fromDate,
    required String toDate,
    required int isDateCheck,
    required String loginUserId,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.taskSummary}?Fromdate_=$fromDate&Todate_=$toDate&Is_Date_Check_=$isDateCheck&Login_User_Id_=$loginUserId',
      );

  Future<Response> getCustomerTaskMonth({
    required String fromDate,
    required String toDate,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.getCustomerTaskMonth}?Fromdate_=$fromDate&Todate_=$toDate',
      );
}

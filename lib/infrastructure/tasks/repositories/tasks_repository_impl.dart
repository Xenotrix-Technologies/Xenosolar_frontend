import 'package:xeno_crm_flutter/domain/tasks/repositories/tasks_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_history_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/datasources/tasks_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/customer_task_month_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_summary_model.dart';

class TasksRepositoryImpl implements TasksRepository {
  final TasksRemoteDataSource _remoteDataSource;

  TasksRepositoryImpl(this._remoteDataSource);

  @override
  Future<({List<TaskReportModel> items, int totalCount})> searchTaskByCustomer({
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
  }) async {
    final response = await _remoteDataSource.searchTaskByCustomer(
      search: search,
      status: status,
      toUserId: toUserId,
      isDate: isDate,
      fromDate: fromDate,
      toDate: toDate,
      taskType: taskType,
      enquiryFor: enquiryFor,
      pageIndex: pageIndex,
      pageSize: pageSize,
      orderBy: orderBy,
      sortOrder: sortOrder,
      entryType: entryType,
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      if (data is Map && data['data'] is List) {
        final raw = data['data'] as List<dynamic>;
        final items = raw.map((e) => TaskReportModel.fromJson(e)).toList();
        final totalCount =
            int.tryParse(data['totalCount']?.toString() ?? '0') ?? items.length;
        return (items: items, totalCount: totalCount);
      } else if (data is List) {
        final items = data.map((e) => TaskReportModel.fromJson(e)).toList();
        return (items: items, totalCount: items.length);
      }
    }
    return (items: <TaskReportModel>[], totalCount: 0);
  }

  @override
  Future<List<TaskReportModel>> fetchTasksForExport({
    required String search,
    required String status,
    required String toUserId,
    required String isDate,
    required String fromDate,
    required String toDate,
    required String taskType,
    required String enquiryFor,
    required String entryType,
  }) async {
    final response = await _remoteDataSource.fetchTasksForExport(
      search: search,
      status: status,
      toUserId: toUserId,
      isDate: isDate,
      fromDate: fromDate,
      toDate: toDate,
      taskType: taskType,
      enquiryFor: enquiryFor,
      entryType: entryType,
    );
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List<dynamic>)
          .map((e) => TaskReportModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> changeTaskStatus(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.changeTaskStatus(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> saveTaskData(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveTaskData(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<dynamic> getTaskData(String taskId) async {
    final response = await _remoteDataSource.getTaskData(taskId);
    if (response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<List<TaskHistoryModel>> fetchTaskHistory({
    required int userDetailsId,
    required int taskId,
    required String isDate,
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _remoteDataSource.fetchTaskHistory(
      userDetailsId: userDetailsId,
      taskId: taskId,
      isDate: isDate,
      fromDate: fromDate,
      toDate: toDate,
    );
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List<dynamic>)
          .map((e) => TaskHistoryModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> updateTaskData(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.updateTaskData(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<TaskFlowModel>> fetchTaskTypesOfProcessFlow({
    required int taskTypeId,
    required int statusId,
    required int customerId,
    bool withCustomFields = false,
  }) async {
    final response = await _remoteDataSource.fetchTaskTypesOfProcessFlow(
      taskTypeId: taskTypeId,
      statusId: statusId,
      customerId: customerId,
      withCustomFields: withCustomFields,
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => TaskFlowModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<TaskSummaryModel>> getTaskSummary({
    required String fromDate,
    required String toDate,
    required int isDateCheck,
    required String loginUserId,
  }) async {
    final response = await _remoteDataSource.getTaskSummary(
      fromDate: fromDate,
      toDate: toDate,
      isDateCheck: isDateCheck,
      loginUserId: loginUserId,
    );
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List<dynamic>)
          .map((e) => TaskSummaryModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<CustomerTaskMonthModel>> getCustomerTaskMonth({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _remoteDataSource.getCustomerTaskMonth(
      fromDate: fromDate,
      toDate: toDate,
    );
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List<dynamic>)
          .map((e) => CustomerTaskMonthModel.fromJson(e))
          .toList();
    }
    return [];
  }
}

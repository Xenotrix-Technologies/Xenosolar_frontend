import 'package:xeno_crm_flutter/infrastructure/customers/models/task_history_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/customer_task_month_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_summary_model.dart';

abstract class TasksRepository {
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
  });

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
  });

  Future<bool> changeTaskStatus(Map<String, dynamic> payload);
  Future<bool> saveTaskData(Map<String, dynamic> payload);
  Future<dynamic> getTaskData(String taskId);
  Future<List<TaskHistoryModel>> fetchTaskHistory({
    required int userDetailsId,
    required int taskId,
    required String isDate,
    required String fromDate,
    required String toDate,
  });
  Future<bool> updateTaskData(Map<String, dynamic> payload);
  Future<List<TaskFlowModel>> fetchTaskTypesOfProcessFlow({
    required int taskTypeId,
    required int statusId,
    required int customerId,
    bool withCustomFields = false,
  });

  Future<List<TaskSummaryModel>> getTaskSummary({
    required String fromDate,
    required String toDate,
    required int isDateCheck,
    required String loginUserId,
  });

  Future<List<CustomerTaskMonthModel>> getCustomerTaskMonth({
    required String fromDate,
    required String toDate,
  });
}

import 'package:xeno_crm_flutter/infrastructure/process_flow/models/process_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_type_model.dart';

abstract class ProcessFlowRepository {
  Future<dynamic> getProcessFlowDropdownData();
  Future<List<ProcessFlowModel>> getAllProcessFlows();
  Future<List<ProcessFlowModel>> getProcessFlowById(int flowId);
  Future<List<TaskTypeModel>> getTaskTypeByDepartment(int departmentId);
  Future<bool> deleteProcessFlowById(int flowId);
  Future<(bool, String)> saveProcessFlow(Map<String, dynamic> payload);
}

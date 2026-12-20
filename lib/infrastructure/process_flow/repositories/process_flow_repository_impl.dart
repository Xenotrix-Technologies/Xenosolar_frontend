import 'package:xeno_crm_flutter/domain/process_flow/repositories/process_flow_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/datasources/process_flow_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/models/process_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_type_model.dart';

class ProcessFlowRepositoryImpl implements ProcessFlowRepository {
  final ProcessFlowRemoteDataSource _remoteDataSource;

  ProcessFlowRepositoryImpl(this._remoteDataSource);

  @override
  Future<dynamic> getProcessFlowDropdownData() async {
    final response = await _remoteDataSource.getProcessFlowData();
    if (response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<List<ProcessFlowModel>> getAllProcessFlows() async {
    final response = await _remoteDataSource.getAllProcessFlow();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => ProcessFlowModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<ProcessFlowModel>> getProcessFlowById(int flowId) async {
    final response = await _remoteDataSource.getProcessFlowById(flowId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => ProcessFlowModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<TaskTypeModel>> getTaskTypeByDepartment(int departmentId) async {
    final response =
        await _remoteDataSource.getTaskTypeByDepartment(departmentId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => TaskTypeModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<bool> deleteProcessFlowById(int flowId) async {
    final response = await _remoteDataSource.deleteProcessFlowById(flowId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<(bool, String)> saveProcessFlow(Map<String, dynamic> payload) async {
    try {
      final response = await _remoteDataSource.saveProcessFlow(payload);
      if (response != null && response.statusCode == 200) {
        final data = response.data;
        final msg = (data is Map ? data['message']?.toString() : null) ??
            'Saved successfully';
        return (true, msg);
      }
      return (false, 'Failed to save process flow');
    } catch (e) {
      return (false, e.toString());
    }
  }
}

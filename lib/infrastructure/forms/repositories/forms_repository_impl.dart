import 'dart:typed_data';
import 'package:xeno_crm_flutter/domain/forms/repositories/forms_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/datasources/forms_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';

class FormsRepositoryImpl implements FormsRepository {
  final FormsRemoteDataSource _remoteDataSource;

  FormsRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<DepartmentModel>> searchDepartments() async {
    final response = await _remoteDataSource.searchDepartments();
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List<dynamic>)
          .map((e) => DepartmentModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<CustomFieldModel>> getAvailableFields() async {
    final response = await _remoteDataSource.getCustomFields();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => CustomFieldModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<FormModel>> fetchForms({String name = ''}) async {
    final response = await _remoteDataSource.searchFormData(name: name);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list
          .map((e) => FormModel(
                id: (e['Form_Id'] ?? e['id'] ?? '').toString(),
                name: (e['Form_Name'] ?? e['name'] ?? '').toString(),
                department:
                    (e['Department_Name'] ?? e['department'] ?? '').toString(),
                departmentId: int.tryParse(
                    (e['Department_Id'] ?? '').toString()),
                taskType:
                    (e['Task_Type_Name'] ?? e['taskType'] ?? '').toString(),
                taskTypeId:
                    int.tryParse((e['Task_Type_Id'] ?? '').toString()),
                fields: const [],
              ))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveForm(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveFormData(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<dynamic> getFormDataByCustomer({
    required String customerId,
    String? taskTypeId,
    String? taskId,
  }) async {
    final response = await _remoteDataSource.getFormDataDetails({
      'Customer_Id': customerId,
      if (taskTypeId != null) 'Task_Type_Id': taskTypeId,
      if (taskId != null) 'Task_Id': taskId,
    });
    if (response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<int?> saveTaskFormData(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveTaskFormData(payload);
    if (response != null && response.statusCode == 200) {
      final data = response.data;
      if (data is Map && data['Form_Data_Details_Id'] != null) {
        return int.tryParse(data['Form_Data_Details_Id'].toString());
      }
      return 1;
    }
    return null;
  }

  @override
  Future<Uint8List?> fetchFormPdfBytes(Map<String, dynamic> queryParams) async {
    final response = await _remoteDataSource.getFormPrintPdf(queryParams);
    if (response.statusCode == 200 && response.data is Uint8List) {
      return response.data as Uint8List;
    } else if (response.statusCode == 200 && response.data is List<int>) {
      return Uint8List.fromList(response.data as List<int>);
    }
    return null;
  }
}

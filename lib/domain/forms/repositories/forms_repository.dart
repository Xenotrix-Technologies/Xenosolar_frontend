import 'dart:typed_data';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';

abstract class FormsRepository {
  Future<List<DepartmentModel>> searchDepartments();
  Future<List<CustomFieldModel>> getAvailableFields();
  Future<List<FormModel>> fetchForms({String name = ''});
  Future<bool> saveForm(Map<String, dynamic> payload);
  Future<dynamic> getFormDataByCustomer({
    required String customerId,
    String? taskTypeId,
    String? taskId,
  });
  Future<int?> saveTaskFormData(Map<String, dynamic> payload);
  Future<Uint8List?> fetchFormPdfBytes(Map<String, dynamic> queryParams);
}

import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/domain/settings/repositories/settings_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/models/dropdown_dtos.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/datasources/settings_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/branch_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/campaign_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/category_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_category_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/company_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/document_checklist_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/document_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/enquiry_settings_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/get_user_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/inventory_customer_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/location_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/project_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/project_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/source_category_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/stage_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/supplier_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/tax_slab_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/unit_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_type_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsRemoteDataSource _ds;

  SettingsRepositoryImpl(this._ds);

  Future<List<T>> _getList<T>(
    String endPoint,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? query,
  }) async {
    final res = await _ds.get(endPoint, query: query);
    if (res.statusCode == 200 && res.data != null) {
      final data = res.data;
      final List<dynamic> list = data is List
          ? data
          : (data is Map && data['data'] is List ? data['data'] as List : []);
      return list.map((e) => fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<bool> _postBool(String endPoint, Map<String, dynamic> payload) async {
    final res = await _ds.post(endPoint, payload);
    return res != null && res.statusCode == 200;
  }

  Future<bool> _deleteBool(String endPoint, String id) async {
    final res = await _ds.delete('$endPoint/$id');
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<Company>> getCompanyDetails() =>
      _getList(ApiEndpoints.getCompany, Company.fromJson);

  @override
  Future<bool> saveCompany(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveCompany, payload);

  @override
  Future<List<GetUserModel>> searchUsers({String query = ''}) => _getList(
        ApiEndpoints.searchUser,
        GetUserModel.fromJson,
        query: {'user_Details_Name': query},
      );

  @override
  Future<bool> saveUser(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addUser, payload);

  @override
  Future<bool> deleteUser(String userId) =>
      _deleteBool(ApiEndpoints.deleteUser, userId);

  @override
  Future<bool> saveMenuPermission(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveMenuPermission, payload);

  @override
  Future<List<BranchModel>> getAllBranches() =>
      _getList(ApiEndpoints.getAllBranch, BranchModel.fromJson);

  @override
  Future<bool> saveBranch(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveBranch, payload);

  @override
  Future<bool> deleteBranch(String id) =>
      _deleteBool(ApiEndpoints.deleteBranch, id);

  @override
  Future<List<DepartmentModel>> searchDepartments({String query = ''}) =>
      _getList(
        ApiEndpoints.searchDepartment,
        DepartmentModel.fromJson,
        query: {'Search_department': query},
      );

  @override
  Future<bool> saveDepartment(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveDepartment, payload);

  @override
  Future<bool> deleteDepartment(String id) =>
      _deleteBool(ApiEndpoints.deleteDepartment, id);

  @override
  Future<List<LocationModel>> getLocations({String query = ''}) => _getList(
        ApiEndpoints.getLocation,
        LocationModel.fromJson,
        query: {'Location_Name': query},
      );

  @override
  Future<bool> saveLocation(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveLocation, payload);

  @override
  Future<bool> deleteLocation(String id) =>
      _deleteBool(ApiEndpoints.deleteLocation, id);

  @override
  Future<List<ProjectModel>> searchProjects({String query = ''}) => _getList(
        ApiEndpoints.searchProjects,
        ProjectModel.fromJson,
        query: {'Project_Name': query},
      );

  @override
  Future<bool> saveProject(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveProjects, payload);

  @override
  Future<bool> deleteProject(String id) =>
      _deleteBool(ApiEndpoints.deleteProjects, id);

  @override
  Future<List<ProjectTypeModel>> searchProjectTypes({String query = ''}) =>
      _getList(
        ApiEndpoints.searchProjectType,
        ProjectTypeModel.fromJson,
        query: {'Project_Type_Name': query},
      );

  @override
  Future<bool> saveProjectType(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveProjectType, payload);

  @override
  Future<bool> deleteProjectType(String id) =>
      _deleteBool(ApiEndpoints.deleteProjectType, id);

  @override
  Future<List<StageModel>> searchStages({String query = ''}) => _getList(
        ApiEndpoints.searchStage,
        StageModel.fromJson,
        query: {'Stage_Name': query},
      );

  @override
  Future<bool> saveStage(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveStage, payload);

  @override
  Future<bool> deleteStage(String id) =>
      _deleteBool(ApiEndpoints.deleteStage, id);

  @override
  Future<List<SearchStatusModel>> searchStatuses({String query = ''}) =>
      _getList(
        ApiEndpoints.searchStatus,
        SearchStatusModel.fromJson,
        query: {'status_Name': query},
      );

  @override
  Future<bool> saveStatus(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveStatus, payload);

  @override
  Future<bool> deleteStatus(String id) =>
      _deleteBool(ApiEndpoints.deleteStatus, id);

  @override
  Future<List<EnquirySourceDto>> searchEnquirySources({String query = ''}) =>
      _getList(
        ApiEndpoints.searchEnquiryStatus,
        EnquirySourceDto.fromJson,
        query: {'Enquiry_Source_Name': query},
      );

  @override
  Future<bool> saveEnquirySource(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addEnquirySource, payload);

  @override
  Future<bool> deleteEnquirySource(String id) =>
      _deleteBool(ApiEndpoints.deleteEnquiry, id);

  @override
  Future<List<EnquirySourceModel>> searchEnquiryFor({String query = ''}) =>
      _getList(
        ApiEndpoints.searchEnquiryFor,
        EnquirySourceModel.fromJson,
        query: {'Enquiry_For_Name': query},
      );

  @override
  Future<bool> saveEnquiryFor(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addEnquiryFor, payload);

  @override
  Future<bool> deleteEnquiryFor(String id) =>
      _deleteBool(ApiEndpoints.deleteEnquiryFor, id);

  @override
  Future<List<SourceCategoryModel>> searchSourceCategories(
          {String query = ''}) =>
      _getList(
        ApiEndpoints.searchSourceCategoty,
        SourceCategoryModel.fromJson,
        query: {'Source_Category_Name': query},
      );

  @override
  Future<bool> saveSourceCategory(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveSourceCategory, payload);

  @override
  Future<bool> deleteSourceCategory(String id) =>
      _deleteBool(ApiEndpoints.deleteSourceCategory, id);

  @override
  Future<List<TaskTypeModel>> searchTaskTypes({String query = ''}) => _getList(
        ApiEndpoints.searchTaskType,
        TaskTypeModel.fromJson,
        query: {'Task_Type_Name': query},
      );

  @override
  Future<bool> saveTaskType(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addTaskType, payload);

  @override
  Future<bool> deleteTaskType(String id) =>
      _deleteBool(ApiEndpoints.deleteTaskType, id);

  @override
  Future<List<DocumentTypeModel>> searchDocumentTypes({String query = ''}) =>
      _getList(
        ApiEndpoints.searchDocumentType,
        DocumentTypeModel.fromJson,
        query: {'Document_Type_Name': query},
      );

  @override
  Future<bool> saveDocumentType(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addDocumentType, payload);

  @override
  Future<bool> deleteDocumentType(String id) =>
      _deleteBool(ApiEndpoints.deleteDocumentType, id);

  @override
  Future<List<CheckListTypeModel>> searchChecklistTypes({String query = ''}) =>
      _getList(
        ApiEndpoints.searchCheckListType,
        CheckListTypeModel.fromJson,
        query: {'Check_List_Name': query},
      );

  @override
  Future<bool> saveChecklistType(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addCheckListType, payload);

  @override
  Future<bool> deleteChecklistType(String id) =>
      _deleteBool(ApiEndpoints.deleteCheckListType, id);

  @override
  Future<List<CheckListCategoryModel>> searchChecklistCategories(
          {String query = ''}) =>
      _getList(
        ApiEndpoints.searchCheckListCategory,
        CheckListCategoryModel.fromJson,
        query: {'Check_List_Category_Name': query},
      );

  @override
  Future<bool> saveChecklistCategory(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveCheckListCategory, payload);

  @override
  Future<bool> deleteChecklistCategory(String id) =>
      _deleteBool(ApiEndpoints.deleteCheckListCategory, id);

  @override
  Future<List<CheckListItemModel>> searchChecklistItems({String query = ''}) =>
      _getList(
        ApiEndpoints.searchCheckListItem,
        CheckListItemModel.fromJson,
        query: {'Check_List_Item_Name': query},
      );

  @override
  Future<bool> saveChecklistItem(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveCheckListItem, payload);

  @override
  Future<bool> deleteChecklistItem(String id) =>
      _deleteBool(ApiEndpoints.deleteCheckListItem, id);

  @override
  Future<List<DocumentChecklistModel>> getDocumentChecklist(
          String customerId) =>
      _getList(
        ApiEndpoints.getDocumentCheckList,
        DocumentChecklistModel.fromJson,
        query: {'Customer_Id': customerId},
      );

  @override
  Future<List<CheckListCategoryModel>> getDocumentChecklistDetails(
          String documentCheckListMasterId) =>
      _getList(
        ApiEndpoints.getDocumentChecklistDetails,
        CheckListCategoryModel.fromJson,
        query: {'Document_Check_List_Master_Id': documentCheckListMasterId},
      );

  @override
  Future<bool> saveDocumentChecklist(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveDocumentCheckList, payload);

  @override
  Future<bool> deleteDocumentChecklist(String id) =>
      _deleteBool(ApiEndpoints.deleteDocumentCheckList, id);

  @override
  Future<List<CustomFieldModel>> getCustomFields() =>
      _getList(ApiEndpoints.getCustomField, CustomFieldModel.fromJson);

  @override
  Future<bool> saveCustomField(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveCustomField, payload);

  @override
  Future<bool> deleteCustomField(String id) =>
      _deleteBool(ApiEndpoints.deleteCustomField, id);

  @override
  Future<List<ExpenseTypeModel>> getExpenseTypes() =>
      _getList(ApiEndpoints.getExpenseTypes, ExpenseTypeModel.fromJson);

  @override
  Future<bool> saveExpenseType(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addExpenseType, payload);

  @override
  Future<bool> deleteExpenseType(String id) =>
      _deleteBool(ApiEndpoints.deleteExpenseType, id);

  @override
  Future<List<CategoryModel>> searchCategories({String query = ''}) =>
      _getList(
        ApiEndpoints.searchCategory,
        CategoryModel.fromJson,
        query: {'Category_Name': query},
      );

  @override
  Future<bool> saveCategory(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addCategory, payload);

  @override
  Future<bool> deleteCategory(String id) =>
      _deleteBool(ApiEndpoints.deleteCategory, id);

  @override
  Future<List<UnitModel>> searchUnits({String query = ''}) => _getList(
        ApiEndpoints.searchUnit,
        UnitModel.fromJson,
        query: {'Unit_Name': query},
      );

  @override
  Future<bool> saveUnit(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.addUnit, payload);

  @override
  Future<bool> deleteUnit(String id) =>
      _deleteBool(ApiEndpoints.deleteUnit, id);

  @override
  Future<List<SupplierModel>> searchSuppliers({String query = ''}) => _getList(
        ApiEndpoints.searchSupplier,
        SupplierModel.fromJson,
        query: {'Supplier_Name': query},
      );

  @override
  Future<bool> saveSupplier(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveSupplier, payload);

  @override
  Future<bool> deleteSupplier(String id) =>
      _deleteBool(ApiEndpoints.deleteSupplier, id);

  @override
  Future<List<InventoryCustomerModel>> getInventoryCustomers() => _getList(
      ApiEndpoints.getInventoryCustomer, InventoryCustomerModel.fromJson);

  @override
  Future<bool> saveInventoryCustomer(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveInventoryCustomer, payload);

  @override
  Future<bool> deleteInventoryCustomer(String id) =>
      _deleteBool(ApiEndpoints.deleteInventoryCustomer, id);

  @override
  Future<List<CampaignModel>> getCampaignList() =>
      _getList(ApiEndpoints.getCampaignList, CampaignModel.fromJson);

  @override
  Future<bool> saveCampaign(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveCampaign, payload);

  @override
  Future<bool> deleteCampaign(String id) =>
      _deleteBool(ApiEndpoints.deleteCampaign, id);

  @override
  Future<List<TaxSlabModel>> getAllTax() =>
      _getList(ApiEndpoints.getAllTax, TaxSlabModel.fromJson);

  @override
  Future<dynamic> getVersion() async {
    final res = await _ds.get(ApiEndpoints.getVersion);
    return res.statusCode == 200 ? res.data : null;
  }

  @override
  Future<bool> saveVersion(Map<String, dynamic> payload) =>
      _postBool(ApiEndpoints.saveVersion, payload);
}

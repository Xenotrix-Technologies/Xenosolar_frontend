import 'package:xeno_crm_flutter/infrastructure/core/models/dropdown_dtos.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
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

abstract class SettingsRepository {
  Future<List<Company>> getCompanyDetails();
  Future<bool> saveCompany(Map<String, dynamic> payload);

  Future<List<GetUserModel>> searchUsers({String query = ''});
  Future<bool> saveUser(Map<String, dynamic> payload);
  Future<bool> deleteUser(String userId);
  Future<bool> saveMenuPermission(Map<String, dynamic> payload);

  Future<List<BranchModel>> getAllBranches();
  Future<bool> saveBranch(Map<String, dynamic> payload);
  Future<bool> deleteBranch(String id);

  Future<List<DepartmentModel>> searchDepartments({String query = ''});
  Future<bool> saveDepartment(Map<String, dynamic> payload);
  Future<bool> deleteDepartment(String id);

  Future<List<LocationModel>> getLocations({String query = ''});
  Future<bool> saveLocation(Map<String, dynamic> payload);
  Future<bool> deleteLocation(String id);

  Future<List<ProjectModel>> searchProjects({String query = ''});
  Future<bool> saveProject(Map<String, dynamic> payload);
  Future<bool> deleteProject(String id);

  Future<List<ProjectTypeModel>> searchProjectTypes({String query = ''});
  Future<bool> saveProjectType(Map<String, dynamic> payload);
  Future<bool> deleteProjectType(String id);

  Future<List<StageModel>> searchStages({String query = ''});
  Future<bool> saveStage(Map<String, dynamic> payload);
  Future<bool> deleteStage(String id);

  Future<List<SearchStatusModel>> searchStatuses({String query = ''});
  Future<bool> saveStatus(Map<String, dynamic> payload);
  Future<bool> deleteStatus(String id);

  Future<List<EnquirySourceDto>> searchEnquirySources({String query = ''});
  Future<bool> saveEnquirySource(Map<String, dynamic> payload);
  Future<bool> deleteEnquirySource(String id);

  Future<List<EnquirySourceModel>> searchEnquiryFor({String query = ''});
  Future<bool> saveEnquiryFor(Map<String, dynamic> payload);
  Future<bool> deleteEnquiryFor(String id);

  Future<List<SourceCategoryModel>> searchSourceCategories({String query = ''});
  Future<bool> saveSourceCategory(Map<String, dynamic> payload);
  Future<bool> deleteSourceCategory(String id);

  Future<List<TaskTypeModel>> searchTaskTypes({String query = ''});
  Future<bool> saveTaskType(Map<String, dynamic> payload);
  Future<bool> deleteTaskType(String id);

  Future<List<DocumentTypeModel>> searchDocumentTypes({String query = ''});
  Future<bool> saveDocumentType(Map<String, dynamic> payload);
  Future<bool> deleteDocumentType(String id);

  Future<List<CheckListTypeModel>> searchChecklistTypes({String query = ''});
  Future<bool> saveChecklistType(Map<String, dynamic> payload);
  Future<bool> deleteChecklistType(String id);

  Future<List<CheckListCategoryModel>> searchChecklistCategories(
      {String query = ''});
  Future<bool> saveChecklistCategory(Map<String, dynamic> payload);
  Future<bool> deleteChecklistCategory(String id);

  Future<List<CheckListItemModel>> searchChecklistItems({String query = ''});
  Future<bool> saveChecklistItem(Map<String, dynamic> payload);
  Future<bool> deleteChecklistItem(String id);

  Future<List<DocumentChecklistModel>> getDocumentChecklist(String customerId);
  Future<List<CheckListCategoryModel>> getDocumentChecklistDetails(
      String documentCheckListMasterId);
  Future<bool> saveDocumentChecklist(Map<String, dynamic> payload);
  Future<bool> deleteDocumentChecklist(String id);

  Future<List<CustomFieldModel>> getCustomFields();
  Future<bool> saveCustomField(Map<String, dynamic> payload);
  Future<bool> deleteCustomField(String id);

  Future<List<ExpenseTypeModel>> getExpenseTypes();
  Future<bool> saveExpenseType(Map<String, dynamic> payload);
  Future<bool> deleteExpenseType(String id);

  Future<List<CategoryModel>> searchCategories({String query = ''});
  Future<bool> saveCategory(Map<String, dynamic> payload);
  Future<bool> deleteCategory(String id);

  Future<List<UnitModel>> searchUnits({String query = ''});
  Future<bool> saveUnit(Map<String, dynamic> payload);
  Future<bool> deleteUnit(String id);

  Future<List<SupplierModel>> searchSuppliers({String query = ''});
  Future<bool> saveSupplier(Map<String, dynamic> payload);
  Future<bool> deleteSupplier(String id);

  Future<List<InventoryCustomerModel>> getInventoryCustomers();
  Future<bool> saveInventoryCustomer(Map<String, dynamic> payload);
  Future<bool> deleteInventoryCustomer(String id);

  Future<List<CampaignModel>> getCampaignList();
  Future<bool> saveCampaign(Map<String, dynamic> payload);
  Future<bool> deleteCampaign(String id);

  Future<List<TaxSlabModel>> getAllTax();
  Future<dynamic> getVersion();
  Future<bool> saveVersion(Map<String, dynamic> payload);
}

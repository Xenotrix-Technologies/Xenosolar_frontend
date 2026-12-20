import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/settings/repositories/settings_repository.dart';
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

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadCompanyDetailsSettingsEvent extends SettingsEvent {
  const LoadCompanyDetailsSettingsEvent();
}

class LoadUsersSettingsEvent extends SettingsEvent {
  final String query;
  const LoadUsersSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadBranchesSettingsEvent extends SettingsEvent {
  const LoadBranchesSettingsEvent();
}

class LoadDepartmentsSettingsEvent extends SettingsEvent {
  final String query;
  const LoadDepartmentsSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadLocationsSettingsEvent extends SettingsEvent {
  final String query;
  const LoadLocationsSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadProjectsSettingsEvent extends SettingsEvent {
  final String query;
  const LoadProjectsSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadProjectTypesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadProjectTypesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadStagesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadStagesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadStatusesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadStatusesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadEnquirySourcesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadEnquirySourcesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadEnquiryForSettingsEvent extends SettingsEvent {
  final String query;
  const LoadEnquiryForSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadSourceCategoriesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadSourceCategoriesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadTaskTypesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadTaskTypesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadDocumentTypesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadDocumentTypesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadChecklistTypesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadChecklistTypesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadChecklistCategoriesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadChecklistCategoriesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadChecklistItemsSettingsEvent extends SettingsEvent {
  final String query;
  const LoadChecklistItemsSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadCustomFieldsSettingsEvent extends SettingsEvent {
  const LoadCustomFieldsSettingsEvent();
}

class LoadExpenseTypesSettingsEvent extends SettingsEvent {
  const LoadExpenseTypesSettingsEvent();
}

class LoadCategoriesSettingsEvent extends SettingsEvent {
  final String query;
  const LoadCategoriesSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadUnitsSettingsEvent extends SettingsEvent {
  final String query;
  const LoadUnitsSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadSuppliersSettingsEvent extends SettingsEvent {
  final String query;
  const LoadSuppliersSettingsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class LoadInventoryCustomersSettingsEvent extends SettingsEvent {
  const LoadInventoryCustomersSettingsEvent();
}

class LoadCampaignsSettingsEvent extends SettingsEvent {
  const LoadCampaignsSettingsEvent();
}

class LoadTaxSlabsSettingsEvent extends SettingsEvent {
  const LoadTaxSlabsSettingsEvent();
}

class LoadVersionSettingsEvent extends SettingsEvent {
  const LoadVersionSettingsEvent();
}

class SettingsState extends Equatable {
  final bool isLoading;
  final List<Company> companyDetails;
  final List<GetUserModel> users;
  final List<BranchModel> branches;
  final List<DepartmentModel> departments;
  final List<LocationModel> locations;
  final List<ProjectModel> projects;
  final List<ProjectTypeModel> projectTypes;
  final List<StageModel> stages;
  final List<SearchStatusModel> statuses;
  final List<EnquirySourceDto> enquirySources;
  final List<EnquirySourceModel> enquiryForList;
  final List<SourceCategoryModel> sourceCategories;
  final List<TaskTypeModel> taskTypes;
  final List<DocumentTypeModel> documentTypes;
  final List<CheckListTypeModel> checklistTypes;
  final List<CheckListCategoryModel> checklistCategories;
  final List<CheckListItemModel> checklistItems;
  final List<CustomFieldModel> customFields;
  final List<ExpenseTypeModel> expenseTypes;
  final List<CategoryModel> categories;
  final List<UnitModel> units;
  final List<SupplierModel> suppliers;
  final List<InventoryCustomerModel> inventoryCustomers;
  final List<CampaignModel> campaigns;
  final List<TaxSlabModel> taxSlabs;
  final dynamic versionInfo;

  int get quotationItem =>
      companyDetails.isNotEmpty ? companyDetails.first.quotationItemValue : 0;
  int get additionalExpense =>
      companyDetails.isNotEmpty ? companyDetails.first.additionalExpense : 0;

  const SettingsState({
    this.isLoading = false,
    this.companyDetails = const [],
    this.users = const [],
    this.branches = const [],
    this.departments = const [],
    this.locations = const [],
    this.projects = const [],
    this.projectTypes = const [],
    this.stages = const [],
    this.statuses = const [],
    this.enquirySources = const [],
    this.enquiryForList = const [],
    this.sourceCategories = const [],
    this.taskTypes = const [],
    this.documentTypes = const [],
    this.checklistTypes = const [],
    this.checklistCategories = const [],
    this.checklistItems = const [],
    this.customFields = const [],
    this.expenseTypes = const [],
    this.categories = const [],
    this.units = const [],
    this.suppliers = const [],
    this.inventoryCustomers = const [],
    this.campaigns = const [],
    this.taxSlabs = const [],
    this.versionInfo,
  });

  SettingsState copyWith({
    bool? isLoading,
    List<Company>? companyDetails,
    List<GetUserModel>? users,
    List<BranchModel>? branches,
    List<DepartmentModel>? departments,
    List<LocationModel>? locations,
    List<ProjectModel>? projects,
    List<ProjectTypeModel>? projectTypes,
    List<StageModel>? stages,
    List<SearchStatusModel>? statuses,
    List<EnquirySourceDto>? enquirySources,
    List<EnquirySourceModel>? enquiryForList,
    List<SourceCategoryModel>? sourceCategories,
    List<TaskTypeModel>? taskTypes,
    List<DocumentTypeModel>? documentTypes,
    List<CheckListTypeModel>? checklistTypes,
    List<CheckListCategoryModel>? checklistCategories,
    List<CheckListItemModel>? checklistItems,
    List<CustomFieldModel>? customFields,
    List<ExpenseTypeModel>? expenseTypes,
    List<CategoryModel>? categories,
    List<UnitModel>? units,
    List<SupplierModel>? suppliers,
    List<InventoryCustomerModel>? inventoryCustomers,
    List<CampaignModel>? campaigns,
    List<TaxSlabModel>? taxSlabs,
    dynamic versionInfo,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      companyDetails: companyDetails ?? this.companyDetails,
      users: users ?? this.users,
      branches: branches ?? this.branches,
      departments: departments ?? this.departments,
      locations: locations ?? this.locations,
      projects: projects ?? this.projects,
      projectTypes: projectTypes ?? this.projectTypes,
      stages: stages ?? this.stages,
      statuses: statuses ?? this.statuses,
      enquirySources: enquirySources ?? this.enquirySources,
      enquiryForList: enquiryForList ?? this.enquiryForList,
      sourceCategories: sourceCategories ?? this.sourceCategories,
      taskTypes: taskTypes ?? this.taskTypes,
      documentTypes: documentTypes ?? this.documentTypes,
      checklistTypes: checklistTypes ?? this.checklistTypes,
      checklistCategories: checklistCategories ?? this.checklistCategories,
      checklistItems: checklistItems ?? this.checklistItems,
      customFields: customFields ?? this.customFields,
      expenseTypes: expenseTypes ?? this.expenseTypes,
      categories: categories ?? this.categories,
      units: units ?? this.units,
      suppliers: suppliers ?? this.suppliers,
      inventoryCustomers: inventoryCustomers ?? this.inventoryCustomers,
      campaigns: campaigns ?? this.campaigns,
      taxSlabs: taxSlabs ?? this.taxSlabs,
      versionInfo: versionInfo ?? this.versionInfo,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    companyDetails,
    users,
    branches,
    departments,
    locations,
    projects,
    projectTypes,
    stages,
    statuses,
    enquirySources,
    enquiryForList,
    sourceCategories,
    taskTypes,
    documentTypes,
    checklistTypes,
    checklistCategories,
    checklistItems,
    customFields,
    expenseTypes,
    categories,
    units,
    suppliers,
    inventoryCustomers,
    campaigns,
    taxSlabs,
    versionInfo,
  ];
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repository;

  SettingsBloc(this._repository) : super(const SettingsState()) {
    on<LoadCompanyDetailsSettingsEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getCompanyDetails();
      emit(state.copyWith(isLoading: false, companyDetails: list));
    });
    on<LoadUsersSettingsEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchUsers(query: e.query);
      emit(state.copyWith(isLoading: false, users: list));
    });
    on<LoadBranchesSettingsEvent>((e, emit) async {
      final list = await _repository.getAllBranches();
      emit(state.copyWith(branches: list));
    });
    on<LoadDepartmentsSettingsEvent>((e, emit) async {
      final list = await _repository.searchDepartments(query: e.query);

      emit(state.copyWith(departments: list));
    });
    on<LoadLocationsSettingsEvent>((e, emit) async {
      final list = await _repository.getLocations(query: e.query);
      emit(state.copyWith(locations: list));
    });
    on<LoadProjectsSettingsEvent>((e, emit) async {
      final list = await _repository.searchProjects(query: e.query);
      emit(state.copyWith(projects: list));
    });
    on<LoadProjectTypesSettingsEvent>((e, emit) async {
      final list = await _repository.searchProjectTypes(query: e.query);
      emit(state.copyWith(projectTypes: list));
    });
    on<LoadStagesSettingsEvent>((e, emit) async {
      final list = await _repository.searchStages(query: e.query);
      emit(state.copyWith(stages: list));
    });
    on<LoadStatusesSettingsEvent>((e, emit) async {
      final list = await _repository.searchStatuses(query: e.query);
      emit(state.copyWith(statuses: list));
    });
    on<LoadEnquirySourcesSettingsEvent>((e, emit) async {
      final list = await _repository.searchEnquirySources(query: e.query);
      emit(state.copyWith(enquirySources: list));
    });
    on<LoadEnquiryForSettingsEvent>((e, emit) async {
      final list = await _repository.searchEnquiryFor(query: e.query);
      emit(state.copyWith(enquiryForList: list));
    });
    on<LoadSourceCategoriesSettingsEvent>((e, emit) async {
      final list = await _repository.searchSourceCategories(query: e.query);
      emit(state.copyWith(sourceCategories: list));
    });
    on<LoadTaskTypesSettingsEvent>((e, emit) async {
      final list = await _repository.searchTaskTypes(query: e.query);
      emit(state.copyWith(taskTypes: list));
    });
    on<LoadDocumentTypesSettingsEvent>((e, emit) async {
      final list = await _repository.searchDocumentTypes(query: e.query);
      emit(state.copyWith(documentTypes: list));
    });
    on<LoadChecklistTypesSettingsEvent>((e, emit) async {
      final list = await _repository.searchChecklistTypes(query: e.query);
      emit(state.copyWith(checklistTypes: list));
    });
    on<LoadChecklistCategoriesSettingsEvent>((e, emit) async {
      final list = await _repository.searchChecklistCategories(query: e.query);
      emit(state.copyWith(checklistCategories: list));
    });
    on<LoadChecklistItemsSettingsEvent>((e, emit) async {
      final list = await _repository.searchChecklistItems(query: e.query);
      emit(state.copyWith(checklistItems: list));
    });
    on<LoadCustomFieldsSettingsEvent>((e, emit) async {
      final list = await _repository.getCustomFields();
      emit(state.copyWith(customFields: list));
    });
    on<LoadExpenseTypesSettingsEvent>((e, emit) async {
      final list = await _repository.getExpenseTypes();
      emit(state.copyWith(expenseTypes: list));
    });
    on<LoadCategoriesSettingsEvent>((e, emit) async {
      final list = await _repository.searchCategories(query: e.query);
      emit(state.copyWith(categories: list));
    });
    on<LoadUnitsSettingsEvent>((e, emit) async {
      final list = await _repository.searchUnits(query: e.query);
      emit(state.copyWith(units: list));
    });
    on<LoadSuppliersSettingsEvent>((e, emit) async {
      final list = await _repository.searchSuppliers(query: e.query);
      emit(state.copyWith(suppliers: list));
    });
    on<LoadInventoryCustomersSettingsEvent>((e, emit) async {
      final list = await _repository.getInventoryCustomers();
      emit(state.copyWith(inventoryCustomers: list));
    });
    on<LoadCampaignsSettingsEvent>((e, emit) async {
      final list = await _repository.getCampaignList();
      emit(state.copyWith(campaigns: list));
    });
    on<LoadTaxSlabsSettingsEvent>((e, emit) async {
      final list = await _repository.getAllTax();
      emit(state.copyWith(taxSlabs: list));
    });
    on<LoadVersionSettingsEvent>((e, emit) async {
      final ver = await _repository.getVersion();
      emit(state.copyWith(versionInfo: ver));
    });
  }
}

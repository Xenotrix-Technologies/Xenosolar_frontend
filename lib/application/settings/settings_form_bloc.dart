// ignore_for_file: use_build_context_synchronously, unused_local_variable, avoid_print

import 'dart:async';
import 'dart:developer';
import 'dart:io';
// import 'dart:html' as html;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/services.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/department_custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/inventory_customer_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/lead_customer_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/location_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/branch_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_category_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/custom_field_dropdown.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/customer_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/campaign_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/project_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/project_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/source_category_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/stage_model.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/models/sub_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/tax_slab_model.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/document_checklist_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/user_enquiry_for_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/user_enquiry_source_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/category_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/company_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/document_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/dummy_models.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/enquiry_for_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/enquiry_settings_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/get_menu_permission_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/get_user_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_lead_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_user_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_working_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/show_menu_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/sub_user_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/supplier_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/unit_model.dart';
import 'package:xeno_crm_flutter/infrastructure/core/cloudflare_upload.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';

part 'settings_form_bloc.freezed.dart';

@freezed
sealed class SettingsFormEvent with _$SettingsFormEvent {
  const factory SettingsFormEvent.refresh() = _Refresh;
}

@freezed
abstract class SettingsFormState with _$SettingsFormState {
  const factory SettingsFormState({
    @Default(0) int revision,
  }) = _SettingsFormState;
}

class SettingsFormBloc extends Bloc<SettingsFormEvent, SettingsFormState> {
  final ApiClient _apiClient;

  SettingsFormBloc(this._apiClient) : super(const SettingsFormState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
    _initCache();
  }

  void _notify() {
    if (!isClosed) {
      add(const SettingsFormEvent.refresh());
    }
  }

  VoidCallback? onAddPressed;

  void setOnAddPressed(VoidCallback? callback) {
    onAddPressed = callback;
    _notify();
  }

  bool _isCacheLoaded = false;
  Future<void> _initCache() async {
    if (_isCacheLoaded) return;
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String? cachedLogo = preferences.getString('cached_company_logo');
      String? cachedTitle = preferences.getString('cached_company_title');
      String? cachedNotificationTopic =
          preferences.getString('cached_company_notification_topic');

      print('DEBUG1: notification_topic loaded from cache: $notificationTopic');

      if (cachedLogo != null ||
          cachedTitle != null ||
          cachedNotificationTopic != null) {
        logo = cachedLogo ?? logo;
        title = cachedTitle ?? title;
        notificationTopic = cachedNotificationTopic ?? notificationTopic;
        print(
            'DEBUG: notification_topic loaded from cache: $notificationTopic');
        AppStyles.updateCachedBranding(title, logo);
        _updateAppSwitcher();
        _isCacheLoaded = true;
        print(
            'Branding loaded from cache: $title - $logo - $notificationTopic');
        _notify();
      }
    } catch (e) {
      print('Error loading branding cache: $e');
    }
  }

  void _updateAppSwitcher() {
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(
        label: displayTitle,
        primaryColor: AppColors.primaryBlue.value,
      ),
    );
  }

  Future<void> _loadCache() async {
    await _initCache();
  }

  void showToastInDialog(String message, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  //variables
  bool _allowAppLogin = false;

  bool _isSavingTeam = false;
  bool _isSavingUserEnquiryFor = false;
  bool get isSavingUserEnquiryFor => _isSavingUserEnquiryFor;
  bool _isSavingUserEnquirySource = false;
  bool get isSavingUserEnquirySource => _isSavingUserEnquirySource;
  bool _isAddingUser = false;
  bool get isAddingUser => _isAddingUser;
  String _selectedMenu = 'Users';

  String get selectedMenu => _selectedMenu;

  bool _passwordVisible = false;
  bool _newpasswordVisible = false;
  final TextEditingController unitNameController = TextEditingController();
  final TextEditingController searchUnitController = TextEditingController();

  //controllers
  final TextEditingController versionController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController userTypeController = TextEditingController();
  final TextEditingController passWordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController searchCategoryController =
      TextEditingController();
  final TextEditingController mobileNoController = TextEditingController();
  final TextEditingController emailIdController = TextEditingController();
  final TextEditingController defaultStatusController = TextEditingController();
  final TextEditingController categoryNameController = TextEditingController();

  final TextEditingController workingStatusController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController searchStatusController = TextEditingController();
  final TextEditingController searchEnquiryController = TextEditingController();
  final TextEditingController searchStageController = TextEditingController();
  final TextEditingController searchSourceCategoryController =
      TextEditingController();
  final TextEditingController searchCustomFieldController =
      TextEditingController();

  final TextEditingController searchEnquiryForController =
      TextEditingController();
  final TextEditingController searchDocumentTypeController =
      TextEditingController();
  final TextEditingController searchCheckListController =
      TextEditingController();
  final TextEditingController searchTaskTypeController =
      TextEditingController();
  final TextEditingController departmentUserController =
      TextEditingController();
  final TextEditingController employeeCodeController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController dateOfJoinController = TextEditingController();
  //status controllers
  final TextEditingController statusController = TextEditingController();
  final TextEditingController whatsappTemplateIdController =
      TextEditingController();
  final TextEditingController templateIdController =
      TextEditingController();

  final TextEditingController folloupController = TextEditingController();
  final TextEditingController statusDurationController =
      TextEditingController();

  final TextEditingController isRegisterController = TextEditingController();
  final TextEditingController viewInController = TextEditingController();
  final TextEditingController stageStatusController = TextEditingController();
  final TextEditingController progressValueController = TextEditingController();
  final TextEditingController sourceCategoryEnquiryController =
      TextEditingController();
  final TextEditingController projectController = TextEditingController();
  final TextEditingController searchProjectController = TextEditingController();
  final TextEditingController projectTypeController = TextEditingController();
  final TextEditingController searchProjectTypeController =
      TextEditingController();

  //enquiry source
  final TextEditingController enquirySourceController = TextEditingController();
//STAGE
  final TextEditingController stageController = TextEditingController();
//source category
  final TextEditingController sourceCategoryController =
      TextEditingController();

  //enquiry for
  final TextEditingController enquiryForController = TextEditingController();

  //document type
  final TextEditingController documentTypeController = TextEditingController();

  //checklist
  final TextEditingController checkListController = TextEditingController();

  //custom field
  final TextEditingController fieldNameController = TextEditingController();
  final TextEditingController fieldTypeController = TextEditingController();
  final TextEditingController fieldListController = TextEditingController();
  List<String> fieldListItems = [];

  //tasktype
  final TextEditingController taskTypeController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController orderByController = TextEditingController();
  final TextEditingController departmentTaskController =
      TextEditingController();
  final TextEditingController statusTaskController = TextEditingController();
  final TextEditingController taskTypeDescriptionController =
      TextEditingController();

//status
  final TextEditingController statusPageSearchController =
      TextEditingController();
  final TextEditingController statusPageController = TextEditingController();
  final TextEditingController statusFollowUpController =
      TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController searchDepartmentController =
      TextEditingController();

  final TextEditingController searchBranchController = TextEditingController();
  final TextEditingController branchController = TextEditingController();

  //expense type
  final TextEditingController searchExpenseTypeController =
      TextEditingController();
  final TextEditingController expenseTypeController = TextEditingController();

  //location
  final TextEditingController searchLocationController =
      TextEditingController();
  final TextEditingController locationController = TextEditingController();

  //Campaign
  final TextEditingController campaignNameController = TextEditingController();
  final TextEditingController campaignIdStringController =
      TextEditingController();
  final TextEditingController searchCampaignController =
      TextEditingController();

  //Supplier
  final TextEditingController searchSupplierController =
      TextEditingController();
  final TextEditingController supplierNameController = TextEditingController();
  TextEditingController supplierAddressController = TextEditingController();
  TextEditingController supplierAddress1Controller = TextEditingController();
  TextEditingController supplierAddress2Controller = TextEditingController();
  TextEditingController supplierAddress3Controller = TextEditingController();
  TextEditingController supplierPhoneController = TextEditingController();
  TextEditingController supplierMobileController = TextEditingController();
  TextEditingController supplierEmailController = TextEditingController();
  TextEditingController supplierGstNoController = TextEditingController();
  TextEditingController supplierOpeningBalanceController =
      TextEditingController();

  //lists
  List<BranchModel> _branchModel = [];
  List<BranchModel> _allBranchModel = [];
  List<BranchModel> get branchModel => _branchModel;
  List<GetUserModel> _searchUserDetails = [];
  List<GetUserModel> get searchUserDetails => _searchUserDetails;
  List<SearchLeadStatusModel> _searchLeadType = [];
  List<SearchLeadStatusModel> get searchType => _searchLeadType;
  List<SupplierModel> _searchSupplier = [];
  List<SupplierModel> get searchSupplier => _searchSupplier;
  List<SubUsersDatum> _searchSubUsers = [];
  List<SubUsersDatum> get searchSubUsers => _searchSubUsers;
  List<CustomFieldTypeModel> _customFieldTypeModelList = [];
  List<CustomFieldTypeModel> get customFieldTypeModelList =>
      _customFieldTypeModelList;
  List<SearchUserTypeModel> _searchUserType = [];
  List<SearchUserTypeModel> get searchUserType => _searchUserType;
  List<SearchWorkingStatusModel> _searchWorkingStatus = [];
  List<SearchWorkingStatusModel> get searchWorkingStatus =>
      _searchWorkingStatus;
  List<GetMenuPermissionModel> _getMenuPermission = [];
  List<GetMenuPermissionModel> get getMenu => _getMenuPermission;
  List<EnquirySourceModel> _searchEnquiryStatus = [];
  List<EnquirySourceModel> get searchEnquiryStatus => _searchEnquiryStatus;
  //stage
  List<StageModel> _searchStage = [];
  List<StageModel> get searchStage => _searchStage;
  //source category
  List<SourceCategoryModel> _searchSourceCategory = [];
  List<SourceCategoryModel> get searchSourceCategory => _searchSourceCategory;
  List<EnquiryForModel> _searchEnquiryFor = [];
  List<EnquiryForModel> get searchEnquiryFor => _searchEnquiryFor;
  List<MenuPermissionModel> _showMenu = [];
  List<MenuPermissionModel> get showMenu => _showMenu;
  List<DocumentTypeModel> _documentType = [];
  List<DocumentTypeModel> get documentType => _documentType;
  List<CustomFieldModel> customFieldModelList = [];
  List<ExpenseTypeModel> _expenseTypeList = [];
  List<ExpenseTypeModel> get expenseTypeList => _expenseTypeList;
  List<CustomerModel> _customerTypeList = [];
  List<CustomerModel> get customerTypeList => _customerTypeList;
  List<TaxSlabModel> _taxSlabModel = [];
  List<TaxSlabModel> get taxSlabModel => _taxSlabModel;

  List<SearchStatusModel> _status = [];
  List<SearchStatusModel> get status => _status;
  List<CheckListTypeModel> _checkListType = [];
  List<CheckListTypeModel> get checkListType => _checkListType;
  List<TaskTypeModel> _taskType = [];
  List<TaskTypeModel> get taskType => _taskType;
  List<DepartmentModel> _departmentModel = [];
  List<DepartmentModel> get departmentModel => _departmentModel;
  List<LocationModel> _locationModelList = [];
  List<LocationModel> get locationModelList => _locationModelList;

  List<CampaignModel> _campaignList = [];
  List<CampaignModel> get campaignList => _campaignList;

  bool get allowAppLogin => _allowAppLogin;
  int _selectedUserTypeId = -1;
  int _selectedWorkingStatusId = -1;
  int _selectedDefaultStatusId = -1;

  int _selectedDepartmentId = -1;
  List<CategoryModel> _searchCategory = [];
  List<CategoryModel> get searchCategory => _searchCategory;
  bool get passwordVisible => _passwordVisible;
  bool get isSavingTeam => _isSavingTeam;
  int _stageId = 0;
  int get stageId => _stageId;
  int _sourceCategoryId = 0;
  int get sourceCategoryId => _sourceCategoryId;
  int _fieldNameid = 0;
  int get fieldNameid => _fieldNameid;

  int? editingIndex;
  bool get newpasswordVisible => _newpasswordVisible;
  int get selectedUserTypeId => _selectedUserTypeId;
  int get selectedWorkingStatusId => _selectedWorkingStatusId;
  int get selectedDefaultStatusId => _selectedDefaultStatusId;

  int get selectedDepartmentId => _selectedDepartmentId;
  List<UnitModel> _searchUnit = [];
  List<UnitModel> get searchUnit => _searchUnit;
  int? selectedUserId;
  int? _selectedFollowUp;
  int? get selectedFollowUp => _selectedFollowUp;
  int _viewInId = 0;
  int get viewInId => _viewInId;
  int? _formViewInId;
  int? get formViewInId => _formViewInId;

  dynamic _isRegister;
  dynamic get isRegister => _isRegister;

  final Map<int, int> _menuIsViewMap = {};
  Map<int, int> get menuIsViewMap => _menuIsViewMap;
  final Map<int, int> _menuIsEditMap = {};
  Map<int, int> get menuIsEditMap => _menuIsEditMap;
  final Map<int, int> _menuIsSaveMap = {};
  Map<int, int> get menuIsSaveMap => _menuIsSaveMap;
  final Map<int, int> _menuIsDeleteMap = {};
  Map<int, int> get menuIsDeleteMap => _menuIsDeleteMap;
  //show checkbox
  final Map<int, int> _showView = {};
  Map<int, int> get showView => _showView;
  final Map<int, int> _showEdit = {};
  Map<int, int> get showEdit => _showEdit;
  final Map<int, int> _showSave = {};
  Map<int, int> get showSave => _showSave;
  final Map<int, int> _showDelete = {};
  Map<int, int> get showDelete => _showDelete;

  List<Company> _companyDetails = [];
  List<Company> get companyDetails => _companyDetails;
  String logo = '';
  String title = '';
  String notificationTopic = '';
  bool _isLogoLoading = false;
  bool get isLogoLoading => _isLogoLoading;

  String get displayLogo {
    if (logo.isNotEmpty) {
      if (logo.startsWith('http')) {
        return logo;
      } else {
        return "${ApiConfig.imgBaseUrl}$logo";
      }
    }
    return AppStyles.logo();
  }

  String get displayTitle => title.isNotEmpty ? title : AppStyles.name();

  String get currentNotificationTopic => notificationTopic;

  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailBranchController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();
  final TextEditingController contactPersonController = TextEditingController();
  final TextEditingController gstNoController = TextEditingController();
  final TextEditingController panCardNoController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController bankHolderNameController =
      TextEditingController();
  final TextEditingController bankAccountNoController = TextEditingController();
  final TextEditingController bankBranchController = TextEditingController();
  final TextEditingController ifscCodeController = TextEditingController();
  final TextEditingController logoController = TextEditingController();
  final TextEditingController branchCampaignController =
      TextEditingController();
  final TextEditingController departmentCampaignController =
      TextEditingController();
  CustomFieldTypeModel _selectedCustomFieldType = CustomFieldTypeModel();
  CustomFieldTypeModel get selectedCustomFieldType => _selectedCustomFieldType;
  //company
  final TextEditingController cnameController = TextEditingController();
  final TextEditingController caddress1Controller = TextEditingController();
  final TextEditingController caddress2Controller = TextEditingController();
  final TextEditingController caddress3Controller = TextEditingController();
  final TextEditingController caddress4Controller = TextEditingController();
  final TextEditingController cphoneController = TextEditingController();
  final TextEditingController cmobileController = TextEditingController();
  final TextEditingController cemailController = TextEditingController();
  final TextEditingController cgstNoController = TextEditingController();
  final TextEditingController cpanNoController = TextEditingController();
  final TextEditingController ccinNoController = TextEditingController();

  final List<Uint8List> _images = [];
  List<Uint8List> get images => _images;
  String uploadedFilePath = '';

  int _toggleValue = 0;
  int _enquiryForMandatory = 0;
  int _enquirySourceMandatory = 0;
  int _consumerNameMandatory = 0;
  int _consumerContactNoMandatory = 0;
  int _leadInSales = 0;
  int _quotationItem = 0;
  int _additionalExpense = 0;
  int? _selectedStatusId;

  int get toggleValue => _toggleValue;
  int get enquiryForMandatory => _enquiryForMandatory;
  int get enquirySourceMandatory => _enquirySourceMandatory;
  int get consumerNameMandatory => _consumerNameMandatory;
  int get consumerContactNoMandatory => _consumerContactNoMandatory;
  int get leadInSales => _leadInSales;
  int get quotationItem => _quotationItem;
  int get additionalExpense => _additionalExpense;

  int? _selectedBranchId = -1;
  int? get selectedBranchId => _selectedBranchId;

  int _isOTPChecked = 0;
  int get isOTPChecked => _isOTPChecked;
  int _isFeedbackChecked = 0;
  int get isFeedbackChecked => _isFeedbackChecked;
  int? get selectedStatusId => _selectedStatusId;

  List<DepartmentModel> _selectedTransferDepartments = [];
  List<DepartmentModel> get selectedTransferDepartments =>
      _selectedTransferDepartments;

  void toggleTransferDepartment(DepartmentModel department) {
    bool exists = _selectedTransferDepartments
        .any((element) => element.departmentId == department.departmentId);
    if (exists) {
      _selectedTransferDepartments.removeWhere(
          (element) => element.departmentId == department.departmentId);
    } else {
      _selectedTransferDepartments.add(department);
    }
    _notify();
  }

  void clearTransferDepartments() {
    _selectedTransferDepartments.clear();
    _notify();
  }

  void setTransferDepartments(List<DepartmentModel> departments) {
    _selectedTransferDepartments = List.from(departments);
    _notify();
  }

  List<ProjectTypeModel> _projectTypeList = [];
  List<ProjectTypeModel> get projectTypeList => _projectTypeList;
  List<ProjectModel> _projectList = [];
  List<ProjectModel> get projectList => _projectList;

  set selectedBranchId(int? id) {
    _selectedBranchId = id;
    _notify();
  }

  int? _selectedFilterBranchId = 0;
  int? get selectedFilterBranchId => _selectedFilterBranchId;

  set selectedFilterBranchId(int? id) {
    _selectedFilterBranchId = id ?? 0;
    _notify();
  }

  int? _selectedFilterDepartmentId = 0;
  int? get selectedFilterDepartmentId => _selectedFilterDepartmentId;

  set selectedFilterDepartmentId(int? id) {
    _selectedFilterDepartmentId = id ?? 0;
    _notify();
  }

  void clearUserFilters() {
    searchController.clear();
    _selectedFilterBranchId = 0;
    _selectedFilterDepartmentId = 0;
    _notify();
  }

  // Inventory Customer search controller
  final TextEditingController searchInventoryCustomerController =
      TextEditingController();
  // Inventory Customer controllers (separate from existing customer code)
  final TextEditingController inventoryCustomerNameController =
      TextEditingController();
  TextEditingController inventoryCustomerAddressController =
      TextEditingController();
  TextEditingController inventoryCustomerAddress1Controller =
      TextEditingController();
  TextEditingController inventoryCustomerAddress2Controller =
      TextEditingController();
  TextEditingController inventoryCustomerAddress3Controller =
      TextEditingController();
  TextEditingController inventoryCustomerPhoneController =
      TextEditingController();
  TextEditingController inventoryCustomerMobileController =
      TextEditingController();
  TextEditingController inventoryCustomerEmailController =
      TextEditingController();
  TextEditingController inventoryCustomerGstNoController =
      TextEditingController();
  TextEditingController inventoryCustomerOpeningBalanceController =
      TextEditingController();
  //inventory sales controller
  final TextEditingController salesCustomerNameController =
      TextEditingController();
  TextEditingController salesInvoicenoController = TextEditingController();
  TextEditingController salesAddressController = TextEditingController();
  TextEditingController salesInvoicedateController = TextEditingController();
  // Inventory Customer list
  List<InventoryCustomerModel> _searchInventoryCustomer = [];
  List<InventoryCustomerModel> get searchInventoryCustomer =>
      _searchInventoryCustomer;

  List<LeadCustomerModel> _searchLeadCustomer = [];
  List<LeadCustomerModel> get searchLeadCustomer => _searchLeadCustomer;

  Future<void> saveBranch({
    required BuildContext context,
    required String branchId,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveBranch,
          data: {
            "branch_id": branchId,
            "branch_name": branchController.text,
            "address": addressController.text,
            "phone": phoneController.text,
            "pincode": pinCodeController.text,
            "email": emailBranchController.text,
            "contact_person": contactPersonController.text,
            "logo": logoController.text,
            "gst_no": gstNoController.text,
            "pan_card_no": panCardNoController.text,
            "bank_name": bankNameController.text,
            "bank_holder_name": bankHolderNameController.text,
            "bank_account_no": bankAccountNoController.text,
            "bank_branch": bankBranchController.text,
            "ifsc_code": ifscCodeController.text
          });

      if (response!.statusCode == 200) {
        branchController.clear();
        addressController.clear();
        phoneController.clear();
        pinCodeController.clear();
        emailBranchController.clear();
        contactPersonController.clear();
        logoController.clear();
        gstNoController.clear();
        panCardNoController.clear();
        bankNameController.clear();
        bankHolderNameController.clear();
        bankAccountNoController.clear();
        bankBranchController.clear();
        ifscCodeController.clear();
        final data = response.data;
        searchBranch(context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void clearBranchFields() {
    branchController.clear();
    addressController.clear();
    phoneController.clear();
    pinCodeController.clear();
    emailBranchController.clear();
    contactPersonController.clear();
    logoController.clear();
    gstNoController.clear();
    panCardNoController.clear();
    bankNameController.clear();
    bankHolderNameController.clear();
    bankAccountNoController.clear();
    bankBranchController.clear();
    ifscCodeController.clear();
    branchCampaignController.clear();
  }

  void searchBranch(BuildContext context, {String query = ''}) async {
    try {
      if (_allBranchModel.isEmpty || query.isEmpty) {
        final response =
            await _apiClient.get(endPoint: ApiEndpoints.getAllBranch);

        if (response.statusCode == 200) {
          final data = response.data;

          if (data != null && data['success'] == true) {
            List<dynamic> branchList = data['data'];

            _allBranchModel =
                branchList.map((item) => BranchModel.fromJson(item)).toList();
          }
        }
      }

      if (query.isEmpty) {
        _branchModel = List.from(_allBranchModel);
      } else {
        _branchModel = _allBranchModel
            .where((b) => (b.branchName ?? '')
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
      }
      _notify();
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchCampaignData(String query, BuildContext context) async {
    try {
      final response = await _apiClient.get(
          endPoint: "${ApiEndpoints.getCampaignList}?Campaign_Name=$query");

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          List<dynamic> campaignListData;
          if (data is List) {
            campaignListData = data;
          } else if (data is Map &&
              data['success'] == true &&
              data['data'] != null) {
            campaignListData = data['data'];
          } else {
            return;
          }
          _campaignList = campaignListData
              .map((item) => CampaignModel.fromJson(item))
              .toList();
          _notify();
        }
      }
    } catch (e) {
      log('Exception occurred in searchCampaignData: $e');
    }
  }

  Future<void> saveCampaign({
    required BuildContext context,
    required String campaignId,
    required String userIds,
    required int enquirySourceId,
    required String enquirySourceName,
    required int enquiryForId,
    required String enquiryForName,
  }) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveCampaign,
          data: {
            "Campaign_Id": int.parse(campaignId),
            "Campaign_Name": campaignNameController.text,
            "Campaign_Id_String": campaignIdStringController.text,
            "User_Ids": userIds,
            "Enquiry_Source_Id": enquirySourceId,
            "Enquiry_Source_Name": enquirySourceName,
            "Enquiry_For_Id": enquiryForId,
            "Enquiry_For_Name": enquiryForName,
          });

      if (response != null && response.statusCode == 200) {
        campaignNameController.clear();
        campaignIdStringController.clear();
        searchCampaignData('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
      } else {
        GlobalLoader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save campaign')),
        );
      }
    } catch (e) {
      GlobalLoader.stopLoader(context);
      log('Exception occurred in saveCampaign: $e');
    }
  }

  Future<CampaignModel?> getCampaignById(
      BuildContext context, String campaignId) async {
    try {
      final response = await _apiClient.get(
          endPoint: "${ApiEndpoints.getCampaignById}?Campaign_Id=$campaignId");

      if (response.statusCode == 200) {
        final data = response.data;
        // API returns: { "campaign": {...}, "users": [{"User_Id": X}, ...] }
        if (data != null && data['campaign'] != null) {
          final campaignMap =
              Map<String, dynamic>.from(data['campaign'] as Map);
          final usersList = (data['users'] as List<dynamic>?) ?? [];
          // Build comma-separated User_Ids string from the users array
          final userIdsStr = usersList
              .map((u) => (u['User_Id'] ?? 0).toString())
              .where((s) => s != '0')
              .join(',');
          campaignMap['User_Ids'] = userIdsStr;
          return CampaignModel.fromJson(campaignMap);
        }
      }
    } catch (e) {
      log('Exception occurred in getCampaignById: $e');
    }
    return null;
  }

  Future<void> deleteCampaign(BuildContext context, int campaignId) async {
    // Optimistic UI update: Remove from list immediately for "quick and fast" feel
    final campaignIndex =
        _campaignList.indexWhere((element) => element.campaignId == campaignId);
    if (campaignIndex == -1) return;

    final removedCampaign = _campaignList[campaignIndex];
    _campaignList.removeAt(campaignIndex);
    _notify();

    try {
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteCampaign,
          data: {"Campaign_Id": campaignId});

      if (response != null && response.statusCode == 200) {
        // Even though it was successful, we refresh to ensure state consistency with server
        searchCampaignData('', context);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Campaign deleted successfully')),
          );
        }
      } else {
        // Revert on failure
        _campaignList.insert(campaignIndex, removedCampaign);
        _notify();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete campaign')),
          );
        }
      }
    } catch (e) {
      // Revert on error
      _campaignList.insert(campaignIndex, removedCampaign);
      _notify();
      log('Exception occurred in deleteCampaign: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred during deletion')),
        );
      }
    }
  }

  Future<void> saveCustomField(
      BuildContext context, CustomFieldModel customFieldModel) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      // Use customFieldTypeId to determine which list to populate
      if (customFieldModel.customFieldTypeId == 3) {
        customFieldModel.dropDownValues = fieldListItems;
      } else if (customFieldModel.customFieldTypeId == 5) {
        customFieldModel.checkBoxValues = fieldListItems;
      }
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveCustomField,
          data: customFieldModel.toJson());

      if (response!.statusCode == 200) {
        final data = response.data;

        getCustomField(context);
        _notify();
        if (data != null) {}
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<List<CustomFieldModel>>? getCustomField(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getCustomField);
      print(response.data);
      if (response.statusCode == 200) {
        final body = response.data;
        if (body != null) {
          customFieldModelList = (body as List<dynamic>)
              .map((item) => CustomFieldModel.fromJson(item))
              .toList();
          _notify();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      print('Exception occured: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('An error occured')));
    }
    return customFieldModelList;
  }

  String _customFieldSearchQuery = '';
  String get customFieldSearchQuery => _customFieldSearchQuery;

  void searchCustomField(String query) {
    _customFieldSearchQuery = query;
    _notify();
  }

  Future<bool?> deleteCustomField(
      BuildContext context, String customfieldId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteCustomField,
          data: {"Custom_Field_Id": customfieldId});
      if (response != null && response.statusCode == 200) {
        final data = response.data;
        print("sdfgf $data");

        int id = int.parse(data[0]["p_custom_field_id"].toString());
        if (id > 0) {
          GlobalLoader.stopLoader(context);
          showToastInDialog("Success", context);
        } else {
          showToastInDialog("Not deleted", context);

          GlobalLoader.stopLoader(context);
        }
        _notify();
        return id > 0;
      } else {
        showToastInDialog("'Failed to delete custom field'", context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      GlobalLoader.stopLoader(context);
    }
    return false;
  }

  Future<void> deleteBranch(BuildContext context, int branchId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteBranch, data: {"branch_id": branchId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['branch_id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an branch Type \n that is currently in use");
        } else {
          searchBranch(context);
          branchController.clear();
          addressController.clear();
          phoneController.clear();
          pinCodeController.clear();
          emailBranchController.clear();
          contactPersonController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Branch deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete branch')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void setToggleValue(int value) {
    _toggleValue = value;
    _notify();
  }

  void setEnquiryForMandatory(int value) {
    _enquiryForMandatory = value;
    _notify();
  }

  void setEnquirySourceMandatory(int value) {
    _enquirySourceMandatory = value;
    _notify();
  }

  void setConsumerNameMandatory(int value) {
    _consumerNameMandatory = value;
    _notify();
  }

  void setConsumerContactNoMandatory(int value) {
    _consumerContactNoMandatory = value;
    _notify();
  }

  void setLeadInSales(int value) {
    _leadInSales = value;
    _notify();
  }

  void setQuotationItem(int value) {
    _quotationItem = value;
    _notify();
  }

  void setAdditionalExpense(int value) {
    _additionalExpense = value;
    _notify();
  }

  void setSelectedMenu(String menu) {
    _selectedMenu = menu;
    _notify();
  }

  void toggle() {
    _toggleValue = _toggleValue == 1 ? 0 : 1;
    _notify();
  }

  void toggleOTPCheckbox(bool value) {
    _isOTPChecked = value ? 1 : 0;
    print(_isOTPChecked.toString());
    _notify();
  }

  void setFollowupId(int id) {
    _selectedStatusId = id;
    _notify();
  }

  void toggleFeedbackCheckbox(bool value) {
    _isFeedbackChecked = value ? 1 : 0;
    print(_isFeedbackChecked.toString());
    _notify();
  }

  Future<void> searchSupplierApi(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchSupplier}?Supplier_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final newData = data['data'];
          print(newData);
          _searchSupplier = (newData as List<dynamic>)
              .map((item) => SupplierModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> addSupplier({
    required BuildContext context,
    required String statusId,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveSupplier,
          data: {
            'Supplier_Id': statusId,
            'Supplier_Name': supplierNameController.text.trim(),
            'Address': supplierAddressController.text.trim(),
            'Address1': supplierAddress1Controller.text.trim(),
            'Address2': supplierAddress2Controller.text.trim(),
            'Address3': supplierAddress3Controller.text.trim(),
            'PhoneNo': supplierPhoneController.text.trim(),
            'MobileNo': supplierMobileController.text.trim(),
            'Email': supplierEmailController.text.trim(),
            'GSTNO': supplierGstNoController.text.trim(),
            'OpeningBalance': supplierOpeningBalanceController.text.isEmpty
                ? '0'
                : supplierOpeningBalanceController.text.trim(),
          });

      if (response!.statusCode == 200) {
        supplierClear();

        final data = response.data;
        searchSupplierApi('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        searchSupplierController.clear();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void supplierClear() {
    supplierNameController.clear();
    supplierAddressController.clear();
    supplierAddress1Controller.clear();
    supplierAddress2Controller.clear();
    supplierAddress3Controller.clear();
    supplierPhoneController.clear();
    supplierMobileController.clear();
    supplierEmailController.clear();
    supplierGstNoController.clear();
    supplierOpeningBalanceController.clear();
  }

  void deleteSupplier(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteSupplier}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Enquiry_Source_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Supplier \n that is currently in use on the Lead page!");
        } else {
          searchSupplierApi('', context);
          supplierClear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Supplier deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Supplier')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void updateMenuPermission(int menuId, String permissionType, int value) {
    final menuIndex =
        _getMenuPermission.indexWhere((menu) => menu.menuId == menuId);
    if (menuIndex != -1) {
      final updatedMenu = _getMenuPermission[menuIndex].copyWith(
        isView: permissionType == 'isView'
            ? value
            : _getMenuPermission[menuIndex].isView,
        isSave: permissionType == 'isSave'
            ? value
            : _getMenuPermission[menuIndex].isSave,
        isEdit: permissionType == 'isEdit'
            ? value
            : _getMenuPermission[menuIndex].isEdit,
        isDelete: permissionType == 'isDelete'
            ? value
            : _getMenuPermission[menuIndex].isDelete,
      );
      _getMenuPermission[menuIndex] = updatedMenu;
      _notify();
    }
  }

  Future<void> getSubUsers(String userdetailsId, BuildContext context,
      {Function(List<SubUsersDatum>)? onSubUsersLoaded}) async {
    try {
      final response = await _apiClient.get(
        endPoint: '${ApiEndpoints.getUsersSub}/$userdetailsId',
      );

      if (response.statusCode == 200) {
        final body = response.data;

        if (body != null && body['SubUsersData'] != null) {
          final List<dynamic> subUsersList = body['SubUsersData'];

          _searchSubUsers =
              subUsersList.map((item) => SubUsersDatum.fromJson(item)).toList();

          // Call the optional callback with the loaded sub-users
          if (onSubUsersLoaded != null) {
            onSubUsersLoaded(_searchSubUsers);
          }

          _notify();
        } else {
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(content: Text('No sub-users found')),
          // );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> getCustomFieldDropDown(BuildContext context) async {
    try {
      final response = await _apiClient.get(
        endPoint: ApiEndpoints.getCustomFieldType,
      );
      print(response.data);

      if (response.statusCode == 200) {
        final body = response.data;

        if (body != null) {
          _customFieldTypeModelList = (body as List<dynamic>)
              .map((item) => CustomFieldTypeModel.fromJson(item))
              .toList();

          // Call the optional callback with the loaded sub-users

          _notify();
        } else {
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(content: Text('No sub-users found')),
          // );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> getSearchLeadStatus(
      String query, String viewId, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      // Use provided query or fall back to controller text
      String searchQuery = query;

      // Build endpoint and include ViewIn_Id only when provided
      String endPoint =
          '${ApiEndpoints.searchStatus}?status_Name=$searchQuery&Page_Index=1&PageSize=1000';
      if (viewId.isNotEmpty) {
        endPoint =
            '${ApiEndpoints.searchStatus}?status_Name=$searchQuery&ViewIn_Id=$viewId&Page_Index=1&PageSize=1000';
      }
      final response = await _apiClient.get(endPoint: endPoint);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          // Handle both list and map responses
          if (data is List<dynamic>) {
            _searchLeadType = data
                .map((item) => SearchLeadStatusModel.fromJson(item))
                .toList();
          } else if (data is Map<String, dynamic> && data.containsKey('data')) {
            _searchLeadType = (data['data'] as List<dynamic>)
                .map((item) => SearchLeadStatusModel.fromJson(item))
                .toList();
          } else {
            _searchLeadType = [];
          }
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteUser(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteStatus}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['status_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Lead Status \n that is currently in use on the Lead page!");
        } else {
          _searchUserDetails
              .removeWhere((user) => user.userDetailsId == userId);
          getSearchLeadStatus(
              searchStatusController.text, viewInId.toString(), context);
          _notify();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lead Status deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete user')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteEnquiry(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteEnquiry}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Enquiry_Source_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Enquiry Source \n that is currently in use on the Lead page!");
        } else {
          _searchEnquiryStatus
              .removeWhere((user) => user.enquirySourceId == userId);
          searchEnquiryStatusData('', context);
          enquirySourceController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Enquiry deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete enquiry')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteStage(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteStage}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Stage_Id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an stage \n that is currently in use on the Lead page!");
        } else {
          _searchStage.removeWhere((user) => user.stageId == userId);
          searchStageData('', context);
          searchStageController.clear();
          stageController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Stage deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to Stage enquiry')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteSourceCategory(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteSourceCategory}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Stage_Id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Source Category \n that is currently in use on the Lead page!");
        } else {
          _searchStage.removeWhere((user) => user.stageId == userId);
          searchsourceCategoryData('', context);
          searchSourceCategoryController.clear();
          sourceCategoryController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Source Category deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Source Category')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> addCategoryName({
    required BuildContext context,
    required String statusId,
    required String statusName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addCategory,
          data: {"Category_Id": statusId, "Category_Name": statusName});

      if (response!.statusCode == 200) {
        categoryNameController.clear();

        final data = response.data;
        searchCategoryApi('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        searchCategoryController.clear();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addUnitName({
    required BuildContext context,
    required String statusId,
    required String statusName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addUnit,
          data: {"Unit_Id": statusId, "Unit_Name": statusName});

      if (response!.statusCode == 200) {
        unitNameController.clear();

        final data = response.data;
        searchUnitApi('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        searchUnitController.clear();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void deleteUnit(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteUnit}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Enquiry_Source_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Unit \n that is currently in use on the Lead page!");
        } else {
          searchUnitApi('', context);
          unitNameController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unit deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Unit')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteCategory(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteCategory}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Category_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Category \n that is currently in use on the Lead page!");
        } else {
          searchCategoryApi('', context);
          categoryNameController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Category')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> saveMenuPermission({
    required BuildContext context,
    required int userId,
    required List<UserMenuSelection> menuPermissions,
  }) async {
    try {
      GlobalLoader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();

      final menuSelectionModel = MenuSelectionModel(
        userId: userId,
        userMenuSelection: menuPermissions,
      );

      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveMenuPermission,
        data: menuSelectionModel.toJson(),
      );

      if (response?.statusCode == 200) {
        final data = response?.data;
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
        getMenuPermissionData(userId.toString(), context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server error')),
        );

        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      const errorMessage = 'An error occurred';
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(errorMessage)),
      );

      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> getUserDetails(String query, BuildContext context) async {
    try {
      // GlobalLoader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String url = '${ApiEndpoints.searchUser}?user_details_Name=$query';
      if (selectedFilterDepartmentId != null &&
          selectedFilterDepartmentId != 0) {
        url += '&Department_Id=$selectedFilterDepartmentId';
      }
      if (selectedFilterBranchId != null && selectedFilterBranchId != 0) {
        url += '&Branch_Id=$selectedFilterBranchId';
      }

      final response = await _apiClient.get(endPoint: url);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          List<GetUserModel> allUsers = (data as List<dynamic>)
              .map((item) => GetUserModel.fromJson(item))
              .toList();

          if (selectedFilterDepartmentId != null &&
              selectedFilterDepartmentId != 0) {
            allUsers = allUsers
                .where((user) =>
                    user.departmentId == selectedFilterDepartmentId.toString())
                .toList();
          }
          if (selectedFilterBranchId != null && selectedFilterBranchId != 0) {
            allUsers = allUsers
                .where((user) =>
                    user.branchId == selectedFilterBranchId.toString())
                .toList();
          }
          _searchUserDetails = allUsers;
        }
        _notify();
        // GlobalLoader.stopLoader(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        // GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      // GlobalLoader.stopLoader(context);
    }
  }

  Future<void> getMenuPermissionData(
      String userId, BuildContext context) async {
    try {
      log(userId);
      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getMenuPermission}/$userId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          var rawData = data as List<dynamic>;

          // Filter out permissions that are hidden by the backend (Menu_Status == 0)
          var filteredData =
              rawData.where((item) => (item['Menu_Status'] ?? 1) != 0).toList();

          _getMenuPermission = filteredData
              .map((item) => GetMenuPermissionModel.fromJson(item))
              .toList();
          _getMenuPermission
              .removeWhere((item) => item.menuId == 82 || item.menuId == 83);

          // Rename or add permission 55 as Print Quotation 2
          bool has55 = false;
          bool has32 = false;
          for (var i = 0; i < _getMenuPermission.length; i++) {
            if (_getMenuPermission[i].menuId == 55) {
              _getMenuPermission[i].menuName = 'Print Quotation 2';
              has55 = true;
            }
            if (_getMenuPermission[i].menuId == 32) {
              _getMenuPermission[i].menuName = 'Print Quotation 1';
              has32 = true;
            }
          }

          if (!has32) {
            _getMenuPermission.add(GetMenuPermissionModel(
                menuId: 32,
                menuName: 'Print Quotation 1',
                isView: 0,
                isSave: 0,
                isEdit: 0,
                isDelete: 0));
          }

          if (!has55) {
            _getMenuPermission.add(GetMenuPermissionModel(
                menuId: 55,
                menuName: 'Print Quotation 2',
                isView: 0,
                isSave: 0,
                isEdit: 0,
                isDelete: 0));
          }

          if (!_getMenuPermission.any((element) => element.menuId == 67)) {
            _getMenuPermission.add(GetMenuPermissionModel(
                menuId: 67,
                menuName: 'Voice Recording',
                isView: 0,
                isSave: 0,
                isEdit: 0,
                isDelete: 0));
          }

          // Register Dashboard Tabs and new Report IDs
          final Map<int, String> customPermissions = {
            49: 'Leads Overview',
            50: 'Work Overview',
            51: 'Task Overview',
            52: 'Task Summary',
            65: 'Balance Reports',
            72: 'Payment Reports',
            73: 'Upcoming Payment Reports',
            74: 'Total Outstanding Reports',
            75: 'Outstanding Reports',
            76: 'AMC Notification',
            77: 'Payment Reminders',
            84: 'Dashboard count',
            120: 'Lead Search',
          };

          for (var entry in customPermissions.entries) {
            for (var i = 0; i < _getMenuPermission.length; i++) {
              if (_getMenuPermission[i].menuId == entry.key) {
                _getMenuPermission[i].menuName = entry.value;
                break;
              }
            }
          }

          SharedPreferences preferences = await SharedPreferences.getInstance();
          String loginuserId = preferences.getString('userId') ?? "";
          if (loginuserId == userId) {
            _menuIsViewMap.clear();
            _menuIsEditMap.clear();
            _menuIsDeleteMap.clear();
            _menuIsSaveMap.clear();

            //view
            for (var permission in _getMenuPermission) {
              menuIsViewMap[permission.menuId] = permission.isView;
              menuIsEditMap[permission.menuId] = permission.isEdit;
              menuIsDeleteMap[permission.menuId] = permission.isDelete;
              menuIsSaveMap[permission.menuId] = permission.isSave;
            }

            // Example: Access IsView dynamically for Menu_Id = 1
            // log('IsView for Users: ${menuIsViewMap[1]}');
            // log('IsView for Settings: ${menuIsViewMap[2]}');
            // log('IsView for Leads: ${menuIsViewMap[3]}');
            // log('IsView for Customer: ${menuIsViewMap[4]}');
            // log('IsView for Lead Status: ${menuIsViewMap[5]}');
            // log('IsView for Enquiry Source: ${menuIsViewMap[6]}');
            // log('IsView for Reports: ${menuIsViewMap[7]}');
            // log('IsDelete for Users: ${menuIsDeleteMap[1]}');
            // log('IsDelete for Settings: ${menuIsDeleteMap[2]}');
            // log('IsDelete for Leads: ${menuIsDeleteMap[3]}');
            // log('IsDelete for Customer: ${menuIsDeleteMap[4]}');
            // log('IsDelete for Lead Status: ${menuIsDeleteMap[5]}');
            // log('IsDelete for Enquiry Source: ${menuIsDeleteMap[6]}');
            // log('IsDelete for Reports: ${menuIsDeleteMap[7]}');
          }
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchUnitApi(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchUnit}?Supplier_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final newData = data['data'];
          print(newData);
          _searchUnit = (newData as List<dynamic>)
              .map((item) => UnitModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchCategoryApi(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchCategory}?Supplier_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final newData = data['data'];
          print(newData);
          _searchCategory = (newData as List<dynamic>)
              .map((item) => CategoryModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteUserContent(BuildContext context, String userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteUser}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['user_details_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context, "Can not Delete User. Delete the follow up first ");
        } else {
          clearUserFilters();
          getUserDetails('', context);
          _notify();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lead Status deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete user')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchUserTypeDetails(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.searchUserType);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchUserType = (data as List<dynamic>)
              .map((item) => SearchUserTypeModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchWorkingStatusData(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: ApiEndpoints.searchWorkingStatus);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchWorkingStatus = (data as List<dynamic>)
              .map((item) => SearchWorkingStatusModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchEnquiryStatusData(
      String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint:
              '${ApiEndpoints.searchEnquiryStatus}?Enquiry_Source_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchEnquiryStatus = (data as List<dynamic>)
              .map((item) => EnquirySourceModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchStageData(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchStage}?Stage_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchStage = (data as List<dynamic>)
              .map((item) => StageModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchsourceCategoryData(
      String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint:
              '${ApiEndpoints.searchSourceCategoty}?Source_Category_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchSourceCategory = (data as List<dynamic>)
              .map((item) => SourceCategoryModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<List<CheckListCategoryModel>> getCheckListCategory(
      String query, BuildContext context) async {
    List<CheckListCategoryModel> categoryList = [];
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.searchCheckListCategory,
          data: {"Check_List_Category_Name": query});

      if (response?.statusCode == 200) {
        final data = response?.data;
        final newData = data['data'];
        if (newData != null) {
          categoryList = (newData as List<dynamic>)
              .map((item) => CheckListCategoryModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return categoryList;
  }

  Future<List<CheckListItemModel>> getCheckListItem(
      String query, BuildContext context) async {
    List<CheckListItemModel> categoryList = [];
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.searchCheckListItem,
          data: {"Check_List_Item_Name": query});

      if (response?.statusCode == 200) {
        final data = response?.data;
        final newData = data['data'];
        if (newData != null) {
          categoryList = (newData as List<dynamic>)
              .map((item) => CheckListItemModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return categoryList;
  }

  Future<void> addCheckListItem({
    required BuildContext context,
    required CheckListItemModel itemModel,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveCheckListItem, data: itemModel.toJson());

      GlobalLoader.stopLoader(context);

      if (response?.statusCode == 200) {
        final data = response!.data;
        final message = data["message"];

        showToastInDialog(message, context);

        if (data['success']) {
          Navigator.pop(context, true);
        }
      } else {
        showToastInDialog("Server Error", context);
      }
    } catch (e) {
      GlobalLoader.stopLoader(context);
      showToastInDialog("An error occurred", context);
    }
  }

  Future<List<CheckListCategoryModel>> getDocumentChecklistDetails(
      String checkListDocumentId, BuildContext context) async {
    List<CheckListCategoryModel> categoryList = [];
    try {
      final response = await _apiClient.get(
          endPoint:
              "${ApiEndpoints.getDocumentChecklistDetails}?Document_Check_List_Master_Id=$checkListDocumentId");

      if (response.statusCode == 200) {
        final data = response.data;
        final newData = data['data'];
        if (newData != null) {
          categoryList = (newData as List<dynamic>)
              .map((item) => CheckListCategoryModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return categoryList;
  }

  Future<List<DocumentChecklistModel>> getDocumentCheckList(
      BuildContext context) async {
    List<DocumentChecklistModel> dataList = [];
    try {
      final response = await _apiClient.get(
          endPoint: ApiEndpoints.getDocumentCheckList);

      if (response.statusCode == 200) {
        final data = response.data;
        final newData = data['data'];
        if (newData != null) {
          dataList = (newData as List<dynamic>)
              .map((item) => DocumentChecklistModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return dataList;
  }

  Future saveDocumentCheckList({
    required BuildContext context,
    required List<CheckListCategoryModel> categoryList,
    required DocumentChecklistModel checkListModel,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      List<CheckListItemModel> checkedItems = categoryList
          .expand<CheckListItemModel>((category) => (category.items ?? [])
              .where((item) => item.isChecked == true)
              .map((item) => item.copyWith(
                    checkListCategoryId: category.checkListCategoryId,
                    checkListCategoryName: category.checkListCategoryName,
                  )))
          .toList();
      var data = {
        "checkListData": checkListModel,
        "items": checkedItems,
      };

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveDocumentCheckList, data: data);

      GlobalLoader.stopLoader(context);

      if (response?.statusCode == 200) {
        final data = response!.data;
        final message = data["message"];

        showToastInDialog(message, context);

        if (data['success']) {
          getDocumentCheckList(context);
          Navigator.pop(context, true);
          _notify();
        }
      } else {
        showToastInDialog("Server Error", context);
      }
    } catch (e) {
      GlobalLoader.stopLoader(context);
      showToastInDialog("An error occurred", context);
    }
  }

  Future deleteChecklist(BuildContext context, int checkListMasterId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteDocumentCheckList,
          data: {"Document_Check_List_Master_Id": checkListMasterId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        final message = data["message"];
        int id = data["data"][0]["Deleted_Master_Id"];
        getDocumentCheckList(context);

        GlobalLoader.stopLoader(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete enquiry')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> addUser({
    required BuildContext context,
    required String userDetailsId,
    required String userDetailsName,
    required String password,
    required String workingStatus,
    required String userType,
    required String addressName1,
    required String addressName2,
    required String addressName3,
    required String addressName4,
    required String mobile,
    required String countryCodeName,
    required String gmail,
    required String departmentId,
    required String departmentName,
    required String branchId,
    required String branchName,
    required String appLogin,
  }) async {
    if (_isAddingUser) return;
    _isAddingUser = true;
    _notify();

    try {
      GlobalLoader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";
      String userName = preferences.getString('userName') ?? "";

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addUser,
          data: {
            "User_Details_Id": userDetailsId,
            "User_Details_Name": userDetailsName,
            "Password": password,
            "Working_Status": workingStatus,
            "User_Type": userType,
            "Address1": addressName1,
            "Address2": addressName2,
            "Address3": addressName3,
            "Address4": addressName4,
            "Mobile": mobile,
            "Country_Code_Name": countryCodeName,
            "Email": gmail,
            "Department_Id": departmentId,
            "Department_Name": departmentName,
            "Branch_Id": branchId,
            "Branch_Name": branchName,
            "Allow_App_Login": appLogin,
            "Employee_Code": employeeCodeController.text,
            "Designation": designationController.text,
            "DOJ": dateOfJoinController.text.toyyyymmdd(),
            "Transfer_Departments":
                _selectedTransferDepartments.map((e) => e.toJson()).toList(),
          });

      if (response!.statusCode == 200) {
        final data = response.data;

        clearUserFilters();
        await getUserDetails('', context);

        GlobalLoader.stopLoader(context);
        _isAddingUser = false;
        _notify();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
        _isAddingUser = false;
        _notify();
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
      _selectedTransferDepartments.clear();
      _isAddingUser = false;
      _notify();
    }
  }

  Future<void> addSubUserDetails({
    required BuildContext context,
    required String userDetailsId,
    required List<Map<String, dynamic>> subUsers,
  }) async {
    _isSavingTeam = true;
    _notify();

    try {
      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveSubUsers,
        data: {
          "User_Details_Id": userDetailsId,
          "Sub_User_Details": subUsers,
        },
      );

      _isSavingTeam = false;
      _notify();

      if (response!.statusCode == 200) {
        Navigator.pop(context);
        print(response.data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      _isSavingTeam = false;
      _notify();
    }
  }

  Future<List<UserEnquiryForModel>> getUserEnquiryFor(
      String userId, BuildContext context) async {
    List<UserEnquiryForModel> list = [];
    try {
      List<EnquiryForModel> masterList = [];
      try {
        final masterResponse = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchEnquiryFor}?Enquiry_For_Name=',
        );
        if (masterResponse.statusCode == 200 && masterResponse.data != null) {
          masterList = (masterResponse.data as List<dynamic>)
              .map((item) => EnquiryForModel.fromJson(item))
              .toList();
        }
      } catch (e) {
        print('Error fetching master Enquiry For: $e');
      }

      List<UserEnquiryForModel> userList = [];
      try {
        final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getUserEnquiryFor}/$userId',
        );
        if (response.statusCode == 200 &&
            response.data != null &&
            response.data['data'] != null) {
          final List<dynamic> dataList = response.data['data'];
          userList = dataList
              .map((item) => UserEnquiryForModel.fromJson(item))
              .toList();
        }
      } catch (e) {
        print('Error fetching user Enquiry For: $e');
      }

      for (var master in masterList) {
        final matchedUserItem = userList.firstWhere(
          (u) => u.enquiryForId == master.enquiryForId,
          orElse: () => UserEnquiryForModel(
            isview: 0,
            enquiryForId: master.enquiryForId,
            enquiryForName: master.enquiryForName,
            userId: int.tryParse(userId),
          ),
        );

        list.add(UserEnquiryForModel(
          userEnquiryForId: matchedUserItem.userEnquiryForId,
          userId: int.tryParse(userId),
          userDetailsName: matchedUserItem.userDetailsName,
          enquiryForId: master.enquiryForId,
          enquiryForName: master.enquiryForName,
          isview: matchedUserItem.isview,
          deleteStatus: master.deleteStatus,
        ));
      }
    } catch (e) {
      print('Exception occurred in getUserEnquiryFor: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred loading settings')),
      );
    }
    return list;
  }

  Future<List<UserEnquirySourceModel>> getUserEnquirySource(
      String userId, BuildContext context) async {
    List<UserEnquirySourceModel> list = [];
    try {
      List<EnquirySourceModel> masterList = [];
      try {
        final masterResponse = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchEnquiryStatus}?Enquiry_Source_Name=',
        );
        if (masterResponse.statusCode == 200 && masterResponse.data != null) {
          masterList = (masterResponse.data as List<dynamic>)
              .map((item) => EnquirySourceModel.fromJson(item))
              .toList();
        }
      } catch (e) {
        print('Error fetching master Enquiry Source: $e');
      }

      List<UserEnquirySourceModel> userList = [];
      try {
        final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getUserEnquirySource}/$userId',
        );
        if (response.statusCode == 200 &&
            response.data != null &&
            response.data['data'] != null) {
          final List<dynamic> dataList = response.data['data'];
          userList = dataList
              .map((item) => UserEnquirySourceModel.fromJson(item))
              .toList();
        }
      } catch (e) {
        print('Error fetching user Enquiry Source: $e');
      }

      for (var master in masterList) {
        final matchedUserItem = userList.firstWhere(
          (u) => u.enquirySourceId == master.enquirySourceId,
          orElse: () => UserEnquirySourceModel(
            isview: 0,
            enquirySourceId: master.enquirySourceId,
            enquirySourceName: master.enquirySourceName,
            userId: int.tryParse(userId),
          ),
        );

        list.add(UserEnquirySourceModel(
          userEnquirySourceId: matchedUserItem.userEnquirySourceId,
          userId: int.tryParse(userId),
          userDetailsName: matchedUserItem.userDetailsName,
          enquirySourceId: master.enquirySourceId,
          enquirySourceName: master.enquirySourceName,
          isview: matchedUserItem.isview,
          deleteStatus: master.deleteStatus,
        ));
      }
    } catch (e) {
      print('Exception occurred in getUserEnquirySource: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred loading settings')),
      );
    }
    return list;
  }

  Future<void> saveUserEnquiryForList({
    required BuildContext context,
    required String userId,
    required List<UserEnquiryForModel> updatedList,
  }) async {
    _isSavingUserEnquiryFor = true;
    _notify();

    try {
      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveUserEnquiryFor,
        data: {
          "user_id": int.parse(userId),
          "enquiry_for_list": updatedList
              .map((item) => {
                    "enquiry_for_id": item.enquiryForId ?? 0,
                    "isview": item.isview,
                  })
              .toList(),
        },
      );

      _isSavingUserEnquiryFor = false;
      _notify();

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == false || data['success'] == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save')),
          );
        } else {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      _isSavingUserEnquiryFor = false;
      _notify();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred during save')),
      );
    }
  }

  Future<void> saveUserEnquirySourceList({
    required BuildContext context,
    required String userId,
    required List<UserEnquirySourceModel> updatedList,
  }) async {
    _isSavingUserEnquirySource = true;
    _notify();

    try {
      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveUserEnquirySource,
        data: {
          "user_id": int.parse(userId),
          "enquiry_source_list": updatedList
              .map((item) => {
                    "enquiry_source_id": item.enquirySourceId ?? 0,
                    "isview": item.isview,
                  })
              .toList(),
        },
      );

      _isSavingUserEnquirySource = false;
      _notify();

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == false || data['success'] == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save')),
          );
        } else {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      _isSavingUserEnquirySource = false;
      _notify();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred during save')),
      );
    }
  }

  Future<void> addLeadStatus({
    required BuildContext context,
    required String statusId,
    required String statusName,
    required String statusOrder,
    required String followUp,
    required String isRegistered,
    required String colorCode,
    required dynamic customFields,
    required String whatsappTemplateId,
  }) async {
    try {
      GlobalLoader.showLoader(context);
      final dropDownProvider = context.read<DropDownBloc>().state;
      final leadProvider = context.read<LeadsBloc>();

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addLeadStatus,
          data: {
            "Status_Id": statusId,
            "Status_Name": statusName,
            "Status_Order": statusOrder,
            "Followup": followUp,
            "Is_Registered": isRegistered,
            "registered": isRegistered,
            "Color_Code": colorCode,
            "ViewIn_Id": formViewInId ?? 0,
            "ViewIn_Name": viewInController.text.toString(),
            "Stage_Id": stageId,
            "Stage_Name": stageStatusController.text.toString(),
            "Progress_Value": progressValueController.text.isEmpty
                ? "0"
                : progressValueController.text,
            "Custom_Fields": customFields,
            "Whatsapp_Template_Id": whatsappTemplateId,
            "Sub_Status": selectedSubStatusesForApi,
            "Is_transfer": _isTransfer ? 1 : 0,
            "Is_Time": _isTime ? 1 : 0,
            "Is_Transfer_Status": _isTransferStatus ? 1 : 0,
            "Transfer_Status": selectedTransferStatusesForApi,
            "Is_Send_User": _isSendUser ? 1 : 0,
            "Template_Id": int.tryParse(templateIdController.text) ?? 0,
            "Is_Link_Form": _isLinkForm ? 1 : 0,
            "Form_Id": int.tryParse(_selectedFormId) ?? 0,
            "Form_Name": _selectedFormName,
            "Is_Amount": _isAmount ? 1 : 0,
            "Department_Id": _selectedDepartmentId,
            "Department_Name": departmentController.text.toString(),
            "User_Id": dropDownProvider.selectedUserId,
            "User_Name": '',
            "Duration": int.tryParse(statusDurationController.text) ?? 0,
            "Create_New": _isCreateNew ? 1 : 0,
            "View_Date_Followup": _isShowFollowupDate ? 1 : 0,
          });

      if (response!.statusCode == 200) {
        // notifyListeners() might be enough to refresh the list,
        // but we don't clear form fields here to prevent flicker/reset before pop.
        getSearchLeadStatus(
            searchStatusController.text, viewInId.toString(), context);
        GlobalLoader.stopLoader(context);
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addEnquiryName({
    required BuildContext context,
    required String statusId,
    required String statusName,
    int isMoreDetails = 0,
    String contactPerson = '',
    String phone = '',
    String email = '',
    String website = '',
    String phone2 = '',
    String contact2 = '',
    String address = '',
    String description = '',
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final Map<String, dynamic> bodyData = {
        "Enquiry_Source_Id": statusId,
        "Enquiry_Source_Name": statusName,
        "Is_More_Details": isMoreDetails,
      };

      if (isMoreDetails == 1) {
        bodyData.addAll({
          "Contact_Person": contactPerson,
          "Phone": phone,
          "Email": email,
          "Website": website,
          "Phone_2": phone2,
          "Contact_2": contact2,
          "Address": address,
          "Description": description,
        });
      }

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addEnquirySource, data: bodyData);

      if (response!.statusCode == 200) {
        enquirySourceController.clear();
        searchEnquiryController.clear();
        sourceCategoryEnquiryController.clear();
        setSourceId(0);

        final data = response.data;
        searchEnquiryStatusData('', context);
        GlobalLoader.stopLoader(context);
        Navigator.pop(context);

        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addStage({
    required BuildContext context,
    required String stageId,
    required String stageName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveStage,
          data: {"Stage_Id": stageId, "Stage_Name": stageName});

      if (response!.statusCode == 200) {
        stageController.clear();

        final data = response.data;
        searchStageData('', context);
        GlobalLoader.stopLoader(context);
        Navigator.pop(context);
        searchStageController.clear();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addSourceCategory({
    required BuildContext context,
    required String sourceCategoryId,
    required String sourceCategoryName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveSourceCategory,
          data: {
            "Source_Category_Id": sourceCategoryId,
            "Source_Category_Name": sourceCategoryName
          });

      if (response!.statusCode == 200) {
        stageController.clear();

        final data = response.data;
        searchsourceCategoryData('', context);
        GlobalLoader.stopLoader(context);
        Navigator.pop(context);
        searchSourceCategoryController.clear();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addEnquiryForName({
    required BuildContext context,
    required String forId,
    required String forName,
    required dynamic customFields,
    required dynamic taskTypes,
  }) async {
    try {
      GlobalLoader.showLoader(context);
      Map<String, dynamic> bodyData = {
        "Enquiry_For_Id": forId,
        "Enquiry_For_Name": forName,
        "Source_Category_Id": sourceCategoryId,
        "Source_Category_Name": sourceCategoryEnquiryController.text,
        "Custom_Fields": customFields,
        "Task_Types": taskTypes,
      };

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addEnquiryFor, data: bodyData);

      if (response!.statusCode == 200) {
        enquirySourceController.clear();
        searchEnquiryForController.clear();
        sourceCategoryEnquiryController.clear();
        setSourceId(0);
        final data = response.data;
        searchEnquiryForData('', context);
        GlobalLoader.stopLoader(context);
        Navigator.pop(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> searchEnquiryForData(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchEnquiryFor}?Enquiry_For_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _searchEnquiryFor = (data as List<dynamic>)
              .map((item) => EnquiryForModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteEnquiryFor(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteEnquiryFor}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Enquiry_For_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Enquiry For \n that is currently in use on the Lead page!");
        } else {
          searchEnquiryForData('', context);
          enquiryForController.clear();
          searchEnquiryForController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Enquiry For deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete enquiry For')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> saveDepartment({
    required BuildContext context,
    required String departmentId,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveDepartment,
          data: {
            "department_id": departmentId,
            "department_name": departmentController.text
          });

      if (response!.statusCode == 200) {
        departmentController.clear();

        final data = response.data;
        searchDepartment('', context);
        GlobalLoader.stopLoader(context);
        Navigator.pop(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void searchDepartment(String search, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchDepartment}?Search_department=$search');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data['success'] == true) {
          List<dynamic> departmentList = data['data'][0];

          _departmentModel = departmentList
              .map((item) => DepartmentModel.fromJson(item))
              .toList();

          _notify();
        } else {
          _departmentModel = [];
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> deleteDepartment(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteDepartment,
          data: {"department_id": userId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['department_id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Task Type \n that is currently in use");
        } else {
          searchDepartment('', context);
          departmentController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task Type deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Task Type')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void setSelectedUserId(int userId) {
    selectedUserId = userId;
    _notify();
  }

  void togglePasswordVisibility() {
    _passwordVisible = !_passwordVisible;
    _notify();
  }

  void toggleNewPasswordVisibility() {
    _newpasswordVisible = !_newpasswordVisible;
    _notify();
  }

  void setSelectedFollowUp(int? value) {
    _selectedFollowUp = value;
    _notify();
  }

  void setViewInId(int value) {
    _viewInId = value;
    _notify();
  }

  void setFormViewInId(int? value) {
    _formViewInId = value;
    _notify();
  }

  void setStageId(int value) {
    _stageId = value;
    _notify();
  }

  void setSourceId(int value) {
    _sourceCategoryId = value;
    _notify();
  }
  // void setFieldId(int value){
  //   _fieldNameid=value;
  //   _notify();
  // }

//field list

  void setFieldId(CustomFieldTypeModel customFieldTypeModel) {
    _fieldNameid = customFieldTypeModel.customFieldTypeId ?? 0;
    _selectedCustomFieldType = customFieldTypeModel;
    fieldTypeController.text = customFieldTypeModel.customFieldTypeName ?? "";
    if (_fieldNameid != 3 && _fieldNameid != 5) fieldListItems.clear();

    _notify();
  }

  void addFieldItem(String value) {
    fieldListItems.add(value);
    fieldListController.clear();
    _notify();
  }

  void removeFieldItem(int index) {
    fieldListItems.removeAt(index);
    _notify();
  }

  // void editFieldItem(int index, String newValue) {
  //   fieldListItems[index] = newValue;
  //   _notify();
  // }

  void startEditingItem(int index) {
    editingIndex = index;
    fieldListController.text = fieldListItems[index];
    _notify();
  }

  void clearEditing() {
    editingIndex = null;
    fieldListController.clear();
    _notify();
  }

  void saveEditedItem(String newValue) {
    if (editingIndex != null &&
        editingIndex! >= 0 &&
        editingIndex! < fieldListItems.length) {
      fieldListItems[editingIndex!] = newValue;
    }
    clearEditing();
  }

  void setIsRegistered(dynamic value) {
    _isRegister = value;
    _notify();
  }

  set selectedUserTypeId(int value) {
    _selectedUserTypeId = value;
    _notify();
  }

  set selectedWorkingStatusId(int value) {
    _selectedWorkingStatusId = value;
    _notify();
  }

  set selectedDefaultStatus(int value) {
    _selectedDefaultStatusId = value;
    _notify();
  }

  set selectedDepartmentId(int? id) {
    _selectedDepartmentId = id ?? -1;
    _notify();
  }

  void setSelectedDepartmentId(int id) {
    _selectedDepartmentId = id;
    _notify();
  }

  void resetStates() {
    _selectedUserTypeId = -1;
    _selectedWorkingStatusId = -1;
    _selectedDepartmentId = -1;
    _selectedDefaultStatusId = -1;
    _selectedBranchId = -1;
    _selectedTransferDepartments.clear();

    userNameController.clear();
    userTypeController.clear();
    passWordController.clear();
    confirmPasswordController.clear();
    mobileNoController.clear();
    emailIdController.clear();
    workingStatusController.clear();
    defaultStatusController.clear();
    employeeCodeController.clear();
    designationController.clear();
    dateOfJoinController.clear();
    _allowAppLogin = false;
    _notify();
  }

  void reset() {
    _selectedDepartmentId = -1;
    _selectedBranchId = -1;

    branchCampaignController.clear();
    departmentCampaignController.clear();
  }

  String? _selectedColor;

  String? get selectedColor => _selectedColor;

  bool _isConversionChecked = false;

  bool get isConversionChecked => _isConversionChecked;

  bool _isLocationTracking = false;

  bool get isLocationTracking => _isLocationTracking;

  bool _isCommissionChecked = false;

  bool get isCommissionChecked => _isCommissionChecked;
  bool _isManualCreation = false;
  bool get isManualCreation => _isManualCreation;

  bool _isEnquiryForVisible = false;
  bool get isEnquiryForVisible => _isEnquiryForVisible;

  bool _isQuotationCustom = false;
  bool get isQuotationCustom => _isQuotationCustom;

  bool _isViewInQuotation = false;
  bool get isViewInQuotation => _isViewInQuotation;

  void toggleEnquiryForVisible(bool value) {
    _isEnquiryForVisible = value;
    _notify();
  }

  void toggleQuotationCustom(bool value) {
    _isQuotationCustom = value;
    _notify();
  }

  void toggleViewInQuotation(bool value) {
    _isViewInQuotation = value;
    _notify();
  }

  void toggleLocation(bool value) {
    _isLocationTracking = value;
    _notify();
  }

  void toggleCommission(bool value) {
    _isCommissionChecked = value;
    _notify();
  }

  void toggleManualCreation(bool value) {
    _isManualCreation = value;
    _notify();
  }

  void toggleConversionCheckbox(bool value) {
    _isConversionChecked = value;
    _notify();
  }

  void setSelectedColor(String? color) {
    _selectedColor = color;
    _notify();
  }

  // App Login Toggle
  void toggleAppLogin(bool value) {
    _allowAppLogin = value;
    _notify();
  }

  void alert(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Unable to Delete:',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.appViolet,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void>? _getCompanyDetailsFuture;

  Future<void> getCompanyDetails() async {
    if (_getCompanyDetailsFuture != null) {
      print('getCompanyDetails: awaiting existing request...');
      return _getCompanyDetailsFuture;
    }

    _getCompanyDetailsFuture = _performGetCompanyDetails();
    try {
      await _getCompanyDetailsFuture;
    } finally {
      _getCompanyDetailsFuture = null;
    }
  }

  Future<void> _performGetCompanyDetails() async {
    _isLogoLoading = true;
    _notify();
    try {
      await _initCache(); // Ensure cache is loaded first

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getCompany);
      print('getcompmayoutput');
      if (response.statusCode == 200) {
        final data = response.data;
        print('SettingsProvider.getCompanyDetails1 $data');

        if (data != null && data is List && data.isNotEmpty) {
          // If the API returns the classic Company format, still initialize it for other pages
          try {
            _companyDetails =
                data.map((item) => Company.fromJson(item)).toList();
            if (_companyDetails.isNotEmpty) {
              _enquiryForMandatory = _companyDetails[0].enquiryForMandatory;
              _enquirySourceMandatory =
                  _companyDetails[0].enquirySourceMandatory;
              _consumerNameMandatory = _companyDetails[0].consumerNameMandatory;
              _consumerContactNoMandatory =
                  _companyDetails[0].consumerContactNoMandatory;
              _leadInSales = _companyDetails[0].leadInSales;
              _quotationItem = _companyDetails[0].quotationItemValue;
              _additionalExpense = _companyDetails[0].additionalExpense;
            }
          } catch (e) {
            print(
                'SettingsProvider.getCompanyDetails: Failed to parse Company format - $e');
          }

          final item = data[0];
          String newLogo = item['company_logo'] ?? item['Logo'] ?? '';
          String newTitle = item['company_name'] ?? item['Company_Name'] ?? '';
          String newNotificationTopic = item['notification_topic'] ?? '';

          SharedPreferences preferences = await SharedPreferences.getInstance();
          await preferences.setString('cached_company_logo', logo);
          await preferences.setString('cached_company_title', title);
          await preferences.setString(
              'cached_company_notification_topic', notificationTopic);

          if (newLogo != logo ||
              newTitle != title ||
              newNotificationTopic != notificationTopic) {
            logo = newLogo;
            title = newTitle;
            notificationTopic = newNotificationTopic;
            print(
                'DEBUG: notification_topic updated from API (list): $notificationTopic');

            SharedPreferences preferences =
                await SharedPreferences.getInstance();
            await preferences.setString('cached_company_logo', logo);
            await preferences.setString('cached_company_title', title);
            await preferences.setString(
                'cached_company_notification_topic', notificationTopic);
            print(
                'DEBUG: notification_topic saved to cache: $notificationTopic');
            AppStyles.updateCachedBranding(title, logo);
            _updateAppSwitcher();
            print('Branding updated from API and cached: $title');
            _notify();
          }
        } else if (data != null && data is Map<String, dynamic>) {
          // In case the endpoint actually returns a direct map { "company_name": "...", "company_logo": "..." }
          String newLogo = data['company_logo'] ?? data['Logo'] ?? '';
          String newTitle = data['company_name'] ?? data['Company_Name'] ?? '';
          String newNotificationTopic = data['notification_topic'] ?? '';
          _enquiryForMandatory = data['Enquiry_For_Mandatory'] ?? 0;
          _enquirySourceMandatory = data['Enquiry_Source_Mandatory'] ?? 0;
          _consumerNameMandatory = data['Consumer_Name_Mandatory'] ?? 0;
          _consumerContactNoMandatory = data['Contact_Number_Mandatory'] ?? 0;
          _leadInSales = data['Lead_In_Sales'] ?? 0;
          _quotationItem = data['Quotation_Item_Value'] ?? 0;
          _additionalExpense = data['Additional_Expense'] ?? 0;

          if (newLogo != logo ||
              newTitle != title ||
              newNotificationTopic != notificationTopic) {
            logo = newLogo;
            title = newTitle;
            notificationTopic = newNotificationTopic;
            print(
                'DEBUG: notification_topic updated from API (map): $notificationTopic');

            SharedPreferences preferences =
                await SharedPreferences.getInstance();
            await preferences.setString('cached_company_logo', logo);
            await preferences.setString('cached_company_title', title);
            await preferences.setString(
                'cached_company_notification_topic', notificationTopic);
            AppStyles.updateCachedBranding(title, logo);
            _updateAppSwitcher();
            print('Branding updated from API MAP and cached: $title');
            _notify();
          }
        } else {
          print('getCompanyDetails: No company data found in response');
        }
      } else {
        print(
            'getCompanyDetails failed: ${response.statusCode} - ${response.statusMessage}');
      }
    } catch (e, stackTrace) {
      print('Exception occurred in getCompanyDetails: $e');
      print(stackTrace);
    } finally {
      _isLogoLoading = false;
      _notify();
    }
  }

  void saveImagePath(path) {
    uploadedFilePath = path;
  }

  Future<void> saveCompanyDetails({
    required BuildContext context,
    required String companyId,
  }) async {
    print(uploadedFilePath);
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveCompany,
          data: {
            "Company_Id": companyId,
            "Company_Name": cnameController.text.toString(),
            "Address1": caddress1Controller.text.toString(),
            "Address2": caddress2Controller.text.toString(),
            "Address3": caddress3Controller.text.toString(),
            "Address4": caddress4Controller.text.toString(),
            "Mobile_Number": cmobileController.text.toString(),
            "Phone_Number": cphoneController.text.toString(),
            "Email": cemailController.text.toString(),
            "Website": '',
            "Logo": uploadedFilePath,
            "Gst_No": cgstNoController.text.toString(),
            "Pan_No": cpanNoController.text.toString(),
            "Cin_No": ccinNoController.text.toString(),
            "Is_Location": _toggleValue,
            "Enquiry_For_Mandatory": _enquiryForMandatory,
            "Enquiry_Source_Mandatory": _enquirySourceMandatory,
            "Consumer_Name_Mandatory": _consumerNameMandatory,
            "Contact_Number_Mandatory": _consumerContactNoMandatory,
            "Lead_In_Sales": _leadInSales,
            "Quotation_Item_Value": _quotationItem,
            "Additional_Expense": _additionalExpense,
          });

      if (response!.statusCode == 200) {
        final data = response.data;

        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
        getCompanyDetails();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addFile() async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }
    final result = await FilePicker.platform.pickFiles(allowMultiple: false);

    if (result != null) {
      _images.clear();
      Uint8List? fileData;
      final file = result.files.first;
      if (file.bytes != null) {
        // For Web
        fileData = file.bytes;
      } else if (file.path != null) {
        // For Android/iOS
        fileData = await File(file.path!).readAsBytes();
      }
      if (fileData != null) {
        _images.add(fileData);
      } else {
        print('Unable to read file data for ${file.name}');
      }
      _notify();
    }
  }

  void removeImage(Uint8List image) {
    _images.remove(image);
    _notify();
  }

  Future<void> uploadImagesToAws(String taskId, BuildContext context) async {
    await _uploadFilesToAws(_images, 'image/jpeg', taskId, context);
  }

  Future<void> _uploadFilesToAws(List<Uint8List> files, String fileType,
      String taskId, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);
      for (var fileData in files) {
        uploadedFilePath =
            await saveToAws(fileData, fileType, taskId, context) ?? '';
        if (uploadedFilePath.isNotEmpty) {
          print('$fileType uploaded: $uploadedFilePath');
        } else {
          print('Upload failed for $fileType');
          return;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image uploaded successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error uploading Image')),
      );
      print('Error uploading Image: $e');
    } finally {
      GlobalLoader.stopLoader(context);
    }
  }

  Future<String?> saveToAws(Uint8List fileData, String fileType, String taskId,
      BuildContext context) async {
    try {
      final String? uploadedFilePath =
          await CloudflareUpload.uploadToCloudflare(
              fileData, fileType, taskId, context);
      return uploadedFilePath;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload Failed')),
      );
      print('Error uploading to AWS: $e');
      return '';
    }
  }

  void clearCompanyControllers() {
    caddress1Controller.clear();
    caddress2Controller.clear();
    caddress3Controller.clear();
    caddress4Controller.clear();
    cemailController.clear();
    cphoneController.clear();
    cmobileController.clear();
    cnameController.clear();
    cgstNoController.clear();
    cpanNoController.clear();
    ccinNoController.clear();
    uploadedFilePath = '';
    _toggleValue = 0;
    _enquiryForMandatory = 0;
    _enquirySourceMandatory = 0;
  }

  Future<void> searchPermission(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchmenu}?menu_Name');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _showMenu = (data as List<dynamic>)
              .map((item) => MenuPermissionModel.fromJson(item))
              .toList();

          // Filter out permissions that are hidden by the backend (Menu_Status == 0)
          _showMenu.removeWhere((item) => item.menuStatus == 0);

          _showMenu
              .removeWhere((item) => item.menuId == 82 || item.menuId == 83);

          // Rename or add permission 55 as Print Quotation 2
          bool has55 = false;
          bool has32 = false;
          for (var i = 0; i < _showMenu.length; i++) {
            if (_showMenu[i].menuId == 55) {
              _showMenu[i].menuName = 'Print Quotation 2';
              has55 = true;
            }
            if (_showMenu[i].menuId == 32) {
              _showMenu[i].menuName = 'Print Quotation 1';
              has32 = true;
            }
          }

          if (!has32) {
            _showMenu.add(MenuPermissionModel(
                menuId: 32,
                menuName: 'Print Quotation 1',
                menuOrder: 0,
                menuOrderSub: 0,
                isEdit: 1,
                isSave: 1,
                isDelete: 1,
                isView: 1,
                menuStatus: 1,
                menuType: 1));
          }

          if (!has55) {
            _showMenu.add(MenuPermissionModel(
                menuId: 55,
                menuName: 'Print Quotation 2',
                menuOrder: 0,
                menuOrderSub: 0,
                isEdit: 1,
                isSave: 1,
                isDelete: 1,
                isView: 1,
                menuStatus: 1,
                menuType: 1));
          }

          // Register Dashboard Tabs and new Report IDs for showMenu fallback
          final Map<int, String> customPermissionsShow = {
            49: 'Leads Overview',
            50: 'Work Overview',
            51: 'Task Overview',
            52: 'Task Summary',
            65: 'Balance Reports',
            72: 'Payment Reports',
            73: 'Upcoming Payment Reports',
            74: 'Total Outstanding Reports',
            75: 'Outstanding Reports',
            76: 'AMC Notification',
            77: 'Payment Reminders',
            84: 'Dashboard count',
            120: 'Lead Search',
          };

          for (var entry in customPermissionsShow.entries) {
            for (var i = 0; i < _showMenu.length; i++) {
              if (_showMenu[i].menuId == entry.key) {
                _showMenu[i].menuName = entry.value;
                break;
              }
            }
          }

          var recordingMenu = _showMenu.firstWhere((e) => e.menuId == 67,
              orElse: () => MenuPermissionModel(
                  menuId: 67,
                  menuName: 'Voice Recording', // Fallback name
                  // Audio Recording Section
                  menuOrder: 0,
                  menuOrderSub: 0,
                  isEdit: 0, // Default to 0
                  isSave: 0, // Default to 0
                  isDelete: 0, // Default to 0
                  isView: 0, // Default to 0
                  menuStatus: 1,
                  menuType: 1));

          // Ensure it's in the list
          if (!_showMenu.contains(recordingMenu)) {
            _showMenu.add(recordingMenu);
          } else {
            // Force enable checkboxes if it came from backend with 0
            recordingMenu.isView = 1;
            recordingMenu.isEdit = 1;
            recordingMenu.isSave = 1;
            recordingMenu.isDelete = 1;
          }

          _showView.clear();
          _showEdit.clear();
          _showDelete.clear();
          _showSave.clear();

          //view
          for (var permission in _showMenu) {
            showView[permission.menuId] = permission.isView;
          }
          //edit
          for (var permission in _showMenu) {
            showEdit[permission.menuId] = permission.isEdit;
          }
          //delete
          for (var permission in _showMenu) {
            showDelete[permission.menuId] = permission.isDelete;
          }
          //save
          for (var permission in _showMenu) {
            showSave[permission.menuId] = permission.isSave;
          }

          // Example: Access IsView dynamically for Menu_Id = 1
          // log('IsView for Users: ${menuIsViewMap[1]}');
          // log('IsView for Settings: ${menuIsViewMap[2]}');
          // log('IsView for Leads: ${menuIsViewMap[3]}');
          // log('IsView for Customer: ${menuIsViewMap[4]}');
          // log('IsView for Lead Status: ${menuIsViewMap[5]}');
          // log('IsView for Enquiry Source: ${menuIsViewMap[6]}');
          // log('IsView for Reports: ${menuIsViewMap[7]}');
          // log('IsDelete for Users: ${menuIsDeleteMap[1]}');
          // log('IsDelete for Settings: ${menuIsDeleteMap[2]}');
          // log('IsDelete for Leads: ${menuIsDeleteMap[3]}');
          // log('IsDelete for Customer: ${menuIsDeleteMap[4]}');
          // log('IsDelete for Lead Status: ${menuIsDeleteMap[5]}');
          // log('IsDelete for Enquiry Source: ${menuIsDeleteMap[6]}');
          // log('IsDelete for Reports: ${menuIsDeleteMap[7]}');
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> addDocumentType({
    required BuildContext context,
    required String forId,
    required String forName,
    required int isMandatory,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addDocumentType,
          data: {
            "Document_Type_Id": forId,
            "Document_Type_Name": forName,
            "mandatory": isMandatory
          });

      if (response!.statusCode == 200) {
        documentTypeController.clear();
        searchDocumentTypeController.clear();

        final data = response.data;
        searchDocumentType('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> saveStatus({
    required BuildContext context,
    required bool followUp,
    required int? statusId,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveStatus,
          data: {
            "Status_Id": statusId,
            "Status_Name": statusPageController.text,
            "Status_Order": 0,
            "Followup": followUp ? 1 : 0,
            "Is_Registered": 0,
            "Color_Code": ""
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        searchStatus(context, '0');
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        statusPageController.clear();
        statusFollowUpController.clear();
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void deleteStatus(BuildContext context, int statusId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteStatus}/$statusId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['status_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete a Status \n that is currently in use!");
        } else {
          searchStatus(context, '0');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete status')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchDocumentType(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchDocumentType}?Document_Type_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _documentType = (data as List<dynamic>)
              .map((item) => DocumentTypeModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchStatus(BuildContext context, String viewId) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      // Build endpoint and include ViewIn_Id only when provided
      String query = statusPageSearchController.text;
      String endPoint =
          '${ApiEndpoints.searchStatus}?status_Name=$query&Page_Index=1&PageSize=1000';
      if (viewId.isNotEmpty) {
        endPoint =
            '${ApiEndpoints.searchStatus}?status_Name=$query&ViewIn_Id=$viewId&Page_Index=1&PageSize=1000';
      }
      final response = await _apiClient.get(endPoint: endPoint);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          // Handle both list and map responses
          if (data is List<dynamic>) {
            _status =
                data.map((item) => SearchStatusModel.fromJson(item)).toList();
          } else if (data is Map<String, dynamic> && data.containsKey('data')) {
            _status = (data['data'] as List<dynamic>)
                .map((item) => SearchStatusModel.fromJson(item))
                .toList();
          } else {
            _status = [];
          }
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteDocumentType(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteDocumentType}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Document_Type_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Document Type \n that is currently in use");
        } else {
          searchDocumentType('', context);
          documentTypeController.clear();
          searchDocumentTypeController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document Type deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Document Type')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

//checklist
  Future<void> addCheckListType({
    required BuildContext context,
    required String forId,
    required String forName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addCheckListType,
          data: {"Checklist_Id": forId, "Checklist_Name": forName});

      if (response!.statusCode == 200) {
        checkListController.clear();
        searchCheckListController.clear();

        final data = response.data;
        searchCheckList('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> searchCheckList(String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchCheckListType}?Checklist_Name_=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _checkListType = (data as List<dynamic>)
              .map((item) => CheckListTypeModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteCheckList(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteCheckListType}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Checklist_Id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an CheckList Type \n that is currently in use");
        } else {
          searchCheckList('', context);
          checkListController.clear();
          searchCheckListController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('CheckList Type deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete CheckList Type')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void searchTaskType(String search, BuildContext context,
      {String enquiryForId = '0'}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint:
              '${ApiEndpoints.searchTaskType}?Task_Type_Name=$search&Enquiry_For_Id=$enquiryForId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          _taskType = (data as List<dynamic>)
              .map((item) => TaskTypeModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> addTaskType({
    required BuildContext context,
    required dynamic data,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addTaskType, data: data);

      if (response!.statusCode == 200) {
        taskTypeController.clear();
        searchTaskTypeController.clear();
        defaultStatusController.clear();
        durationController.clear();
        orderByController.clear();
        taskTypeDescriptionController.clear();
        _selectedDefaultStatusId = -1;
        _selectedDepartmentId = -1;
        final data = response.data;
        searchTaskType('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void deleteTaskType(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteTaskType}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Task_Type_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Task Type \n that is currently in use");
        } else {
          searchTaskType('', context);
          taskTypeController.clear();
          orderByController.clear();
          searchTaskTypeController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task Type deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Task Type')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void saveVersion(BuildContext context) async {
    print(uploadedFilePath);
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveVersion,
          data: {"VersionNumber": versionController.text.toString()});

      if (response!.statusCode == 200) {
        final data = response.data;

        GlobalLoader.stopLoader(context);
        print(data);
        getVersion();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> getVersion() async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getVersion);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          String version = data['VersionNumber'].toString();
          print('Version ----$version');
          if (version != 'null') {
            versionController.text = version;
          }
          _notify();
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
    }
  }

  Future<void> addCheckListCategory({
    required BuildContext context,
    required CheckListCategoryModel categoryModel,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveCheckListCategory,
          data: categoryModel.toJson());

      GlobalLoader.stopLoader(context);

      if (response?.statusCode == 200) {
        final data = response!.data;
        final message = data["message"];

        showToastInDialog(message, context);

        if (data['success']) {
          Navigator.pop(context, true);
        }
      } else {
        showToastInDialog("Server Error", context);
      }
    } catch (e) {
      GlobalLoader.stopLoader(context);
      showToastInDialog("An error occurred", context);
    }
  }

  Future<bool?> deleteCheckListItem(BuildContext context, String itemId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteCheckListItem,
          data: {"Check_List_Item_Id": itemId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        final message = data["message"];

        int id = data["data"][0]["Deleted_Item_Id"];

        if (id > 0) {
          GlobalLoader.stopLoader(context);
          showToastInDialog(message, context);
        } else {
          showToastInDialog(message, context);

          GlobalLoader.stopLoader(context);
        }
        _notify();
        return id > 0;
      } else {
        showToastInDialog("'Failed to delete category'", context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return null;
  }

  Future<bool?> deleteCheckListCategory(
      BuildContext context, String categoryId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteCheckListCategory,
          data: {"Check_List_Category_Id": categoryId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        final message = data["message"];

        int id = data["data"][0]["Deleted_Category_Id"];

        if (id > 0) {
          GlobalLoader.stopLoader(context);
          showToastInDialog(message, context);
        } else {
          showToastInDialog(message, context);

          GlobalLoader.stopLoader(context);
        }
        _notify();
        return id > 0;
      } else {
        showToastInDialog("'Failed to delete category'", context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return null;
  }

  Future<List<ProjectTypeModel>> searchProjectTypes(
      String query, BuildContext context) async {
    _projectTypeList = [];
    _notify();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchProjectType}?Project_Type_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data["data"];

        if (data != null) {
          _projectTypeList = (data as List<dynamic>)
              .map((item) => ProjectTypeModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return _projectTypeList;
  }

  Future<void> addExpenseType({
    required BuildContext context,
    required String expenseId,
    required String expenseName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.addExpenseType,
          data: {
            "Expense_Type_Id": expenseId,
            "Expense_Type_Name": expenseName
          });

      if (response!.statusCode == 200) {
        expenseTypeController.clear();
        searchExpenseTypeController.clear();

        final data = response.data;
        getExpenseType('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<List<ExpenseTypeModel>> getExpenseType(
      String query, BuildContext context) async {
    _expenseTypeList = [];
    _notify();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getExpenseTypes}?Expense_Type_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data["data"];

        if (data != null &&
            data is List &&
            data.isNotEmpty &&
            data[0] is List) {
          List<dynamic> expenseDataList = data[0];

          _expenseTypeList = expenseDataList
              .map((item) =>
                  ExpenseTypeModel.fromJson(item as Map<String, dynamic>))
              .toList();

          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return _expenseTypeList;
  }

  void deleteExpenseType(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteExpenseType}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Expense_Type_Id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Expense Type \n that is currently in use");
        } else {
          getExpenseType('', context);
          expenseTypeController.clear();
          searchExpenseTypeController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Expense Type deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Expense Type')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<List<ProjectModel>> searchProjects(
      String query, BuildContext context) async {
    _projectList = [];
    _notify();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchProjects}?Project_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data["data"];

        if (data != null) {
          _projectList = (data as List<dynamic>)
              .map((item) => ProjectModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return _projectList;
  }

  Future<void> addProject({
    required BuildContext context,
    required String forId,
    required String forName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveProjects,
          data: {"project_ID": forId, "project_Name": forName});

      if (response!.statusCode == 200) {
        projectController.clear();
        searchProjectController.clear();

        final data = response.data;
        searchProjects('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> addProjectType({
    required BuildContext context,
    required String forId,
    required String forName,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveProjectType,
          data: {"Project_Type_Id": forId, "Project_Type_Name": forName});

      if (response!.statusCode == 200) {
        projectTypeController.clear();
        searchProjectTypeController.clear();

        final data = response.data;
        searchProjectTypes('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void deleteProjectType(BuildContext context, int projectIdTypeId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteProjectType,
          data: {"Project_Type_Id": projectIdTypeId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        int projectId = data['Project_Type_Id'];
        if (projectId > 0) {
          searchProjectTypes('', context);
          projectTypeController.clear();
          searchProjectTypeController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project type deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        } else {
          GlobalLoader.stopLoader(context);
          alert(context, "Project type delete failed");
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete project type')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void deleteProject(BuildContext context, int projectId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteProjects,
          data: {"project_ID": projectId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        int projectId = data['project_ID'];
        if (projectId > 0) {
          searchProjects('', context);
          projectController.clear();
          searchProjectController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        } else {
          GlobalLoader.stopLoader(context);
          alert(context, "Project delete failed");
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete project')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<List<CustomerModel>> getCustomerDropDown(BuildContext context) async {
    _customerTypeList = [];
    _notify();

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
        endPoint: ApiEndpoints.getAllLeadDropDown,
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data is List) {
          _customerTypeList = data
              .map((item) =>
                  CustomerModel.fromJson(item as Map<String, dynamic>))
              .toList();

          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }

    return _customerTypeList;
  }

  Future<List<TaxSlabModel>> searchTaxSlab(
      BuildContext context, String taskId) async {
    _taxSlabModel = [];
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final String endPoint = taskId == '0' || taskId.isEmpty
          ? ApiEndpoints.getAllTax
          : '${ApiEndpoints.getAllTax}/$taskId';
      final response = await _apiClient.get(endPoint: endPoint);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data is List) {
          _taxSlabModel =
              data.map((item) => TaxSlabModel.fromJson(item)).toList();

          _notify();
        } else if (data != null && data is Map && data.containsKey('message')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'].toString())),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unexpected data format')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return _taxSlabModel;
  }

  Future<void> searchLocation(String search, BuildContext context) async {
    try {
      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getLocation}?Location_Name=$search');

      if (response.statusCode == 200) {
        final data = response.data;
        List<dynamic> locationList = [];

        if (data is List) {
          locationList = data;
        } else if (data is Map) {
          if (data['data'] is List) {
            locationList = data['data'];
          } else if (data['data'] != null && data['data'] is Map) {
            // Handle cases where data['data'] might be a map containing the list
          }
        }

        if (locationList.isNotEmpty) {
          _locationModelList =
              locationList.map((item) => LocationModel.fromJson(item)).toList();
        } else {
          _locationModelList = [];
        }
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> saveLocation({
    required BuildContext context,
    required String locationId,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveLocation,
          data: {
            "Location_Id": locationId,
            "Location_Name": locationController.text
          });

      if (response != null && response.statusCode == 200) {
        locationController.clear();
        searchLocation('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location saved successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> deleteLocation(BuildContext context, int locationId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteLocation,
          data: {"Location_Id": locationId});

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Location_Id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete a Location \n that is currently in use");
        } else {
          searchLocation('', context);
          locationController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        GlobalLoader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Location')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      GlobalLoader.stopLoader(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  // Inventory Customer methods (separate from existing customer code)
  Future<void> addInventoryCustomer({
    required BuildContext context,
    required String statusId,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveInventoryCustomer,
          data: {
            'Customer_Id': statusId,
            'Customer_Name': inventoryCustomerNameController.text.trim(),
            'Address': inventoryCustomerAddressController.text.trim(),
            'Address1': inventoryCustomerAddress1Controller.text.trim(),
            'Address2': inventoryCustomerAddress2Controller.text.trim(),
            'Address3': inventoryCustomerAddress3Controller.text.trim(),
            'PhoneNo': inventoryCustomerPhoneController.text.trim(),
            'MobileNo': inventoryCustomerMobileController.text.trim(),
            'Email': inventoryCustomerEmailController.text.trim(),
            'GSTNO': inventoryCustomerGstNoController.text.trim(),
            'OpeningBalance':
                inventoryCustomerOpeningBalanceController.text.isEmpty
                    ? '0'
                    : inventoryCustomerOpeningBalanceController.text.trim(),
          });

      if (response!.statusCode == 200) {
        inventoryCustomerClear();

        final data = response.data;
        await searchInventoryCustomerApi('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        searchInventoryCustomerController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Customer saved successfully')),
        );
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void inventoryCustomerClear() {
    inventoryCustomerNameController.clear();
    inventoryCustomerAddressController.clear();
    inventoryCustomerAddress1Controller.clear();
    inventoryCustomerAddress2Controller.clear();
    inventoryCustomerAddress3Controller.clear();
    inventoryCustomerPhoneController.clear();
    inventoryCustomerMobileController.clear();
    inventoryCustomerEmailController.clear();
    inventoryCustomerGstNoController.clear();
    inventoryCustomerOpeningBalanceController.clear();
  }

  // Inventory Customer search API
  Future<void> searchInventoryCustomerApi(
      String query, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getInventoryCustomer}?Customer_Name=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final newData = data['data'];
          print(newData);
          _searchInventoryCustomer = (newData as List<dynamic>)
              .map((item) => InventoryCustomerModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchLeadCustomerApi(String query, BuildContext context) async {
    try {
      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getLeadCustomerList}?Search_Value_=$query');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final newData = data['data'];
          _searchLeadCustomer = (newData as List<dynamic>)
              .where((item) => item != null)
              .map((item) => LeadCustomerModel.fromJson(item))
              .toList();
          _notify();
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
    }
  }

  // Delete Inventory Customer
  void deleteInventoryCustomer(BuildContext context, int customerId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteInventoryCustomer}/$customerId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['Customer_Id'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete a Customer \n that is currently in use!");
        } else {
          searchInventoryCustomerApi('', context);
          inventoryCustomerClear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Customer deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
        _notify();
      } else {
        GlobalLoader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Customer')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      GlobalLoader.stopLoader(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  List<DepartmentCustomFieldMapping> _departmentCustomFieldMappings = [];
  List<DepartmentCustomFieldMapping> get departmentCustomFieldMappings =>
      _departmentCustomFieldMappings;

  /// Save Custom Fields Mapping for a Department
  Future<void> saveDepartmentCustomFields({
    required int departmentId,
    required Map<int, List<CustomFieldModel>> mapping,
    required BuildContext context,
  }) async {
    try {
      GlobalLoader.showLoader(context);

      final List<DepartmentCustomFieldMapping> list =
          mapping.entries.map((entry) {
        // Find enquiry for details
        final enquiryFor = searchEnquiryFor.firstWhere(
          (e) => e.enquiryForId == entry.key,
          orElse: () => EnquiryForModel(
            enquiryForId: entry.key,
            enquiryForName: "",
            deleteStatus: 0,
            sourceCategoryId: 0,
            sourceCategoryName: '',
          ),
        );

        return DepartmentCustomFieldMapping(
          departmentId: departmentId,
          enquiryForId: entry.key,
          enquiryForName: enquiryFor.enquiryForName,
          customFields: entry.value,
        );
      }).toList();

      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveDepartmentCustomFields,
        data: {
          "department_id": departmentId,
          "enquiry_for": list.map((m) => m.toJson()).toList(),
        },
      );

      if (response != null && response.statusCode == 200) {
        _departmentCustomFieldMappings = list;
        _notify();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Custom fields mapping saved successfully"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to save custom fields"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error saving department custom fields: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("An error occurred while saving"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      GlobalLoader.stopLoader(context);
      Navigator.pop(context);
    }
  }

  Future<void> getDepartmentCustomFields({
    required int departmentId,
    required BuildContext context,
  }) async {
    try {
      final response = await _apiClient.get(
        endPoint:
            '${ApiEndpoints.getDepartmentCustomFields}?Department_Id=$departmentId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data != null && data['success'] == true && data['data'] != null) {
          final deptData = data['data'] as Map<String, dynamic>;
          final List<dynamic> enquiryList = deptData['enquiry_for'] ?? [];

          _departmentCustomFieldMappings = enquiryList.map((item) {
            final mapping = DepartmentCustomFieldMapping.fromApi(
                item as Map<String, dynamic>,
                deptData['department_id'] ?? departmentId);

            // Resolve full CustomFieldModel objects
            mapping.customFields = customFieldModelList
                .where((field) =>
                    mapping.customFieldIds.contains(field.customFieldId))
                .toList();

            return mapping;
          }).toList();

          _notify();
        } else {
          _departmentCustomFieldMappings = [];
        }
      } else {
        _departmentCustomFieldMappings = [];
      }
    } catch (e) {
      print('Error fetching department custom fields: $e');
      _departmentCustomFieldMappings = [];
      _notify();
    }
  }

  List<CustomFieldModel> getCustomFieldsForEnquiryFor(
      int departmentId, int enquiryForId) {
    final mapping = _departmentCustomFieldMappings.firstWhere(
      (m) => m.departmentId == departmentId && m.enquiryForId == enquiryForId,
      orElse: () => DepartmentCustomFieldMapping(
        departmentId: departmentId,
        enquiryForId: enquiryForId,
        enquiryForName: '',
      ),
    );
    return mapping.customFields;
  }

  List<SearchLeadStatusModel> _subStatusGetModels = [];
  List<SearchLeadStatusModel> get subStatusGetModels => _subStatusGetModels;

  List<SubStatus> _uniqueStatuses = [];
  List<SubStatus> get uniqueSubStatuses => _uniqueStatuses;
  List<SubStatus> get uniqueTransferStatuses => _uniqueStatuses; // Reuse

  Set<int> _selectedSubIds = {};
  Set<int> _selectedTransferIds = {};

  Set<int> get selectedSubStatusIds => _selectedSubIds;
  Set<int> get selectedTransferStatusIds => _selectedTransferIds;

  bool _isTransfer = false;
  bool get isTransfer => _isTransfer;
  set isTransfer(bool value) {
    _isTransfer = value;
    _notify();
  }

  bool _isAmount = false;
  bool get isAmount => _isAmount;
  set isAmount(bool value) {
    _isAmount = value;
    _notify();
  }

  bool _isTime = false;
  bool get isTime => _isTime;
  set isTime(bool value) {
    _isTime = value;
    _notify();
  }

  bool _isTransferStatus = false;
  bool get isTransferStatus => _isTransferStatus;
  set isTransferStatus(bool value) {
    _isTransferStatus = value;
    _notify();
  }

  bool _isSendUser = false;
  bool get isSendUser => _isSendUser;
  set isSendUser(bool value) {
    _isSendUser = value;
    _notify();
  }

  bool _isLinkForm = false;
  bool get isLinkForm => _isLinkForm;
  set isLinkForm(bool value) {
    _isLinkForm = value;
    _notify();
  }

  bool _isCreateNew = false;
  bool get isCreateNew => _isCreateNew;
  set isCreateNew(bool value) {
    _isCreateNew = value;
    _notify();
  }

  bool _isShowFollowupDate = false;
  bool get isShowFollowupDate => _isShowFollowupDate;
  set isShowFollowupDate(bool value) {
    _isShowFollowupDate = value;
    _notify();
  }

  String _selectedFormId = "";
  String get selectedFormId => _selectedFormId;

  String _selectedFormName = "";
  String get selectedFormName => _selectedFormName;

  void setSelectedForm(String id, String name) {
    _selectedFormId = id;
    _selectedFormName = name;
    _notify();
  }

// Common initialization
  void _initializeUniqueStatuses() {
    _uniqueStatuses = _subStatusGetModels
        .fold<Map<int, SubStatus>>({}, (map, element) {
          final id = element.statusId;
          if (id != null) {
            map[id] ??= SubStatus(
              subStatusId: id,
              subStatusName: element.statusName,
            );
          }
          return map;
        })
        .values
        .toList();
  }

// Using toJson() - Much cleaner
  List<Map<String, dynamic>> get selectedSubStatusesForApi {
    return _uniqueStatuses
        .where((s) => _selectedSubIds.contains(s.subStatusId))
        .map((s) => s.toJson())
        .toList();
  }

  List<Map<String, dynamic>> get selectedTransferStatusesForApi {
    return _uniqueStatuses
        .where((s) => _selectedTransferIds.contains(s.subStatusId))
        .map((s) => s.toJson())
        .toList();
  }

  void setSelectedSubStatuses(List<SubStatus> statuses) {
    _selectedSubIds = statuses
        .where((s) => s.subStatusId != null)
        .map((s) => s.subStatusId!)
        .toSet();
    _notify();
  }

  void setSelectedTransferStatuses(List<SubStatus> statuses) {
    _selectedTransferIds = statuses
        .where((s) => s.subStatusId != null)
        .map((s) => s.subStatusId!)
        .toSet();
    _notify();
  }

  void toggleSubStatus(SubStatus status) {
    if (status.subStatusId == null) return;
    _selectedSubIds.contains(status.subStatusId!)
        ? _selectedSubIds.remove(status.subStatusId!)
        : _selectedSubIds.add(status.subStatusId!);
    _notify();
  }

  void toggleTransferStatus(SubStatus status) {
    if (status.subStatusId == null) return;
    _selectedTransferIds.contains(status.subStatusId!)
        ? _selectedTransferIds.remove(status.subStatusId!)
        : _selectedTransferIds.add(status.subStatusId!);
    _notify();
  }

  Future<void> fetchSubStatuses() async {
    try {
      _subStatusGetModels.clear();
      _uniqueStatuses.clear();
      _selectedSubIds.clear();
      _selectedTransferIds.clear();

      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.searchStatus}?status_Name=&ViewIn_Id=0');

      if (response.statusCode == 200 && response.data != null) {
        _subStatusGetModels = (response.data as List)
            .map((item) => SearchLeadStatusModel.fromJson(item))
            .toList();

        _initializeUniqueStatuses();
        _notify();
      }
    } catch (e) {
      print('Exception: $e');
    }
  }

  //follow up
  Future<List<SearchLeadStatusModel>> getStatusById(
      BuildContext context, String statusId) async {
    try {
      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getStatusById}?status_id=$statusId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          if (data is List) {
            return data.map((e) => SearchLeadStatusModel.fromJson(e)).toList();
          } else if (data is Map<String, dynamic>) {
            return [SearchLeadStatusModel.fromJson(data)];
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred in getStatusById: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
    return [];
  }

  //transferStatus
  Future<List<SearchLeadStatusModel>> getTransferStatusById(
      BuildContext context, String statusId) async {
    try {
      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getTransferStatusById}?status_id=$statusId');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          if (data is List) {
            return data.map((e) => SearchLeadStatusModel.fromJson(e)).toList();
          } else if (data is Map<String, dynamic>) {
            return [SearchLeadStatusModel.fromJson(data)];
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred in getStatusById: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
    return [];
  }
}

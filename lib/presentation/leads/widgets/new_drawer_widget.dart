import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/leads/leads_state.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/enums.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/cloudflare_upload.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/field_value_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/add_enquiry_for_widget.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/add_new_enquiry_widget.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/add_new_status_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class NewLeadDrawerWidget extends ConsumerStatefulWidget {
  final bool isEdit;

  const NewLeadDrawerWidget({super.key, required this.isEdit});

  @override
  ConsumerState<NewLeadDrawerWidget> createState() =>
      _NewLeadDrawerWidgetState();
}

class _NewLeadDrawerWidgetState extends ConsumerState<NewLeadDrawerWidget> {
  bool _isFieldValid(String? value) => value != null && value.isNotEmpty;
  late FocusNode _leadNameFocusNode;
  final FocusNode _leadAgeFocusNode = FocusNode();
  ScrollController scrollController = ScrollController();
  bool validatePhone = false;

  void _saveLead() async {
    final form = ref.read(leadFormProvider);
    final dropDownState = context.read<DropDownBloc>().state;

    // Validation checks
    if (!_validateForm(form, dropDownState)) {
      return;
    }

    final selectedEnquirySource = dropDownState.enquiryData.firstWhere(
      (source) => source.enquirySourceId == form.selectedEnquirySourceId,
      orElse: () => const EnquirySourceItem(
        enquirySourceId: 0,
        enquirySourceName: '',
        deleteStatus: 0,
        sourceCategoryId: 0,
        sourceCategoryName: '',
      ),
    );

    final selectedStatus = dropDownState.followUpData.firstWhere(
      (status) => status.statusId == form.selectedFollowUpId,
      orElse: () => const LeadStatusItem(
        followup: 0,
        statusId: 0,
        statusName: '',
        statusOrder: 0,
      ),
    );

    final selectedUser = dropDownState.searchUserDetails.firstWhere(
      (user) => user.userDetailsId == form.selectedUserId,
      orElse: () => const UserDetailItem(userDetailsId: 0, userDetailsName: ''),
    );

    String nextFollowUpDate = form.followUpDateController.text;
    if (nextFollowUpDate.isNotEmpty) {
      try {
        final parsedDate = DateFormat('dd MMM yyyy').parse(nextFollowUpDate);
        nextFollowUpDate = DateFormat('yyyy-MM-dd').format(parsedDate);
      } catch (_) {
        try {
          nextFollowUpDate = DateFormat('yyyy-MM-dd')
              .format(DateTime.parse(nextFollowUpDate));
        } catch (_) {}
      }
    }

    final enquiryWidgetState = customFieldEnquirySourceKey.currentState;
    if (enquiryWidgetState != null) {
      final pendingBytes = enquiryWidgetState.getPendingFileBytes();
      final pendingTypes = enquiryWidgetState.getPendingFileContentTypes();
      if (pendingBytes.isNotEmpty) {
        for (final entry in pendingBytes.entries) {
          final fieldId = entry.key;
          final bytes = entry.value;
          final contentType =
              pendingTypes[fieldId] ?? 'application/octet-stream';
          final uploadKey = await CloudflareUpload.uploadToCloudflare(
            bytes,
            contentType,
            '$fieldId',
            context,
          );
          if (uploadKey != null) {
            final fullUrl = ApiConfig.imgBaseUrl + uploadKey;
            enquiryWidgetState.updateFieldValue(fieldId, fullUrl);
          }
        }
      }
    }

    final storage = sl<StorageService>();
    final int byUserIdInt = int.tryParse(storage.userId) ?? 0;
    final String userName = storage.userName;

    if (!mounted) return;
    context.read<LeadsBloc>().add(
      SaveLeadEvent({
        "lead": {
          "Customer_Id": widget.isEdit ? form.customerId : 0,
          "Customer_Name": form.leadNameController.text,
          "Contact_Number": form.contactNoController.text,
          "Contact_Person": "",
          "Email": form.emailIdController.text,
          "Address1": form.addressController.text,
          "Address2": form.cityController.text,
          "Address3": form.districtController.text,
          "Address4": form.stateController.text,
          "Created_By": 0,
          "Created_By_Name": "",
          "Entry_Date": DateTime.now().toString(),
          "Consumer_Number": form.consumerNoController.text,
          "Sub_District": "",
          "Village": "",
          "Section": "",
          "Sub_Division": form.subDivisionController.text,
          "Division": form.divisionController.text,
          "Circle": form.circleController.text,
          "Connected_Load": form.connectedLoadController.text,
          "Proposed_KW": form.proposedKWController.text,
          "Roof_Type": form.roofTypeController.text,
          "Enquiry_Source_Id": form.selectedEnquirySourceId ?? 0,
          "Enquiry_Source_Name": selectedEnquirySource.enquirySourceName,
          "Map_Link": form.mapLinkController.text,
          "Pincode": form.pincodeController.text,
          "Enquiry_For_Id": form.selectedEnquiryForId ?? 0,
          "Enquiry_For_Name": form.selectedEnquiryForName,
          "District_Id": form.selectedDistrictId ?? 0,
          "District_Name": form.selectedDistrictName,
          "Source_Category_Id": form.selectedSourceId ?? 0,
          "Source_Category_Name": form.sourceCategoryController.text,
          "customFields":
              (customFieldLeadStatusKey.currentState
                      ?.getFilledFieldValues()
                      .isNotEmpty ??
                  false)
              ? customFieldLeadStatusKey.currentState?.getFieldValuesAsJson()
              : null,
          "enquiryForCustomFields": customFieldEnquirySourceKey.currentState
              ?.getFieldValuesAsJson(),
          "Age": int.tryParse(form.leadAgeController.text) ?? 0,
          "PE_Id": form.selectedPeUserId ?? 0,
          "PE_Name": form.peController.text,
          "CRE_Id": form.selectedCreUserId ?? 0,
          "CRE_Name": form.creController.text,
          "Lead_Type_Id": form.selectedLeadTypeUserId ?? 0,
          "Lead_Type_Name": form.leadtypeController.text,
          "Location_Id": form.selectedLocationId,
        },
        "followup": {
          "Next_FollowUp_date": nextFollowUpDate,
          "Status_Id": form.selectedFollowUpId ?? 0,
          "Status_Name": selectedStatus.statusName ?? '',
          "Branch_Id": form.selectedBranchId ?? 0,
          "Branch_Name": form.branchController.text,
          "Department_Id": form.selectedDepartmentId,
          "Department_Name": form.departmentController.text,
          "By_User_Id": byUserIdInt,
          "By_User_Name": userName,
          "To_User_Id": form.selectedUserId ?? 0,
          "To_User_Name": selectedUser.userDetailsName,
          "Remark": form.remarksController.text,
          "amount": "0",
        },
      }),
    );
  }

  bool _validateForm(LeadFormControllers form, DropDownState dropDownState) {
    final branding = context.read<AuthBloc>().state.branding;
    String? errorMessage;
    final validation = customFieldLeadStatusKey.currentState?.validateForm();
    final validation2 = customFieldEnquirySourceKey.currentState
        ?.validateForm();

    if (form.contactNoController.text.isEmpty) {
      errorMessage = 'Mobile number is required';
    } else if (validatePhone && form.contactNoController.text.length != 10) {
      errorMessage = 'Mobile number must be 10 digits';
    } else if (form.emailIdController.text.isNotEmpty &&
        !(form.emailIdController.text.contains('@') &&
            form.emailIdController.text.contains('.'))) {
      errorMessage = 'Enter Valid Email';
    } else if (form.followUpStatusController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please select Follow-up Status';
    } else if (form.branchController.text.isEmpty && widget.isEdit == false) {
      errorMessage = 'Please select Branch';
    } else if (form.departmentController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please select Department';
    } else if (form.searchUserController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please Assign Staff';
    } else if (branding.enquiryForMandatory == 1 &&
        (form.selectedEnquiryForId == null || form.selectedEnquiryForId == 0) &&
        widget.isEdit == false) {
      errorMessage = 'Please select Enquiry For';
    } else if (branding.enquirySourceMandatory == 1 &&
        (form.selectedEnquirySourceId == null ||
            form.selectedEnquirySourceId == 0) &&
        widget.isEdit == false) {
      errorMessage = 'Please select Enquiry Source';
    } else if (form.isFollowupRequired(dropDownState.followUpData) &&
        form.followUpDateController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please select Follow-up Date';
    } else if (validation?.isValid == false) {
      errorMessage = 'Please Enter mandatory fields';
    } else if (validation2?.isValid == false) {
      errorMessage = 'Please Enter mandatory fields';
    }
    if (errorMessage != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Cannot save',
              style: TextStyle(
                color: AppColors.appViolet,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              errorMessage!,
              style: const TextStyle(color: AppColors.ink, fontSize: 16),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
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
      return false;
    }

    return true;
  }

  void _onDrawerClosed(BuildContext context) {
    final form = ref.read(leadFormProvider);
    form.clearAll();

    // Restore unfiltered master lists so that list page lookup remains fully populated
    final dropDownBloc = context.read<DropDownBloc>();
    dropDownBloc.add(const LoadEnquirySourcesEvent(fetchUserSpecific: false));
    dropDownBloc.add(const LoadEnquiryForEvent(fetchUserSpecific: false));
  }

  final _formKey = GlobalKey<FormState>();
  final GlobalKey _basicDetailsKey = GlobalKey();
  final GlobalKey _addressKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _leadNameFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _leadNameFocusNode.requestFocus();
      final form = ref.read(leadFormProvider);
      final dropDownBloc = context.read<DropDownBloc>();
      final settingsBloc = context.read<SettingsBloc>();
      final leadsBloc = context.read<LeadsBloc>();
      final storage = sl<StorageService>();

      settingsBloc.add(const LoadCompanyDetailsSettingsEvent());
      dropDownBloc.add(const LoadEnquirySourcesEvent(fetchUserSpecific: true));
      dropDownBloc.add(const LoadEnquiryForEvent(fetchUserSpecific: true));

      final loginUserId = int.tryParse(storage.userId) ?? 0;
      final loginUserName = storage.userName;
      final loginBranchId = int.tryParse(storage.branchId) ?? 0;
      final loginBranchName = storage.branchName;
      final loginDepartmentId = int.tryParse(storage.departmentId) ?? 0;
      final loginDepartmentName = storage.departmentName;

      if (widget.isEdit) {
        leadsBloc.add(
          LoadLeadCustomFieldsByEnquiryForEvent(
            enquiryForId: form.selectedEnquiryForId ?? 0,
            leadId: form.customerId,
          ),
        );
      } else {
        form.clearAll();

        final followUpStatus = dropDownBloc.state.followUpData.firstWhere(
          (s) => s.statusId == 11,
          orElse: () => const LeadStatusItem(statusId: 0),
        );
        if (followUpStatus.statusId == 11) {
          form.selectedFollowUpId = 11;
          form.followUpStatusController.text = followUpStatus.statusName ?? '';

          leadsBloc.add(
            const LoadLeadCustomFieldsByStatusEvent(leadId: 0, statusId: 11),
          );
        } else {
          form.selectedFollowUpId = 0;
          form.followUpStatusController.clear();
        }

        form.branchController.text = loginBranchName;
        form.departmentController.text = loginDepartmentName;
        form.searchUserController.text = loginUserName;
        form.followUpDateController.text = DateFormat('dd MMM yyyy')
            .format(DateTime.now());

        form.selectedUserId = loginUserId;
        form.selectedBranchId = loginBranchId;
        form.selectedDepartmentId = loginDepartmentId;

        dropDownBloc.add(
          FilterStaffByBranchDeptEvent(
            branchId: loginBranchId,
            departmentId: loginDepartmentId,
          ),
        );

        int? selectedSourceId;
        if (settingsBloc.state.sourceCategories.isNotEmpty) {
          selectedSourceId = settingsBloc.state.sourceCategories.first.sourceId;
        }

        if (selectedSourceId != null) {
          form.selectedSourceId = selectedSourceId;
          final selectedItem = settingsBloc.state.sourceCategories.firstWhere(
            (source) => source.sourceId == selectedSourceId,
          );
          form.sourceCategoryController.text = selectedItem.sourceName;

          form.selectedEnquiryForId = 0;
          form.selectedEnquiryForName = '';
          form.enquiryForController.clear();

          dropDownBloc.add(FilterEnquiryForByCategoryEvent(selectedSourceId));
        }

        int? defaultEnquiryForId;
        if (dropDownBloc.state.filteredEnquiryForData.isNotEmpty) {
          defaultEnquiryForId =
              dropDownBloc.state.filteredEnquiryForData.first.enquiryForId;
        }

        if (defaultEnquiryForId != null) {
          final selectedEnquiryFor = dropDownBloc.state.filteredEnquiryForData
              .firstWhere((task) => task.enquiryForId == defaultEnquiryForId);
          form.selectedEnquiryForId = defaultEnquiryForId;
          form.selectedEnquiryForName = selectedEnquiryFor.enquiryForName;
          leadsBloc.add(
            LoadLeadCustomFieldsByEnquiryForEvent(
              leadId: widget.isEdit ? form.customerId : 0,
              enquiryForId: defaultEnquiryForId,
            ),
          );
        }
      }
      dropDownBloc.add(const LoadUserDetailsEvent());
      dropDownBloc.add(const LoadLocationsEvent());
      form.searchUserController.text = loginUserName;
      form.selectedUserId = loginUserId;
    });
  }

  @override
  void dispose() {
    _leadNameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(leadFormProvider);
    final leadsState = context.watch<LeadsBloc>().state;
    final settingsState = context.watch<SettingsBloc>().state;
    final branding = context.watch<AuthBloc>().state.branding;
    final menuIsViewMap = context.watch<PermissionBloc>().state.menuIsViewMap;
    final displayLogo = branding.logo.isNotEmpty
        ? (branding.logo.startsWith('http')
              ? branding.logo
              : '${ApiConfig.imgBaseUrl}${branding.logo}')
        : AppStyles.logo();

    return BlocListener<LeadsBloc, LeadsState>(
      listenWhen: (prev, curr) => prev.actionStatus != curr.actionStatus,
      listener: (context, state) {
        if (state.actionStatus == LeadsActionStatus.saved) {
          context.read<DashboardBloc>().add(
            const RefreshDashboardEvent(isSilent: true),
          );
          final custId = form.customerId;
          if (custId != 0) {
            context.read<LeadDetailsBloc>().add(
              FetchLeadDetailsEvent(custId.toString()),
            );
            context.read<CustomerDetailsBloc>().add(
              SetCustomerDetailsIdEvent(custId),
            );
          }
          _onDrawerClosed(context);
          if (mounted) Navigator.pop(context);
        }
      },
      child: BlocBuilder<DropDownBloc, DropDownState>(
        builder: (context, dropDownState) {
          return Dialog(
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              color: AppColors.surfaceLight,
              child: Column(
                children: [
                  // Scrollable content
                  Container(
                    padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                    color: AppColors.surfaceLight,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      color: AppColors.textGrey3,
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      _onDrawerClosed(context);
                                    },
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: AppColors.transparent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: CircleAvatar(
                                      radius: 4,
                                      backgroundColor: AppColors.transparent,
                                      child: ClipOval(
                                        child: displayLogo.startsWith('http')
                                            ? Image.network(
                                                displayLogo,
                                                width: 24,
                                                height: 24,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => const Icon(
                                                      Icons.business,
                                                      color: AppColors.error,
                                                      size: 24,
                                                    ),
                                              )
                                            : Image.asset(
                                                AppStyles.logo(),
                                                width: 24,
                                                height: 24,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => const Icon(
                                                      Icons.business,
                                                      color: AppColors.error,
                                                      size: 24,
                                                    ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.isEdit
                                            ? 'Edit Lead details'
                                            : 'Add New Lead',
                                        style: GoogleFonts.plusJakartaSans(
                                          color: AppColors.textBlack,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () async {
                                  bool exists = await sl<LeadsRepository>()
                                      .checkLeadContactExists(
                                        mobileNumber:
                                            form.contactNoController.text,
                                        customerId: widget.isEdit
                                            ? form.customerId
                                            : 0,
                                      );
                                  print(exists);
                                  if (exists) {
                                    print('Dialog');
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: Text(
                                            'Lead contact already exists',
                                          ),
                                          content: Text(
                                            'Lead contact already exists. Do you want to save',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                print('Lead save');
                                                _saveLead();
                                              },
                                              child: Text('Continue'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  } else {
                                    print('Lead save');
                                    _saveLead();
                                  }
                                },
                                child: Text(
                                  'Save',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.surfaceLight,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Segment controls and spacing removed
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      children: [
                        //basic
                        ExpansionTile(
                          key: _basicDetailsKey,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          title: Text(
                            'Basic details',
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textGrey3,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          tilePadding: EdgeInsets.zero,
                          initiallyExpanded: true,
                          children: [
                            const SizedBox(height: 5),
                            const SizedBox(height: 10),
                            // Row 1: Lead Name
                            ResponsiveRow(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            right: 4.0,
                                          ),
                                          child: CustomTextField(
                                            height: 54,
                                            controller: form.leadNameController,
                                            hintText: 'Lead Name',
                                            labelText: '',
                                            focusNode: _leadNameFocusNode,
                                            showError:
                                                form.showValidation &&
                                                !_isFieldValid(
                                                  form.leadNameController.text,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 48,
                                      ), // Spacer for alignment
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4.0,
                                          ),
                                          child:
                                              ValueListenableBuilder<
                                                TextEditingValue
                                              >(
                                                valueListenable:
                                                    form.contactNoController,
                                                builder: (context, value, child) {
                                                  final isValid =
                                                      value.text.length == 10;
                                                  return CustomTextField(
                                                    controller: form
                                                        .contactNoController,
                                                    keyboardType:
                                                        TextInputType.phone,
                                                    inputFormatters: [
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                      if (validatePhone)
                                                        LengthLimitingTextInputFormatter(
                                                          10,
                                                        ),
                                                    ],
                                                    hintText: 'Mobile No*',
                                                    labelText: '',
                                                    height: 54,
                                                    suffixIcon: validatePhone
                                                        ? Icon(
                                                            isValid
                                                                ? Icons
                                                                      .check_circle
                                                                : Icons.cancel,
                                                            color: isValid
                                                                ? AppColors
                                                                      .success
                                                                : AppColors
                                                                      .error,
                                                          )
                                                        : null,
                                                  );
                                                },
                                              ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 48,
                                        child: Center(
                                          child: Tooltip(
                                            message: "Enable to validate phone number",
                                            child: Checkbox(
                                              value: validatePhone,
                                              onChanged: (checked) {
                                                setState(() {
                                                  validatePhone =
                                                      checked ?? false;
                                                });
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Row 2: Reference Name
                            if (menuIsViewMap[145] == 1) ...[
                              ResponsiveRow(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8.0,
                                            ),
                                            child: CustomTextField(
                                              height: 54,
                                              controller:
                                                  form.referenceNameController,
                                              hintText: 'Reference Name',
                                              labelText: '',
                                              showError:
                                                  form.showValidation &&
                                                  !_isFieldValid(
                                                    form
                                                        .referenceNameController
                                                        .text,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 48,
                                        ), // Spacer for alignment
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],

                            // Row 3: Place, Location
                            if (menuIsViewMap[146] == 1) ...[
                              ResponsiveRow(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0,
                                            ),
                                            child: CustomTextField(
                                              height: 54,
                                              controller: form.cityController,
                                              hintText: 'Place',
                                              labelText: '',
                                              showError:
                                                  form.showValidation &&
                                                  !_isFieldValid(
                                                    form.cityController.text,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 48,
                                        ), // Spacer for alignment
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0,
                                            ),
                                            child: CommonDropdown<int>(
                                              hintText: 'Location',
                                              items: dropDownState.locationList
                                                  .map(
                                                    (loc) => DropdownItem<int>(
                                                      id: loc.locationId ?? 0,
                                                      name:
                                                          loc.locationName ??
                                                          '',
                                                    ),
                                                  )
                                                  .toList(),
                                              onItemSelected: (selectedId) {
                                                form.selectedLocationId =
                                                    selectedId;
                                              },
                                              selectedValue:
                                                  form.selectedLocationId,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 48,
                                        ), // Spacer for alignment
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            // Row 4: Source
                            if (menuIsViewMap[149] == 1) ...[
                              ResponsiveRow(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0,
                                            ),
                                            child: CommonDropdown<int>(
                                              hintText: 'Source',
                                              items: settingsState
                                                  .sourceCategories
                                                  .map(
                                                    (
                                                      source,
                                                    ) => DropdownItem<int>(
                                                      id: source.sourceId,
                                                      name:
                                                          source.sourceName ??
                                                          '',
                                                    ),
                                                  )
                                                  .toList(),
                                              controller:
                                                  form.sourceCategoryController,
                                              onItemSelected: (selectedId) {
                                                form.selectedSourceId =
                                                    selectedId;
                                                final selectedItem =
                                                    settingsState
                                                        .sourceCategories
                                                        .firstWhere(
                                                          (source) =>
                                                              source.sourceId ==
                                                              selectedId,
                                                        );
                                                form
                                                        .sourceCategoryController
                                                        .text =
                                                    selectedItem.sourceName ??
                                                    '';
                                                form.selectedEnquiryForId = 0;
                                                form.selectedEnquiryForName =
                                                    '';
                                                form.enquiryForController
                                                    .clear();
                                                context.read<DropDownBloc>().add(
                                                  FilterEnquiryForByCategoryEvent(
                                                    selectedId,
                                                  ),
                                                );
                                              },
                                              selectedValue:
                                                  form.selectedSourceId,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 48,
                                        ), // Spacer for alignment
                                      ],
                                    ),
                                  ),
                                  const Expanded(child: SizedBox.shrink()),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],

                            // Row 5: Enquiry Source, Enquiry For
                            ResponsiveRow(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            right: 4.0,
                                          ),
                                          child: CommonDropdown<int>(
                                            hintText:
                                                'Enquiry Source${branding.enquirySourceMandatory == 1 ? '*' : ''}',
                                            items: dropDownState.enquiryData
                                                .map(
                                                  (source) => DropdownItem<int>(
                                                    id: source.enquirySourceId,
                                                    name:
                                                        source
                                                            .enquirySourceName ??
                                                        '',
                                                  ),
                                                )
                                                .toList(),
                                            controller:
                                                form.enquirySourceController,
                                            onItemSelected: (selectedId) {
                                              form.selectedEnquirySourceId =
                                                  selectedId;
                                              final selectedItem = dropDownState
                                                  .enquiryData
                                                  .firstWhere(
                                                    (source) =>
                                                        source
                                                            .enquirySourceId ==
                                                        selectedId,
                                                  );
                                              form
                                                      .enquirySourceController
                                                      .text =
                                                  selectedItem
                                                      .enquirySourceName ??
                                                  '';
                                            },
                                            selectedValue:
                                                form.selectedEnquirySourceId,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 48,
                                        child: IconButton(
                                          tooltip: "Add Enquiry Source",
                                          icon: Icon(
                                            Icons.add_circle,
                                            color: AppColors.primaryViolet,
                                          ),
                                          onPressed: () {
                                            showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (BuildContext context) {
                                                return const AddEnquirySource(
                                                  isEdit: false,
                                                  status: '',
                                                  editId: '0',
                                                );
                                              },
                                            ).then((value) {
                                              if (context.mounted) {
                                                context.read<DropDownBloc>().add(
                                                  const LoadEnquirySourcesEvent(),
                                                );
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4.0,
                                          ),
                                          child: CommonDropdown<int>(
                                            hintText:
                                                'Enquiry For${branding.enquiryForMandatory == 1 ? '*' : ''}',
                                            enabled:
                                                form.selectedSourceId != null,
                                            items: dropDownState
                                                .filteredEnquiryForData
                                                .map(
                                                  (status) => DropdownItem<int>(
                                                    id: status.enquiryForId,
                                                    name: status.enquiryForName,
                                                  ),
                                                )
                                                .toList(),
                                            controller:
                                                form.enquiryForController,
                                            onItemSelected: (int? newValue) {
                                              if (newValue != null) {
                                                final selectedEnquiryFor =
                                                    dropDownState
                                                        .filteredEnquiryForData
                                                        .firstWhere(
                                                          (task) =>
                                                              task.enquiryForId ==
                                                              newValue,
                                                        );
                                                form.selectedEnquiryForId =
                                                    newValue;
                                                form.selectedEnquiryForName =
                                                    selectedEnquiryFor
                                                        .enquiryForName;
                                                context.read<LeadsBloc>().add(
                                                  LoadLeadCustomFieldsByEnquiryForEvent(
                                                    leadId: widget.isEdit
                                                        ? form.customerId
                                                        : 0,
                                                    enquiryForId: newValue,
                                                  ),
                                                );
                                              }
                                            },
                                            selectedValue:
                                                form.selectedEnquiryForId,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 48,
                                        child: IconButton(
                                          tooltip: "Add Enquiry For",
                                          icon: Icon(
                                            Icons.add_circle,
                                            color: AppColors.primaryViolet,
                                          ),
                                          onPressed: () {
                                            showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (BuildContext context) {
                                                return const AddEnquiryFor(
                                                  isEdit: false,
                                                  status: '',
                                                  sourceName: '',
                                                  sourceId: '',
                                                  editId: '0',
                                                );
                                              },
                                            ).then((value) {
                                              if (context.mounted) {
                                                context.read<DropDownBloc>().add(
                                                  const LoadEnquiryForEvent(),
                                                );
                                                context.read<DropDownBloc>().add(
                                                  FilterEnquiryForByCategoryEvent(
                                                    form.selectedSourceId ?? 0,
                                                  ),
                                                );
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Row 6: Total Project Cost, Commission
                            ResponsiveRow(
                              children: [
                                if (menuIsViewMap[104] == 1)
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8.0,
                                            ),
                                            child: CustomTextField(
                                              height: 54,
                                              controller:
                                                  form.projectCostController,
                                              hintText: 'Total Project Cost',
                                              labelText: '',
                                              keyboardType:
                                                  TextInputType.number,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 48), // Spacer
                                      ],
                                    ),
                                  )
                                else
                                  const Expanded(child: SizedBox.shrink()),
                                if (menuIsViewMap[147] == 1)
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0,
                                            ),
                                            child: CustomTextField(
                                              height: 54,
                                              controller:
                                                  form.commissionController,
                                              hintText: 'Commission',
                                              labelText: '',
                                              keyboardType:
                                                  TextInputType.number,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 48), // Spacer
                                      ],
                                    ),
                                  )
                                else
                                  const Expanded(child: SizedBox.shrink()),
                                const Spacer(),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Row 7: Consumer Details
                            if (menuIsViewMap[148] == 1)
                              ResponsiveRow(
                                children: [
                                  if (branding.consumerNameMandatory == 1)
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                right: 8.0,
                                              ),
                                              child: CustomTextField(
                                                height: 54,
                                                controller:
                                                    form.consumerNameController,
                                                hintText: 'Consumer Name',
                                                labelText: '',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 48), // Spacer
                                        ],
                                      ),
                                    ),
                                  if (branding.consumerContactNoMandatory == 1)
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4.0,
                                                  ),
                                              child: CustomTextField(
                                                height: 54,
                                                controller: form
                                                    .consumerContactNoController,
                                                hintText: 'Contact No',
                                                labelText: '',
                                                keyboardType:
                                                    TextInputType.phone,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 48), // Spacer
                                        ],
                                      ),
                                    ),
                                  const Spacer(),
                                ],
                              ),
                            const SizedBox(height: 8),

                            if (form.selectedEnquiryForId != null &&
                                form.selectedEnquiryForId != 0)
                              if (leadsState.isCustomFieldsLoading)
                                const Center(child: CircularProgressIndicator())
                              else if (leadsState
                                  .customFieldsByEnquiryFor
                                  .isNotEmpty)
                                Builder(
                                  builder: (context) {
                                    return CustomFieldSectionWidget(
                                      controllerKey: CustomFieldControllerkey
                                          .enquirySource
                                          .value,
                                      key: customFieldEnquirySourceKey,
                                      initialFieldValues: widget.isEdit
                                          ? leadsState.customFieldsByEnquiryFor
                                                .map(
                                                  (e) => FieldValueModel(
                                                    customFieldId:
                                                        e.customFieldId,
                                                    value: e.datavalue,
                                                  ),
                                                )
                                                .toList()
                                          : leadsState.customFieldsByEnquiryFor
                                                .map(
                                                  (e) => FieldValueModel(
                                                    customFieldId:
                                                        e.customFieldId,
                                                    value: form
                                                        .getCustomFieldValue(
                                                          e.customFieldId ?? 0,
                                                        ),
                                                  ),
                                                )
                                                .toList(),
                                      onFieldValuesChanged: (fieldValues) {
                                        if (!widget.isEdit) {
                                          for (var fieldValue in fieldValues) {
                                            form.updateCustomFieldValue(
                                              fieldValue.customFieldId ?? 0,
                                              fieldValue.value ?? '',
                                            );
                                          }
                                        }
                                      },
                                      customFields:
                                          leadsState.customFieldsByEnquiryFor,
                                      initialValues: const {},
                                    );
                                  },
                                ),
                          ],
                        ),
                        //address
                        ExpansionTile(
                          key: _addressKey,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          title: Text(
                            'Address',
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textGrey3,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          tilePadding: EdgeInsets.zero,
                          initiallyExpanded: false,
                          children: [
                            const SizedBox(height: 10),
                            ResponsiveRow(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    height: 90,
                                    controller: form.addressController,
                                    hintText: 'Address',
                                    labelText: '',
                                    showError:
                                        form.showValidation &&
                                        !_isFieldValid(
                                          form.addressController.text,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Stack(
                                    alignment: Alignment.centerRight,
                                    children: [
                                      CustomTextField(
                                        height: 90,
                                        controller: form.mapLinkController,
                                        hintText: 'Map link',
                                        labelText: '',
                                        onChanged: (value) {
                                          form.extractCoordinates();
                                        },
                                        showError:
                                            form.showValidation &&
                                            !_isFieldValid(
                                              form.mapLinkController.text,
                                            ),
                                      ),
                                      Positioned(
                                        right: 8,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            PopupMenuButton<String>(
                                              icon: Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                color: AppColors.textBlack,
                                              ),
                                              onSelected: (String value) {
                                                if (value == 'current') {
                                                  form.useCurrentLocation();
                                                } else if (value == 'custom') {
                                                  form.mapLinkController.text =
                                                      '';
                                                  form.latitudeController.text =
                                                      '';
                                                  form
                                                          .longitudeController
                                                          .text =
                                                      '';
                                                  form.extractCoordinates();
                                                }
                                              },
                                              itemBuilder:
                                                  (
                                                    BuildContext context,
                                                  ) => <PopupMenuEntry<String>>[
                                                    const PopupMenuItem<String>(
                                                      value: 'current',
                                                      child: Text(
                                                        'Use current location',
                                                      ),
                                                    ),
                                                    const PopupMenuItem<String>(
                                                      value: 'custom',
                                                      child: Text(
                                                        'Custom entry',
                                                      ),
                                                    ),
                                                  ],
                                            ),
                                            // // Button to get current location directly
                                            // IconButton(
                                            //   icon: Icon(
                                            //     Icons.my_location,
                                            //     color: AppColors.textGrey4,
                                            //     size: 16,
                                            //   ),
                                            //   onPressed: () {
                                            //     form.useCurrentLocation();
                                            //   },
                                            //   tooltip: 'Get current location',
                                            // ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomTextField(
                                    height: 90,
                                    controller: form.latitudeController,
                                    hintText: 'Latitude',
                                    labelText: '',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ResponsiveRow(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    height: 90,
                                    controller: form.longitudeController,
                                    hintText: 'Longitude',
                                    labelText: '',
                                  ),
                                ),
                                const Spacer(),
                                const Spacer(),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ResponsiveRow(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: CommonDropdown<int>(
                                    hintText: 'District',
                                    items: dropDownState.districtList
                                        .map(
                                          (status) => DropdownItem<int>(
                                            id: status.districtId ?? 0,
                                            name: status.districtName ?? '',
                                          ),
                                        )
                                        .toList(),
                                    controller: form.districtController,
                                    onItemSelected: (int? newValue) {
                                      if (newValue != null) {
                                        final selectedEnquiryFor = dropDownState
                                            .districtList
                                            .firstWhere(
                                              (task) =>
                                                  task.districtId == newValue,
                                            );
                                        form.selectedDistrictId = newValue;
                                        form.selectedDistrictName =
                                            selectedEnquiryFor.districtName ??
                                            '';
                                      }
                                    },
                                    selectedValue:
                                        form.selectedDistrictId != null &&
                                            dropDownState.districtList.any(
                                              (item) =>
                                                  item.districtId ==
                                                  form.selectedDistrictId,
                                            )
                                        ? form.selectedDistrictId
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomTextField(
                                    height: 54,
                                    controller: form.pincodeController,
                                    hintText: 'Pincode',
                                    labelText: '',
                                    showError:
                                        form.showValidation &&
                                        !_isFieldValid(
                                          form.pincodeController.text,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomTextField(
                                    height: 54,
                                    controller: form.stateController,
                                    hintText: 'State',
                                    labelText: '',
                                    showError:
                                        form.showValidation &&
                                        !_isFieldValid(
                                          form.stateController.text,
                                        ),
                                  ),
                                ),
                                const Spacer(),
                              ],
                            ),
                          ],
                        ),

                        //invertor and panel
                        if (false) // menuIsViewMap[33] == 1
                          ExpansionTile(
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                            title: Text(
                              'Inverter and Panel Details',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textGrey3,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            tilePadding: EdgeInsets.zero,
                            initiallyExpanded: false,
                            children: [
                              // const Text('Invertor Details'),
                              // const SizedBox(
                              //   height: 10,
                              // ),
                              ResponsiveRow(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Inverter Type',
                                      items: leadsState
                                          .leadDropdowns!
                                          .inverterType
                                          .map(
                                            (status) => DropdownItem<int>(
                                              id: status.inverterTypeId,
                                              name: status.inverterTypeName,
                                            ),
                                          )
                                          .toList(),
                                      controller: form.inverterTypeController,
                                      onItemSelected: (selectedId) {
                                        form.setInverterId(selectedId);
                                        final selectedItem = leadsState
                                            .leadDropdowns!
                                            .inverterType
                                            .firstWhere(
                                              (status) =>
                                                  status.inverterTypeId ==
                                                  selectedId,
                                            );
                                        form.inverterTypeController.text =
                                            selectedItem.inverterTypeName ?? '';
                                      },
                                      selectedValue: form.selectedInverterId,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CustomTextField(
                                      height: 90,
                                      controller:
                                          form.invertorCapacityController,
                                      hintText: 'Inverter Capacity',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Panel Brand',
                                      items: leadsState.leadDropdowns!.panelType
                                          .map(
                                            (status) => DropdownItem<int>(
                                              id: status.panelTypeId,
                                              name: status.panelTypeName,
                                            ),
                                          )
                                          .toList(),
                                      controller: form.panelBrandController,
                                      onItemSelected: (selectedId) {
                                        form.setPanelId(selectedId);
                                        final selectedItem = leadsState
                                            .leadDropdowns!
                                            .panelType
                                            .firstWhere(
                                              (status) =>
                                                  status.panelTypeId ==
                                                  selectedId,
                                            );
                                        form.panelBrandController.text =
                                            selectedItem.panelTypeName ?? '';
                                      },
                                      selectedValue: form.selectedPanelId,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),
                              ResponsiveRow(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      height: 90,
                                      controller: form.panelCapacityController,
                                      hintText: 'Panel Capacity (in kW)',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Panel Phase',
                                      items: leadsState.leadDropdowns!.phase
                                          .map(
                                            (status) => DropdownItem<int>(
                                              id: status.phaseId,
                                              name: status.phaseName,
                                            ),
                                          )
                                          .toList(),
                                      controller: form.panelPhaseController,
                                      onItemSelected: (selectedId) {
                                        form.setPhaseId(selectedId);
                                        final selectedItem = leadsState
                                            .leadDropdowns!
                                            .phase
                                            .firstWhere(
                                              (status) =>
                                                  status.phaseId == selectedId,
                                            );
                                        form.panelPhaseController.text =
                                            selectedItem.phaseName ?? '';
                                      },
                                      selectedValue: form.selectedPhaseId,
                                    ),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ],
                          ),

                        //consumer details
                        // if (menuIsViewMap[34] == 1)
                        //   ExpansionTile(
                        //     shape: const RoundedRectangleBorder(
                        //       borderRadius: BorderRadius.zero,
                        //     ),
                        //     title: Text(
                        //       'Additional details',
                        //       style: GoogleFonts.plusJakartaSans(
                        //         color: AppColors.textGrey3,
                        //         fontSize: 14,
                        //         fontWeight: FontWeight.w600,
                        //       ),
                        //     ),
                        //     tilePadding: EdgeInsets.zero,
                        //     initiallyExpanded: false,
                        //     // form.consumerNoController.text.isEmpty
                        //     //     ? false
                        //     //     : true,
                        //     children: [
                        //       const SizedBox(
                        //         height: 5,
                        //       ),
                        //       Row(
                        //         children: [
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.only(right: 8.0),
                        //               child: CustomTextField(
                        //                 readOnly: false,
                        //                 height: 54,
                        //                 controller:
                        //                     form.consumerNoController,
                        //                 hintText: 'Consumer no',
                        //                 labelText: '',
                        //                 inputFormatters: [
                        //                   FilteringTextInputFormatter.digitsOnly
                        //                 ],
                        //               ),
                        //             ),
                        //           ),
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.symmetric(
                        //                   horizontal: 4.0),
                        //               child: CustomTextField(
                        //                 readOnly: false,
                        //                 height: 54,
                        //                 controller: leadProvider
                        //                     .electricalSectionController,
                        //                 hintText: 'Electrical Section',
                        //                 labelText: '',
                        //               ),
                        //             ),
                        //           ),
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.only(left: 8.0),
                        //               child: CustomTextField(
                        //                 readOnly: false,
                        //                 height: 54,
                        //                 controller:
                        //                     form.connectedLoadController,
                        //                 hintText: 'Connected load',
                        //                 labelText: '',
                        //                 inputFormatters: [
                        //                   FilteringTextInputFormatter.digitsOnly
                        //                 ],
                        //               ),
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        //       const SizedBox(height: 8),
                        //       // Row 2: REP, Lead By, Work Type
                        //       Row(
                        //         children: [
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.only(right: 8.0),
                        //               child: CustomTextField(
                        //                 readOnly: false,
                        //                 height: 54,
                        //                 controller: form.repController,
                        //                 hintText: 'REP',
                        //                 labelText: '',
                        //               ),
                        //             ),
                        //           ),
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.symmetric(
                        //                   horizontal: 4.0),
                        //               child: CustomTextField(
                        //                 readOnly: false,
                        //                 height: 54,
                        //                 controller: form.leadByController,
                        //                 hintText: 'Lead By',
                        //                 labelText: '',
                        //               ),
                        //             ),
                        //           ),
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.only(left: 8.0),
                        //               child: CommonDropdown<int>(
                        //                 hintText: 'Work Type',
                        //                 items: leadProvider
                        //                     .leadDropdownData!.workType
                        //                     .map((status) => DropdownItem<int>(
                        //                           id: status.workTypeId,
                        //                           name: status.workTypeName,
                        //                         ))
                        //                     .toList(),
                        //                 controller:
                        //                     form.workTypeController,
                        //                 onItemSelected: (selectedId) {
                        //                   form.setWorkTypeId(selectedId);
                        //                   final selectedItem = leadProvider
                        //                       .leadDropdownData!.workType
                        //                       .firstWhere((status) =>
                        //                           status.workTypeId ==
                        //                           selectedId);
                        //                   form.workTypeController.text =
                        //                       selectedItem.workTypeName ?? '';
                        //                 },
                        //                 selectedValue:
                        //                     form.selectedWorkTypeId,
                        //               ),
                        //             ),
                        //           ),
                        //         ],
                        //       ),
                        //       const SizedBox(height: 8),
                        //       // Row 3: Additional Comments, Roof Type, Empty space
                        //       Row(
                        //         children: [
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.only(right: 8.0),
                        //               child: CustomTextField(
                        //                 readOnly: false,
                        //                 height: 54,
                        //                 controller: leadProvider
                        //                     .additionalCommentscONTROLLER,
                        //                 hintText: 'Any Additional Comments',
                        //                 labelText: '',
                        //               ),
                        //             ),
                        //           ),
                        //           Expanded(
                        //             child: Padding(
                        //               padding: const EdgeInsets.symmetric(
                        //                   horizontal: 4.0),
                        //               child: CommonDropdown<int>(
                        //                 hintText: 'Roof Type',
                        //                 items: leadProvider
                        //                     .leadDropdownData!.roofType
                        //                     .map((status) => DropdownItem<int>(
                        //                           id: status.roofTypeId,
                        //                           name: status.roofTypeName,
                        //                         ))
                        //                     .toList(),
                        //                 controller:
                        //                     form.roofTypeController,
                        //                 onItemSelected: (selectedId) {
                        //                   form.setRoofTypeId(selectedId);
                        //                   final selectedItem = leadProvider
                        //                       .leadDropdownData!.roofType
                        //                       .firstWhere((status) =>
                        //                           status.roofTypeId ==
                        //                           selectedId);
                        //                   form.roofTypeController.text =
                        //                       selectedItem.roofTypeName ?? '';
                        //                 },
                        //                 selectedValue:
                        //                     form.selectedRoofId,
                        //               ),
                        //             ),
                        //           ),
                        //           const Spacer()
                        //         ],
                        //       ),
                        //     ],
                        //   ),

                        //follow up
                        if (widget.isEdit == false)
                          ExpansionTile(
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                            title: Text(
                              'Follow-up Details',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textGrey3,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            tilePadding: EdgeInsets.zero,
                            initiallyExpanded: true,
                            children: [
                              const SizedBox(height: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 10),
                                  // Row 1: Branch, Department, Follow-up Status
                                  ResponsiveRow(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 8.0,
                                                ),
                                                child: CommonDropdown<int>(
                                                  hintText: 'Branch*',
                                                  selectedValue:
                                                      form.selectedBranchId,
                                                  items: settingsState.branches
                                                      .map(
                                                        (
                                                          source,
                                                        ) => DropdownItem<int>(
                                                          id:
                                                              source.branchId ??
                                                              0,
                                                          name:
                                                              source
                                                                  .branchName ??
                                                              '',
                                                        ),
                                                      )
                                                      .toList(),
                                                  controller:
                                                      form.branchController,
                                                  onItemSelected: (selectedId) {
                                                    form.selectedBranchId =
                                                        selectedId;
                                                    final selectedBranch =
                                                        settingsState.branches
                                                            .firstWhere(
                                                              (branch) =>
                                                                  branch
                                                                      .branchId ==
                                                                  selectedId,
                                                            );
                                                    form.branchController.text =
                                                        selectedBranch
                                                            .branchName ??
                                                        '';
                                                    form.selectedDepartmentId =
                                                        0;
                                                    form.departmentController
                                                        .clear();
                                                    form.selectedUserId = 0;
                                                    form.searchUserController
                                                        .clear();
                                                    context
                                                        .read<DropDownBloc>()
                                                        .add(
                                                          FilterStaffByBranchDeptEvent(
                                                            branchId:
                                                                selectedId,
                                                            departmentId: null,
                                                          ),
                                                        );
                                                  },
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 48,
                                            ), // Spacer for alignment
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 4.0,
                                                    ),
                                                child: CommonDropdown<int>(
                                                  key: ValueKey(
                                                    form.selectedBranchId,
                                                  ),
                                                  hintText: 'Department*',
                                                  selectedValue:
                                                      form.selectedDepartmentId,
                                                  items: settingsState
                                                      .departments
                                                      .map(
                                                        (
                                                          source,
                                                        ) => DropdownItem<int>(
                                                          id: source
                                                              .departmentId,
                                                          name:
                                                              source
                                                                  .departmentName ??
                                                              '',
                                                        ),
                                                      )
                                                      .toList(),
                                                  controller:
                                                      form.departmentController,
                                                  onItemSelected: (selectedId) {
                                                    form.selectedDepartmentId =
                                                        selectedId;
                                                    final selectedDepartment =
                                                        settingsState
                                                            .departments
                                                            .firstWhere(
                                                              (dept) =>
                                                                  dept.departmentId ==
                                                                  selectedId,
                                                            );
                                                    form
                                                            .departmentController
                                                            .text =
                                                        selectedDepartment
                                                            .departmentName ??
                                                        '';
                                                    form.selectedUserId = 0;
                                                    form.searchUserController
                                                        .clear();
                                                    context.read<DropDownBloc>().add(
                                                      FilterStaffByBranchDeptEvent(
                                                        branchId: form
                                                            .selectedBranchId,
                                                        departmentId:
                                                            selectedId,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 48,
                                            ), // Spacer for alignment
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  left: 8.0,
                                                ),
                                                child: CommonDropdown<int>(
                                                  hintText: 'Follow-up Status*',
                                                  items: dropDownState
                                                      .followUpData
                                                      .map(
                                                        (
                                                          status,
                                                        ) => DropdownItem<int>(
                                                          id:
                                                              status.statusId ??
                                                              0,
                                                          name:
                                                              status
                                                                  .statusName ??
                                                              '',
                                                        ),
                                                      )
                                                      .toList(),
                                                  controller: form
                                                      .followUpStatusController,
                                                  onItemSelected: (selectedId) {
                                                    form.selectedFollowUpId =
                                                        selectedId;
                                                    context.read<LeadsBloc>().add(
                                                      LoadLeadCustomFieldsByStatusEvent(
                                                        leadId: widget.isEdit
                                                            ? form.customerId
                                                            : 0,
                                                        statusId: selectedId,
                                                      ),
                                                    );
                                                    final selectedStatus =
                                                        dropDownState
                                                            .followUpData
                                                            .firstWhere(
                                                              (status) =>
                                                                  status
                                                                      .statusId ==
                                                                  selectedId,
                                                            );
                                                    form
                                                            .followUpStatusController
                                                            .text =
                                                        selectedStatus
                                                            .statusName ??
                                                        '';
                                                  },
                                                  selectedValue:
                                                      form.selectedFollowUpId,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 48,
                                              child: IconButton(
                                                tooltip: "Add Followup Status",
                                                icon: Icon(
                                                  Icons.add_circle,
                                                  color:
                                                      AppColors.primaryViolet,
                                                ),
                                                onPressed: () {
                                                  showDialog(
                                                    barrierDismissible: false,
                                                    context: context,
                                                    builder: (BuildContext context) {
                                                      return AddNewStatusWidget(
                                                        isEdit: false,
                                                        status: '',
                                                        followUp: '',
                                                        editId: '0',
                                                        isRegister: '',
                                                        colorCode: '',
                                                      );
                                                    },
                                                  ).then((value) {
                                                    if (context.mounted) {
                                                      context
                                                          .read<DropDownBloc>()
                                                          .add(
                                                            const LoadFollowUpStatusEvent(
                                                              "1",
                                                            ),
                                                          );
                                                    }
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  if (form.selectedFollowUpId != null &&
                                      form.selectedFollowUpId != 0)
                                    if (leadsState.isCustomFieldsLoading)
                                      const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    else if (leadsState
                                        .customFieldsByStatus
                                        .isNotEmpty)
                                      CustomFieldSectionWidget(
                                        controllerKey: CustomFieldControllerkey
                                            .leadStatus
                                            .value,
                                        key: customFieldLeadStatusKey,
                                        showMore: false,
                                        onFieldValuesChanged: (p0) {},
                                        customFields:
                                            leadsState.customFieldsByStatus,
                                        initialValues: const {},
                                      ),
                                  const SizedBox(height: 8),
                                  // Row 2: Assigned Staff, Remarks, Next Follow-up Date
                                  ResponsiveRow(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 8.0,
                                                ),
                                                child: CommonDropdown<int>(
                                                  hintText: 'Assigned Staff*',
                                                  items: dropDownState
                                                      .filteredStaffData
                                                      .map(
                                                        (
                                                          staff,
                                                        ) => DropdownItem<int>(
                                                          id: staff
                                                              .userDetailsId,
                                                          name: staff
                                                              .userDetailsName,
                                                        ),
                                                      )
                                                      .toList(),
                                                  controller:
                                                      form.searchUserController,
                                                  onItemSelected: (selectedId) {
                                                    form.selectedUserId =
                                                        selectedId;
                                                    final selectedStaff =
                                                        dropDownState
                                                            .filteredStaffData
                                                            .firstWhere(
                                                              (staff) =>
                                                                  staff
                                                                      .userDetailsId ==
                                                                  selectedId,
                                                            );
                                                    form
                                                        .searchUserController
                                                        .text = selectedStaff
                                                        .userDetailsName;
                                                  },
                                                  selectedValue:
                                                      form.selectedUserId,
                                                  enabled:
                                                      form.selectedBranchId !=
                                                      null,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 48), // Spacer
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 4.0,
                                                    ),
                                                child: CustomTextField(
                                                  height:
                                                      54, // Set height to 54
                                                  controller:
                                                      form.remarksController,
                                                  hintText: 'Remarks',
                                                  labelText: '',
                                                  keyboardType:
                                                      TextInputType.text, // Changed from multiline to text
                                                  showError:
                                                      form.showValidation &&
                                                      !_isFieldValid(
                                                        form
                                                            .remarksController
                                                            .text,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 48), // Spacer
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 8.0,
                                          ),
                                          child:
                                              form.isFollowupRequired(
                                                    dropDownState.followUpData,
                                                  ) &&
                                                  form
                                                      .followUpStatusController
                                                      .text
                                                      .isNotEmpty
                                              ? Row(
                                                  children: [
                                                    Expanded(
                                                      child: CustomTextField(
                                                        onTap: () async {
                                                          final DateTime?
                                                          picked = await showDatePicker(
                                                            context: context,
                                                            initialDate:
                                                                DateTime.now(),
                                                            firstDate:
                                                                DateTime.now(),
                                                            lastDate:
                                                                DateTime.now().add(
                                                                  const Duration(
                                                                    days: 365,
                                                                  ),
                                                                ),
                                                          );
                                                          if (picked != null) {
                                                            form
                                                                .followUpDateController
                                                                .text = DateFormat(
                                                              'dd MMM yyyy',
                                                            ).format(picked);
                                                          }
                                                        },
                                                        readOnly: true,
                                                        height: 54,
                                                        controller: form
                                                            .followUpDateController,
                                                        hintText: 'Next Follow-up Date*',
                                                        labelText: '',
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 48,
                                                      child: IconButton(
                                                        icon: const Icon(
                                                          Icons.calendar_today,
                                                        ),
                                                        onPressed: () async {
                                                          final DateTime?
                                                          picked = await showDatePicker(
                                                            context: context,
                                                            initialDate:
                                                                DateTime.now(),
                                                            firstDate:
                                                                DateTime.now(),
                                                            lastDate:
                                                                DateTime.now().add(
                                                                  const Duration(
                                                                    days: 365,
                                                                  ),
                                                                ),
                                                          );
                                                          if (picked != null) {
                                                            form
                                                                .followUpDateController
                                                                .text = DateFormat(
                                                              'dd MMM yyyy',
                                                            ).format(picked);
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Row(
                                                  children: [
                                                    const Expanded(
                                                      child: SizedBox(),
                                                    ),
                                                    const SizedBox(width: 48),
                                                  ],
                                                ), // Empty space when follow-up date is not required
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Added responsive row logic
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.sizeOf(context).width <= 800;
    if (!isMobile) {
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }

    List<Widget> mobileChildren = [];
    for (var child in children) {
      if (child is Expanded) {
        mobileChildren.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: child.child,
          ),
        );
      } else if (child is Flexible) {
        mobileChildren.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: child.child,
          ),
        );
      } else if (child is Spacer) {
        // skip
      } else if (child is SizedBox) {
        if (child.width != null && child.height == null) {
          // skip width-only sizedboxes
        } else {
          mobileChildren.add(child);
        }
      } else {
        mobileChildren.add(
          Padding(padding: const EdgeInsets.only(bottom: 12.0), child: child),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: mobileChildren,
    );
  }
}

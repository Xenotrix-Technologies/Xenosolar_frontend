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
import 'package:xeno_crm_flutter/constants/enums.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/cloudflare_upload.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/field_value_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_textfield_widget_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/scrollable_multiple_expansion_card.dart';

class NewLeadDrawerMobileWidget extends ConsumerStatefulWidget {
  final bool isEdit;
  final String customerId;

  const NewLeadDrawerMobileWidget(
      {super.key, required this.isEdit, required this.customerId});

  @override
  ConsumerState<NewLeadDrawerMobileWidget> createState() =>
      _NewLeadDrawerMobileWidgetState();
}

class _NewLeadDrawerMobileWidgetState extends ConsumerState<NewLeadDrawerMobileWidget> {
  bool _isFieldValid(String? value) => value != null && value.isNotEmpty;
  late FocusNode _leadNameFocusNode;
  List<ExpansibleController> _expansionControllers = [];

  ScrollController scrollController = ScrollController();
  final ScrollController _headerScrollController = ScrollController();
  final Map<int, bool> _expandedSections = {0: true, 5: true};
  late FocusNode enquiryNameNode;
  late FocusNode inverterTypeNode;
  late FocusNode panelBrandNode;
  late FocusNode phaseNode;
  late FocusNode roofTypeNode;
  late FocusNode amuntPaidNode;
  late FocusNode costIncludesNode;
  late FocusNode workTypeNode;
  late FocusNode sourceCategoryNode;

  late FocusNode enquiryForNode;
  late FocusNode peNode;
  late FocusNode creNode;
  late FocusNode leadTypeNode;

  late FocusNode followUpStatusNode;
  late FocusNode assignedStaffNode;

  int? expandedIndex = 0; // Default to the first tab being expanded
  bool _isProcessingClick = false;
  bool validatePhone = false;

  // final GlobalKey<_CustomFieldSectionWidgetState> _customFieldKey =
  //     GlobalKey<_CustomFieldSectionWidgetState>();

  void _toggleTab(int index) {
    if (_isProcessingClick) return;

    _isProcessingClick = true;

    // Use a local boolean to track the intended expansion state
    bool shouldExpand = expandedIndex != index;

    setState(() {
      if (shouldExpand) {
        // We want to expand this tab
        expandedIndex = index;
        _expansionControllers[index].expand();

        // Collapse all others
        for (int i = 0; i < _expansionControllers.length; i++) {
          if (i != index) {
            _expansionControllers[i].collapse();
          }
        }
      } else {
        // We want to collapse the currently expanded tab
        expandedIndex = null;
        _expansionControllers[index].collapse();
      }
    });

    // Your existing scroll code...
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });

    // Ensure we release the processing lock after animation completes
    Future.delayed(const Duration(milliseconds: 300), () {
      _isProcessingClick = false;
    });
  }
  // void _validateAndSubmit() {
  //   final dropDownState =
  //       context.read<DropDownBloc>().state;
  //   final form = ref.read(leadFormProvider);
  //   dropDownState.setShowValidation(true);

  //   if (dropDownState.isFormValid(
  //     form.leadNameController.text,
  //     form.enquirySourceController.text,
  //     form.contactNoController.text,
  //     form.addressController.text,
  //     form.cityController.text,
  //     form.stateController.text,
  //     form.followUpStatusController.text,
  //     form.assignToController.text,
  //   )) {
  //     _saveLead();
  //   }
  // }

  void _saveLead() async {
    final form = ref.read(leadFormProvider);
    final dropDownState = context.read<DropDownBloc>().state;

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
          sourceCategoryName: ''),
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
          nextFollowUpDate =
              DateFormat('yyyy-MM-dd').format(DateTime.parse(nextFollowUpDate));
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
              bytes, contentType, '$fieldId', context);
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
    context.read<LeadsBloc>().add(SaveLeadEvent({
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
            "customFields": (customFieldLeadStatusKey.currentState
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
          }
        }));
  }

  bool _validateForm(
      LeadFormControllers form, DropDownState dropDownState) {
    final branding = context.read<AuthBloc>().state.branding;
    String? errorMessage;
    final validation = customFieldLeadStatusKey.currentState?.validateForm();
    final validation2 =
        customFieldEnquirySourceKey.currentState?.validateForm();

    if (form.contactNoController.text.isEmpty) {
      errorMessage = 'Mobile number is required';
    } else if (validatePhone &&
        form.contactNoController.text.length != 10) {
      errorMessage = 'Mobile number must be 10 digits';
    } else if (form.followUpStatusController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please select Follow-up Status';
    } else if (form.branchController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please select Branch';
    } else if (form.departmentController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please select Department';
    } else if (form.searchUserController.text.isEmpty &&
        widget.isEdit == false) {
      errorMessage = 'Please Assign Staff';
    } else if (branding.enquiryForMandatory == 1 &&
        (form.selectedEnquiryForId == null ||
            form.selectedEnquiryForId == 0) &&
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
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 16,
              ),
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
    final dropDownBloc = context.read<DropDownBloc>();
    form.clearAll();
    dropDownBloc.add(const ResetDropDownValuesEvent());
    dropDownBloc.add(const LoadEnquirySourcesEvent(fetchUserSpecific: false));
    dropDownBloc.add(const LoadEnquiryForEvent(fetchUserSpecific: false));
  }

  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    sourceCategoryNode = FocusNode();
    _leadNameFocusNode = FocusNode();
    assignedStaffNode = FocusNode();
    enquiryForNode = FocusNode();
    enquiryNameNode = FocusNode();
    followUpStatusNode = FocusNode();
    expandedIndex = 0;
    inverterTypeNode = FocusNode();
    creNode = FocusNode();
    leadTypeNode = FocusNode();
    panelBrandNode = FocusNode();
    phaseNode = FocusNode();
    amuntPaidNode = FocusNode();
    costIncludesNode = FocusNode();
    roofTypeNode = FocusNode();
    workTypeNode = FocusNode();
    peNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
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
        leadsBloc.add(LoadLeadCustomFieldsByEnquiryForEvent(
          enquiryForId: form.selectedEnquiryForId ?? 0,
          leadId: form.customerId,
        ));
      } else {
        form.clearAll();

        final followUpStatus = dropDownBloc.state.followUpData.firstWhere(
          (s) => s.statusId == 11,
          orElse: () => const LeadStatusItem(statusId: -1),
        );
        if (followUpStatus.statusId == 11) {
          form.selectedFollowUpId = 11;
          form.followUpStatusController.text = followUpStatus.statusName ?? '';
          leadsBloc.add(const LoadLeadCustomFieldsByStatusEvent(
            leadId: 0,
            statusId: 11,
          ));
        } else {
          form.selectedFollowUpId = 0;
          form.followUpStatusController.clear();
        }

        form.branchController.text = loginBranchName;
        form.departmentController.text = loginDepartmentName;
        form.searchUserController.text = loginUserName;
        form.followUpDateController.text =
            DateFormat('dd MMM yyyy').format(DateTime.now());

        form.selectedUserId = loginUserId;
        form.selectedBranchId = loginBranchId;
        form.selectedDepartmentId = loginDepartmentId;

        dropDownBloc.add(FilterStaffByBranchDeptEvent(
          branchId: loginBranchId,
          departmentId: loginDepartmentId,
        ));

        int? selectedSourceId;
        if (settingsBloc.state.sourceCategories.isNotEmpty) {
          selectedSourceId = settingsBloc.state.sourceCategories.first.sourceId;
        }

        if (selectedSourceId != null) {
          form.selectedSourceId = selectedSourceId;
          final selectedItem = settingsBloc.state.sourceCategories
              .firstWhere((source) => source.sourceId == selectedSourceId);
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
          leadsBloc.add(LoadLeadCustomFieldsByEnquiryForEvent(
            leadId: widget.isEdit ? form.customerId : 0,
            enquiryForId: defaultEnquiryForId,
          ));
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
    _headerScrollController.dispose();

    super.dispose();
  }

  Widget _buildTabsHeader() {
    final settingsState =
        context.read<SettingsBloc>().state;
    final titles = [
      Text(
        'Basic details',
        style: GoogleFonts.plusJakartaSans(
          color: expandedIndex == 0 ? AppColors.textBlack : AppColors.textGrey3,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      Text(
        'Address',
        style: GoogleFonts.plusJakartaSans(
          color: expandedIndex == 1 ? AppColors.textBlack : AppColors.textGrey3,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      if (false) // menuIsViewMap[33] == 1
        Text(
          'Inverter and Panel Details',
          style: GoogleFonts.plusJakartaSans(
            color:
                expandedIndex == 2 ? AppColors.textBlack : AppColors.textGrey3,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      // Text(
      //   'Cost details',
      //   style: GoogleFonts.plusJakartaSans(
      //     color: expandedIndex == 2 ? AppColors.textBlack : AppColors.textGrey3,
      //     fontSize: 14,
      //     fontWeight: FontWeight.w500,
      //   ),
      // ),
      // Text(
      //   'Documents',
      //   style: GoogleFonts.plusJakartaSans(
      //     color: expandedIndex == 3 ? AppColors.textBlack : AppColors.textGrey3,
      //     fontSize: 14,
      //     fontWeight: FontWeight.w500,
      //   ),
      // ),
      // Text(
      //   'Additional details',
      //   style: GoogleFonts.plusJakartaSans(
      //     color: expandedIndex == 4 ? AppColors.textBlack : AppColors.textGrey3,
      //     fontSize: 14,
      //     fontWeight: FontWeight.w500,
      //   ),
      // ),
      if (!widget.isEdit)
        Text(
          'Follow-up Details',
          style: GoogleFonts.plusJakartaSans(
            color:
                expandedIndex == 3 ? AppColors.textBlack : AppColors.textGrey3,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
    ];

    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          Scrollbar(
            trackVisibility: false,
            interactive: false,
            controller: _headerScrollController,
            thumbVisibility: false,
            thickness: 3,
            radius: const Radius.circular(10),
            child: SingleChildScrollView(
              controller: _headerScrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  titles.length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: () => _toggleTab(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 4),
                        decoration: BoxDecoration(
                          color: expandedIndex == index
                              ? AppColors.lightBlueColor
                              : AppColors.scaffoldColor,
                          borderRadius: BorderRadius.circular(6.0),
                          border: expandedIndex == index
                              ? Border.all(
                                  color: AppColors.bluebutton, width: 1)
                              : null,
                        ),
                        child: titles[index],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Scroll arrows if needed
          if (MediaQuery.of(context).size.width >= 600) ...[
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _headerScrollController.hasClients &&
                      _headerScrollController.position.pixels > 10
                  ? Container(
                      width: 40,
                      color: AppColors.surfaceLight.withValues(alpha: 0.8),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 18),
                        onPressed: () {
                          _headerScrollController.animateTo(
                            _headerScrollController.position.pixels - 100,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: _headerScrollController.hasClients &&
                      _headerScrollController.position.hasContentDimensions &&
                      _headerScrollController.position.pixels <
                          _headerScrollController.position.maxScrollExtent - 10
                  ? Container(
                      width: 40,
                      color: AppColors.surfaceLight.withValues(alpha: 0.8),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_forward_ios, size: 18),
                        onPressed: () {
                          _headerScrollController.animateTo(
                            _headerScrollController.position.pixels + 100,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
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
        : '';

    return BlocListener<LeadsBloc, LeadsState>(
      listenWhen: (prev, curr) => prev.actionStatus != curr.actionStatus,
      listener: (context, state) {
        if (state.actionStatus == LeadsActionStatus.saved) {
          context
              .read<DashboardBloc>()
              .add(const RefreshDashboardEvent(isSilent: true));
          final custId = form.customerId;
          if (custId != 0) {
            context
                .read<LeadDetailsBloc>()
                .add(FetchLeadDetailsEvent(custId.toString()));
            context
                .read<CustomerDetailsBloc>()
                .add(SetCustomerDetailsIdEvent(custId));
          }
          _onDrawerClosed(context);
          if (mounted) Navigator.pop(context);
        }
      },
      child: BlocBuilder<DropDownBloc, DropDownState>(
        builder: (context, dropDownState) {
        return Scaffold(
          backgroundColor: AppColors.surfaceLight,
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  _onDrawerClosed(context);
                },
                child: Icon(
                  Icons.close,
                  size: 24,
                  color: AppColors.textGrey4,
                ),
              ),
            ),
            leadingWidth: 36,
            backgroundColor: AppColors.surfaceLight,
            surfaceTintColor: AppColors.surfaceLight,
            title: Row(
              children: [
                // CircleAvatar(
                //   radius: 16,
                //   backgroundColor: AppColors.transparent,
                //   child: ClipOval(
                //     child: displayLogo.startsWith('http')
                //         ? Image.network(
                //             displayLogo,
                //             height: 32,
                //             width: 32,
                //             fit: BoxFit.cover,
                //             errorBuilder: (context, error, stackTrace) =>
                //                 const SizedBox.shrink(),
                //           )
                //         : Image.asset(
                //             displayLogo,
                //             height: 32,
                //             width: 32,
                //             fit: BoxFit.cover,
                //             errorBuilder: (context, error, stackTrace) =>
                //                 const SizedBox.shrink(),
                //           ),
                //   ),
                // ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.isEdit ? 'Edit Lead details' : 'Add New Lead',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textBlack,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: _saveLead,
                child: Text(
                  'Save',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.bluebutton,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Column(
                children: [
                  const SizedBox(
                    height: 8,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildTabsHeader(),
                  ),
                ],
              ),
            ),
          ),
          body: MediaQuery.removePadding(
            removeTop: true,
            context: context,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: ScrollableMultipleExpansionCard(
                    onTabToggle: _toggleTab,
                    showScrollArrows: false,
                    controllersCallback: (controllers) {
                      _expansionControllers = controllers;
                    },
                    initialExpanded: const {
                      0: true,
                      // 3: true
                    },
                    titles: [
                      Text(
                        'Basic details',
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textGrey4,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Address',
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textGrey4,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (false) // menuIsViewMap[33] == 1
                        Text(
                          'Inverter and Panel Details',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textGrey4,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      // Text(
                      //   'Cost details',
                      //   style: GoogleFonts.plusJakartaSans(
                      //     color: AppColors.textGrey4,
                      //     fontSize: 14,
                      //     fontWeight: FontWeight.w600,
                      //   ),
                      // ),
                      // Text(
                      //   'Documents',
                      //   style: GoogleFonts.plusJakartaSans(
                      //     color: AppColors.textGrey3,
                      //     fontSize: 14,
                      //     fontWeight: FontWeight.w600,
                      //   ),
                      // ),
                      // Text(
                      //   'Additional details',
                      //   style: GoogleFonts.plusJakartaSans(
                      //     color: AppColors.textGrey4,
                      //     fontSize: 14,
                      //     fontWeight: FontWeight.w600,
                      //   ),
                      // ),
                      if (!widget.isEdit)
                        Text(
                          'Follow-up Details',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textGrey4,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                    childrens: [
                      buildBasicDetails(),
                      buildAddressDetails(),
                      if (false) // menuIsViewMap[33] == 1
                        buildInverterAndPanelDetails(),
                      // buildCostDetails(),
                      // buildDocumentsDetails(),
                      // buildAdditionalDetails(),
                      if (!widget.isEdit) buildFollowupDetails()
                    ]),
              ),
            ),
          ),
          );
        },
      ),
    );
  }

  Widget buildFollowupDetails() {
    final leadsState = context.watch<LeadsBloc>().state;
    final form = ref.read(leadFormProvider);
    final leadDetailsState =
        context.read<LeadDetailsBloc>().state;
    final settingsState =
        context.read<SettingsBloc>().state;
    final dropDownState =
        context.read<DropDownBloc>().state;
    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10,
            ),
            // CommonDropdown<int>(
            //   hintText: 'Follow-up Status*',
            //   items: dropDownState.followUpData
            //       .map((status) => DropdownItem<int>(
            //             id: status.statusId,
            //             name: status.statusName ?? '',
            //           ))
            //       .toList(),
            //   controller: form.followUpStatusController,
            //   onItemSelected: (selectedId) {
            //     form.selectedFollowUpId = selectedId;
            //     // if (!dropDownProvider
            //     //     .isFollowupRequired()) {
            //     //   form.followUpDateController
            //     //       .clear();
            //     // }
            //   },
            // ),

            const SizedBox(height: 10),
            CommonDropdown<int>(
              hintText: 'Branch*',
              selectedValue: form.selectedBranchId,
              items: settingsState.branches
                  .map((source) => DropdownItem<int>(
                        id: source.branchId ?? 0,
                        name: source.branchName ?? '',
                      ))
                  .toList(),
              controller: form.branchController,
              onItemSelected: (selectedId) {
                form.selectedBranchId = selectedId;

                // Update the controller text with the selected branch name
                final selectedBranch = settingsState.branches
                    .firstWhere((branch) => branch.branchId == selectedId);
                form.branchController.text =
                    selectedBranch.branchName ?? '';

                // Clear department and staff selections when branch changes
                form.selectedDepartmentId = 0;
                form.departmentController.clear();
                form.selectedUserId = 0;
                form.searchUserController.clear();

                // Filter staff based on new branch selection
                context.read<DropDownBloc>().add(FilterStaffByBranchDeptEvent(branchId: selectedId, departmentId: null));
              },
            ),
            SizedBox(
              height: 10,
            ),
            CommonDropdown<int>(
              key: ValueKey(form.selectedBranchId), // Add this line

              hintText: 'Department*',
              selectedValue: form.selectedDepartmentId,
              items: settingsState.departments
                  .map((source) => DropdownItem<int>(
                        id: source.departmentId,
                        name: source.departmentName ?? '',
                      ))
                  .toList(),
              controller: form.departmentController,
              onItemSelected: (selectedId) {
                form.selectedDepartmentId = selectedId;
                // Update the controller text with the selected department name
                final selectedDepartment =
                    settingsState.departments.firstWhere(
                  (dept) => dept.departmentId == selectedId,
                );
                form.departmentController.text =
                    selectedDepartment.departmentName ?? '';

                // Clear staff selection when department changes
                form.selectedUserId = 0;
                form.searchUserController.clear();

                // Filter staff based on both branch and department
                context.read<DropDownBloc>().add(FilterStaffByBranchDeptEvent(branchId: form.selectedBranchId, departmentId: selectedId));
              },
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              children: [
                Expanded(
                  child: CommonDropdown<int>(
                    hintText: 'Follow-up Status*',
                    items: dropDownState.followUpData
                        .map((status) => DropdownItem<int>(
                              id: status.statusId ?? 0,
                              name: status.statusName ?? '',
                            ))
                        .toList(),
                    controller: form.followUpStatusController,
                    onItemSelected: (selectedId) {
                      form.selectedFollowUpId = selectedId;
                      // Update the controller text
                      leadsState.customFieldsByStatus.clear();
                      context.read<LeadsBloc>().add(LoadLeadCustomFieldsByStatusEvent(leadId: widget.isEdit ? form.customerId : 0, statusId: selectedId));
                      final selectedStatus = dropDownState.followUpData
                          .firstWhere(
                              (status) => status.statusId == selectedId);
                      form.followUpStatusController.text =
                          selectedStatus.statusName ?? '';
                    },
                    selectedValue: form.selectedFollowUpId,
                  ),
                ),
                IconButton(
                  tooltip: "Add Followup Status",
                  icon: Icon(Icons.add_circle, color: AppColors.primaryViolet),
                  onPressed: () {
                    showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return const UnmigratedFeaturePage(title: 'Add Status');
                      },
                    ).then((value) {
                      if (context.mounted) {
                        context.read<DropDownBloc>().add(const LoadFollowUpStatusEvent("1"));
                      }
                    });
                  },
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            CommonDropdown<int>(
              hintText: 'Assigned Staff*',
              // Use filtered staff data instead of all staff data
              items: dropDownState.filteredStaffData
                  .map((staff) => DropdownItem<int>(
                        id: staff.userDetailsId,
                        name: staff.userDetailsName,
                      ))
                  .toList(),
              controller: form.searchUserController,
              onItemSelected: (selectedId) {
                form.selectedUserId = selectedId;

                // Update the controller text with the selected staff name
                final selectedStaff = dropDownState.filteredStaffData
                    .firstWhere((staff) => staff.userDetailsId == selectedId);
                form.searchUserController.text =
                    selectedStaff.userDetailsName;
              },
              selectedValue: form.selectedUserId,
              // Disable if branch or department is not selected
              enabled: form.selectedBranchId != null,
            ),
            if (form.selectedFollowUpId != null &&
                form.selectedFollowUpId != 0)
              // customFieldSection(),
              BlocBuilder<LeadsBloc, LeadsState>(
builder: (context, leadsState) {
                  if (leadsState.isCustomFieldsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (leadsState.customFieldsByStatus.isNotEmpty) {
                    return CustomFieldSectionWidget(
                      controllerKey: CustomFieldControllerkey.leadStatus.value,
                      key: customFieldLeadStatusKey,
                      onFieldValuesChanged: (p0) {
                        print("kikisdhuqe $p0");
                        var f = [];
                        for (var element in p0) {
                          f.add(element.toJson());
                        }
                        print("kikisdhuqe de $f");
                      },
                      customFields: leadsState.customFieldsByStatus,
                      initialValues: {},
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),

            const SizedBox(height: 10),
            CustomTextField(
              height: 90,
              controller: form.remarksController,
              hintText: 'Remarks',
              labelText: '',
              minLines: 3,
              keyboardType: TextInputType.multiline,
              showError: false &&
                  !_isFieldValid(form.remarksController.text),
            ),
            const SizedBox(height: 8),
            if (form.isFollowupRequired(dropDownState.followUpData) &&
                form.followUpStatusController.text.isNotEmpty)
              CustomTextField(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    form.followUpDateController.text =
                        DateFormat('dd MMM yyyy').format(picked);
                    // "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                  }
                },
                readOnly: true,
                height: 54,
                controller: form.followUpDateController,
                hintText: 'Next Follow-up Date*',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      form.followUpDateController.text =
                          DateFormat('dd MMM yyyy').format(picked);
                    }
                  },
                ),
                labelText: '',
              ),
          ],
        ),
      ],
    );
  }

  Widget buildAdditionalDetails() {
    return const SizedBox.shrink();
  }

  Widget buildDocumentsDetails() {
    return const SizedBox.shrink();
  }

  Widget buildAddressDetails() {
    final leadsState = context.watch<LeadsBloc>().state;
    

    final form = ref.read(leadFormProvider);
    final leadDetailsState =
        context.read<LeadDetailsBloc>().state;
    final dropDownState =
        context.read<DropDownBloc>().state;
    return Column(
      children: [
        CustomTextfieldWidgetMobile(
          controller: form.addressController,
          labelText: 'Address',
          showError: false &&
              !_isFieldValid(form.addressController.text),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.centerRight,
          children: [
            CustomTextfieldWidgetMobile(
              controller: form.mapLinkController,
              labelText: 'Map link',
              onChanged: (value) {
                form.extractCoordinates();
              },
              showError: false &&
                  !_isFieldValid(form.mapLinkController.text),
            ),
            Positioned(
              right: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<String>(
                    icon: Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textBlack),
                    onSelected: (String value) {
                      if (value == 'current') {
                        form.useCurrentLocation();
                      } else if (value == 'custom') {
                        form.mapLinkController.text = '';
                        form.latitudeController.text = '';
                        form.longitudeController.text = '';
                        form.extractCoordinates();
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'current',
                        child: Text('Use current location'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'custom',
                        child: Text('Custom entry'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CustomTextfieldWidgetMobile(
          controller: form.latitudeController,
          labelText: 'Latitude',
        ),
        const SizedBox(height: 8),
        CustomTextfieldWidgetMobile(
          controller: form.longitudeController,
          labelText: 'Longitude',
        ),
        const SizedBox(height: 8),
        CommonDropdown<int>(
          hintText: 'District',
          items: dropDownState.districtList
              .map((status) => DropdownItem<int>(
                    id: status.districtId ?? 0,
                    name: status.districtName ?? '',
                  ))
              .toList(),
          controller: form.districtController,
          onItemSelected: (int? newValue) {
            if (newValue != null) {
              final selectedEnquiryFor = dropDownState.districtList
                  .firstWhere((task) => task.districtId == newValue);
              form.selectedDistrictId = newValue;
              form.districtController.text =
                  selectedEnquiryFor.districtName ?? '';
            }
          },
          selectedValue: form.selectedDistrictId != null &&
                  dropDownState.districtList.any((item) =>
                      item.districtId == form.selectedDistrictId)
              ? form.selectedDistrictId
              : null,
        ),
        const SizedBox(height: 8),
        CustomTextfieldWidgetMobile(
          controller: form.pincodeController,
          labelText: 'Pincode',
          showError: false &&
              !_isFieldValid(form.pincodeController.text),
        ),
        const SizedBox(height: 8),
        CustomTextfieldWidgetMobile(
          controller: form.stateController,
          labelText: 'State',
          showError: false &&
              !_isFieldValid(form.stateController.text),
        ),
      ],
    );
  }

  Widget buildCostDetails() {
    return const SizedBox.shrink();
  }

  Widget buildInverterAndPanelDetails() {
    return const SizedBox.shrink();
  }

  Widget buildBasicDetails() {
    final leadsState = context.watch<LeadsBloc>().state;
    final form = ref.read(leadFormProvider);
    final settingsState = context.watch<SettingsBloc>().state;
    final branding = context.watch<AuthBloc>().state.branding;
    final menuIsViewMap = context.watch<PermissionBloc>().state.menuIsViewMap;

    final leadDetailsState =
        context.read<LeadDetailsBloc>().state;
    final dropDownState =
        context.read<DropDownBloc>().state;
    return Column(
      children: [
        CustomTextfieldWidgetMobile(
          // height: 54,
          controller: form.leadNameController,
          labelText: 'Lead Name',
          // labelText: '',
          focusNode: _leadNameFocusNode,
          // showError: false &&
          //     !_isFieldValid(form.leadNameController.text),
        ),
        const SizedBox(
          height: 10,
        ),
        if (menuIsViewMap[145] == 1) ...[
          CustomTextfieldWidgetMobile(
            focusNode: FocusNode(),
            controller: form.referenceNameController,
            labelText: 'Reference Name',
          ),
          const SizedBox(height: 10),
        ],
        if (menuIsViewMap[146] == 1) ...[
          CustomTextfieldWidgetMobile(
            controller: form.cityController,
            labelText: 'Place',
            showError: false &&
                !_isFieldValid(form.cityController.text),
          ),
          const SizedBox(height: 10),
          CommonDropdown<int>(
            hintText: 'Location',
            items: dropDownState.locationList
                .map((loc) => DropdownItem<int>(
                      id: loc.locationId ?? 0,
                      name: loc.locationName ?? '',
                    ))
                .toList(),
            onItemSelected: (selectedId) {
              form.selectedLocationId = selectedId;
            },
            selectedValue: form.selectedLocationId,
          ),
          const SizedBox(height: 10),
        ],

        if (menuIsViewMap[149] == 1) ...[
          CommonDropdown<int>(
            hintText: 'Source',
            items: settingsState.sourceCategories
                .map((source) => DropdownItem<int>(
                      id: source.sourceId,
                      name: source.sourceName ?? '',
                    ))
                .toList(),
            controller: form.sourceCategoryController,
            onItemSelected: (selectedId) {
              form.selectedSourceId = selectedId;
              final selectedItem = settingsState.sourceCategories
                  .firstWhere((source) => source.sourceId == selectedId);
              form.sourceCategoryController.text =
                  selectedItem.sourceName ?? '';
              form.selectedEnquiryForId = 0;
form.selectedEnquiryForName = '';
              form.enquiryForController.clear();

              context.read<DropDownBloc>().add(
                  FilterEnquiryForByCategoryEvent(selectedId));
            },
            selectedValue: form.selectedSourceId,
          ),
          const SizedBox(height: 10),
        ],

        if (form.selectedSourceId != null &&
            form.selectedSourceId! > 0)
          Row(
            children: [
              Expanded(
                child: CommonDropdown<int>(
                  hintText:
                      'Enquiry Source${branding.enquirySourceMandatory == 1 ? '*' : ''}',
                  items: dropDownState.enquiryData
                      .map((source) => DropdownItem<int>(
                            id: source.enquirySourceId,
                            name: source.enquirySourceName ?? '',
                          ))
                      .toList(),
                  controller: form.enquirySourceController,
                  onItemSelected: (selectedId) {
                    form.selectedEnquirySourceId = selectedId;
                    final selectedItem = dropDownState.enquiryData
                        .firstWhere(
                            (source) => source.enquirySourceId == selectedId);

                    form.enquirySourceController.text =
                        selectedItem.enquirySourceName ?? '';
                  },
                  selectedValue: form.selectedEnquirySourceId,
                ),
              ),
              IconButton(
                tooltip: "Add Enquiry Source",
                icon: Icon(Icons.add_circle, color: AppColors.primaryViolet),
                onPressed: () {
                  showDialog(
                    barrierDismissible: false,
                    context: context,
                    builder: (BuildContext context) {
                      return const UnmigratedFeaturePage(title: 'Add Enquiry Source');
                    },
                  ).then((value) {
                    if (context.mounted) {
                      context.read<DropDownBloc>().add(const LoadEnquirySourcesEvent());
                    }
                  });
                },
              ),
            ],
          ),

        const SizedBox(
          height: 10,
        ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 📱 Phone TextField
            Expanded(
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: form.contactNoController,
                builder: (context, value, child) {
                  final isValid = value.text.length == 10;

                  return CustomTextField(
                    controller: form.contactNoController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      if (validatePhone) LengthLimitingTextInputFormatter(10),
                    ],
                    hintText: 'Mobile No*',
                    labelText: '',
                    height: 54,
                    suffixIcon: validatePhone
                        ? Icon(
                            isValid ? Icons.check_circle : Icons.cancel,
                            color: isValid ? AppColors.success : AppColors.error,
                          )
                        : null,
                  );
                },
              ),
            ),

            const SizedBox(width: 8),

            // ☑️ Validation Checkbox
            Tooltip(
              message: "Enable to validate phone number",
              child: Checkbox(
                value: validatePhone,
                onChanged: (checked) {
                  setState(() {
                    validatePhone = checked ?? false;
                  });
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: CommonDropdown<int>(
                hintText:
                    'Enquiry For${branding.enquiryForMandatory == 1 ? '*' : ''}',
                enabled: form.selectedSourceId != null,
                items: dropDownState.filteredEnquiryForData
                    .map((status) => DropdownItem<int>(
                          id: status.enquiryForId,
                          name: status.enquiryForName,
                        ))
                    .toList(),
                controller: form.enquiryForController,
                onItemSelected: (int? newValue) {
                  if (newValue != null) {
                    final selectedEnquiryFor = dropDownState
                        .filteredEnquiryForData
                        .firstWhere((task) => task.enquiryForId == newValue);
                    form.selectedEnquiryForId = 
                        newValue;
form.selectedEnquiryForName = selectedEnquiryFor.enquiryForName;
                    context.read<LeadsBloc>().add(LoadLeadCustomFieldsByEnquiryForEvent(
                      leadId: widget.isEdit ? form.customerId : 0,
                      enquiryForId: newValue,
                    ));
                  }
                },
                selectedValue: form.selectedEnquiryForId,
              ),
            ),
            IconButton(
              tooltip: "Add Enquiry For",
              icon: Icon(Icons.add_circle, color: AppColors.primaryViolet),
              onPressed: () {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return const UnmigratedFeaturePage(title: 'Add Enquiry For');
                  },
                ).then((value) {
                  if (context.mounted) {
                    context.read<DropDownBloc>().add(const LoadEnquiryForEvent());
                    context.read<DropDownBloc>().add(
                        FilterEnquiryForByCategoryEvent(
                            form.selectedSourceId ?? 0));
                  }
                });
              },
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        if (menuIsViewMap[104] == 1) ...[
          CustomTextfieldWidgetMobile(
            focusNode: FocusNode(),
            controller: form.projectCostController,
            labelText: 'Total Project Cost',
            keyBoardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(
            height: 10,
          ),
        ],
        if (menuIsViewMap[147] == 1) ...[
          CustomTextfieldWidgetMobile(
            focusNode: FocusNode(),
            controller: form.commissionController,
            labelText: 'Commission',
            keyBoardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 10),
        ],
        if (menuIsViewMap[148] == 1) ...[
          if (branding.consumerNameMandatory == 1) ...[
            CustomTextfieldWidgetMobile(
              controller: form.consumerNameController,
              labelText: 'Consumer Name',
            ),
            const SizedBox(height: 10),
          ],
          if (branding.consumerContactNoMandatory == 1) ...[
            CustomTextfieldWidgetMobile(
              controller: form.consumerContactNoController,
              labelText: 'Contact No',
              keyBoardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            const SizedBox(height: 10),
          ],
        ],
        // if (form.selectedEnquiryForId != null &&
        //     form.selectedEnquiryForId != 0)
        //   // customFieldSection(),
        //   if (leadsState.isCustomFieldsLoading)
        //     const Center(child: CircularProgressIndicator())
        //   else if (leadsState.customFieldsByEnquiryFor.isNotEmpty)
        //     CustomFieldSectionWidget(
        //       controllerKey: CustomFieldControllerkey.enquirySource.value,
        //       key: customFieldEnquirySourceKey,

        //       initialFieldValues: widget.isEdit
        //           ? leadsState.customFieldsByEnquiryFor
        //               .map((e) => FieldValueModel(
        //                   customFieldId: e.customFieldId, value: e.datavalue))
        //               .toList()
        //           : [],
        //       onFieldValuesChanged: (p0) {},
        //       customFields: leadsState.customFieldsByEnquiryFor,
        //       initialValues: const {}, // Pre-fill if editing
        //     ),
        if (form.selectedEnquiryForId != null &&
            form.selectedEnquiryForId != 0)
          BlocBuilder<LeadsBloc, LeadsState>(
builder: (context, leadsState) {
              if (leadsState.isCustomFieldsLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (leadsState.customFieldsByEnquiryFor.isNotEmpty) {
                // Use Consumer to rebuild only when custom field values change
                return CustomFieldSectionWidget(
                  controllerKey: CustomFieldControllerkey.enquirySource.value,
                  key: customFieldEnquirySourceKey,
                  initialFieldValues: widget.isEdit
                      ? leadsState.customFieldsByEnquiryFor
                          .map((e) => FieldValueModel(
                              customFieldId: e.customFieldId,
                              value: e.datavalue))
                          .toList()
                      : leadsState.customFieldsByEnquiryFor
                          .map((e) => FieldValueModel(
                              customFieldId: e.customFieldId,
                              value: form
                                  .getCustomFieldValue(e.customFieldId ?? 0)))
                          .toList(),
                  onFieldValuesChanged: (fieldValues) {
                    if (!widget.isEdit) {
                      for (var fieldValue in fieldValues) {
                        form.updateCustomFieldValue(
                            fieldValue.customFieldId ?? 0,
                            fieldValue.value ?? '');
                      }
                    }
                  },
                  customFields: leadsState.customFieldsByEnquiryFor,
                  initialValues: const {},
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
        // CustomAutocomplete<UserStatusType>(
        //   focusNode: leadTypeNode,
        //   showOptionsOnTap: true,
        //   optionsViewOpenDirection: OptionsViewOpenDirection.down,
        //   items: UserStatusType.values,
        //   displayStringFunction: (model) => model.name,
        //   defaultText: form.selectedEnquiryForName,
        //   labelText: 'Lead type',
        //   controller: form.leadtypeController,
        //   onSelected: (UserStatusType selectedItem) {
        //     form.selectedLeadTypeUserId = selectedItem.value;
        //     form.leadtypeController.text = selectedItem.name;
        //     dropDownState.notifyListeners();
        //   },
        // ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/core/audio_file_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/enums.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/field_value_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_lead_status_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/custom_app_bar_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/auto_complete_textfield_search.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_textfield_widget_mobile.dart';

class AddFollowupDialog extends ConsumerStatefulWidget {
  final String customerName;
  final String statusId;
  final String? amount;
  const AddFollowupDialog({
    super.key,
    required this.customerName,
    this.statusId = '0',
    this.amount,
  });

  @override
  ConsumerState<AddFollowupDialog> createState() => _AddFollowupDialogState();
}

class _AddFollowupDialogState extends ConsumerState<AddFollowupDialog> {
  late FocusNode _leadNameFocusNode;
  late FocusNode statusNode;
  late FocusNode staffNode;
  List<LeadStatusItem> _filteredFollowUpStatuses = [];
  List<LeadStatusItem> _filteredTransferStatuses = [];
  bool showTransferStatus = false;
  bool showTime = false;
  bool showTransfer = false;
  bool showAmountForMain = false;
  bool showAmountForSecondary = false;
  bool get showAmount => showAmountForMain || showAmountForSecondary;
  late TextEditingController amountController;

  @override
  void dispose() {
    _leadNameFocusNode.dispose();
    statusNode.dispose();
    staffNode.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    _leadNameFocusNode = FocusNode();
    statusNode = FocusNode();
    staffNode = FocusNode();
    
    double? parsedAmount = double.tryParse(widget.amount ?? '');
    if (parsedAmount != null && parsedAmount > 0) {
      if (parsedAmount == parsedAmount.toInt()) {
        amountController = TextEditingController(text: parsedAmount.toInt().toString());
      } else {
        amountController = TextEditingController(text: parsedAmount.toString());
      }
    } else {
      amountController = TextEditingController();
    }
    final form = ref.read(leadFormProvider);
    final dropDownState =
        context.read<DropDownBloc>().state;
    final settingsState =
        context.read<SettingsBloc>().state;
    form.transferStatusController.clear();
    form.selectedTransferStatusId = 0;
    form.followUpTimeController.clear();

    form.messageController
        .clear(); // Clear remarks textfield by default

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _leadNameFocusNode.requestFocus();
      context.read<LeadsBloc>().add(LoadLeadCustomFieldsByStatusEvent(statusId: form.selectedStatusId ?? 0, leadId: form.customerId));

      // Ensure that branches, departments, and staff details are loaded
      if (settingsState.branches.isEmpty) {
        context.read<SettingsBloc>().add(const LoadBranchesSettingsEvent());
      }
      if (settingsState.departments.isEmpty) {
        context.read<SettingsBloc>().add(const LoadDepartmentsSettingsEvent());
      }
      if (dropDownState.searchUserDetails.isEmpty) {
        context.read<DropDownBloc>().add(const LoadUserDetailsEvent());
      }

      // Fetch specific sub-statuses for the current status
      // Prioritize widget.statusId, then provider's selectedStatusId
      String targetStatusId = widget.statusId?.toString() ??
          form.selectedStatusId?.toString() ??
          '0';

      if (targetStatusId != '0' && targetStatusId != 'null') {
        final parentStatuses =
            await _fetchStatusById(targetStatusId);
        bool parentHasAmount = parentStatuses.isNotEmpty && parentStatuses.first.isAmount == 1;
        if (mounted) {
          setState(() {
            showAmountForMain = parentHasAmount;
            _filteredFollowUpStatuses = parentStatuses.isNotEmpty
                ? parentStatuses.first.subStatuses
                        ?.map((s) => LeadStatusItem(
                              statusId: s.subStatusId,
                              statusName: s.subStatusName,
                            ))
                        .toList() ??
                    []
                : [];
          });
        }

        //transfer status
        if (targetStatusId != '0' && targetStatusId != 'null') {
          final transferStatusesData = await _fetchTransferStatusById(targetStatusId);
          bool transferHasAmount = transferStatusesData.isNotEmpty && transferStatusesData.first.isAmount == 1;
          if (mounted) {
            setState(() {
              showTransferStatus =
                  transferStatusesData.first.isTransferStatus == 1;
              showTime = transferStatusesData.first.isTime == 1;
              showTransfer = transferStatusesData.first.isTransfer == 1;
              showAmountForSecondary = transferHasAmount;
              _filteredTransferStatuses = transferStatusesData.isNotEmpty
                  ? transferStatusesData.first.transferStatuses
                          ?.map((s) => LeadStatusItem(
                                statusId: s.subStatusId,
                                statusName: s.subStatusName,
                              ))
                          .toList() ??
                      []
                  : [];
            });
          }
        }
      }
    });
    super.initState();
  }

  void _clearDateControllerIfNotRequired() {
    final dropDownState =
        context.read<DropDownBloc>().state;
    final form = ref.read(leadFormProvider);
    if (!form.isFollowupRequired(dropDownState.followUpData)) {
      form.nextFollowUpDateController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(leadFormProvider);
    final dropDownState = context.watch<DropDownBloc>().state;
    final settingsState = context.watch<SettingsBloc>().state;
    final audioProvider = context.watch<AudioFileBloc>();

    return BlocBuilder<DropDownBloc, DropDownState>(
      builder: (context, dropDownState) {
        return !AppStyles.isWebScreen(context)
            ? Scaffold(
                backgroundColor: AppColors.whiteColor,
                appBar: CustomAppBarWidget(
                  title: 'Add follow up\n',
                  richText: widget.customerName,
                  isRichTextClickable: true,
                  onRichTextPressed: () {
                    context.push('${RouteNames.customerDetailMobile}${form.customerId}/true');
                  },
                  onLeadingPressed: () {
                    Navigator.of(context).pop();
                  },
                  onSavePressed: () async {
                    await _saveFollowUp(
                      form,
                      dropDownState,
                      settingsState,
                      audioProvider,
                    );
                  },
                ),
                body: _addFollowUpSection(
                    dropDownState: dropDownState,
                    form: form,
                    settingsState: settingsState,
                    audioProvider: audioProvider),
              )
            : AlertDialog(
                backgroundColor: AppColors.whiteColor,
                surfaceTintColor: AppColors.transparent,
                scrollable: AppStyles.isWebScreen(context) ? false : false,
                content: SizedBox(
                  width: AppStyles.isWebScreen(context)
                      ? MediaQuery.of(context).size.width / 3
                      : MediaQuery.of(context).size.width,
                  child: _addFollowUpSection(
                      dropDownState: dropDownState,
                      form: form,
                      settingsState: settingsState,
                      audioProvider: audioProvider),
                ),
                actions: [
                  CustomElevatedButton(
                    buttonText: 'Cancel',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    backgroundColor: AppColors.whiteColor,
                    borderColor: AppColors.appViolet,
                    textColor: AppColors.appViolet,
                  ),
                  CustomElevatedButton(
                    buttonText: 'Add',
                    onPressed: () async {
                      await _saveFollowUp(
                        form,
                        dropDownState,
                        settingsState,
                        audioProvider,
                      );
                    },
                    backgroundColor: AppColors.appViolet,
                    borderColor: AppColors.appViolet,
                    textColor: AppColors.whiteColor,
                  ),
                ],
              );
      },
    );
  }

  Future<List<SearchLeadStatusModel>> _fetchStatusById(String statusId) async {
    try {
      final response = await sl<ApiClient>()
          .get(endPoint: '${ApiConfig.getStatusById}?status_id=$statusId');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is List) {
          return data.map((e) => SearchLeadStatusModel.fromJson(e)).toList();
        } else if (data is Map<String, dynamic>) {
          return [SearchLeadStatusModel.fromJson(data)];
        }
      }
    } catch (_) {}
    return [];
  }

  Future<List<SearchLeadStatusModel>> _fetchTransferStatusById(
      String statusId) async {
    try {
      final response = await sl<ApiClient>().get(
          endPoint: '${ApiConfig.getTransferStatusById}?status_id=$statusId');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is List) {
          return data.map((e) => SearchLeadStatusModel.fromJson(e)).toList();
        } else if (data is Map<String, dynamic>) {
          return [SearchLeadStatusModel.fromJson(data)];
        }
      }
    } catch (_) {}
    return [];
  }

  Future<void> _saveFollowUp(
    LeadFormControllers form,
    DropDownState dropDownState,
    SettingsState settingsState,
    AudioFileBloc audioProvider,
  ) async {
    final leadsState = context.read<LeadsBloc>().state;
    if (!form.isFollowupRequired(dropDownState.followUpData)) {
      form.nextFollowUpDateController.clear();
    }

    final selectedStatus = dropDownState.followUpData.firstWhere(
      (status) => status.statusId == form.selectedStatusId,
      orElse: () => LeadStatusItem(
        followup: 0,
        statusId: 0,
        statusName: '',
        statusOrder: 0,
      ),
    );

    final selectedUser = dropDownState.searchUserDetails.firstWhere(
      (user) => user.userDetailsId == form.selectedUserId,
      orElse: () => UserDetailItem(
        userDetailsId: 0,
        userDetailsName: '',
      ),
    );

    // Check for missing mandatory documents
    List<String> missingDocs = [];
    for (var field in leadsState.customFieldsByStatus) {
      if (field.missingMandatoryDocumentNames != null &&
          field.missingMandatoryDocumentNames!.isNotEmpty) {
        missingDocs.addAll(field.missingMandatoryDocumentNames!);
      }
    }

    if (missingDocs.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Missing Documents'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Please upload the following mandatory documents:'),
                const SizedBox(height: 10),
                ...missingDocs.map((doc) => Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Text('• $doc',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                    )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (!_validateFollowUpForm(
        form,
        dropDownState,
        selectedStatus.statusName,
        selectedUser.userDetailsName,
        settingsState)) {
      return;
    }

    // Upload audio files if any
    List<Map<String, String>> uploadedAudioFiles = [];
    if (audioProvider.audios.isNotEmpty) {
      uploadedAudioFiles = await audioProvider.uploadAllAudios(
        form.customerId.toString(),
        context,
      );
    }

    final storage = sl<StorageService>();
    final loginUserId = int.tryParse(storage.userId) ?? 0;
    final loginUserName = storage.userName;
    context.read<LeadsBloc>().add(SaveFollowUpEvent({
      "FollowUp": {
        "Status_Id": form.selectedStatusId ?? 0,
        "Status_Name": selectedStatus.statusName ?? '',
        "Next_FollowUp_date": form.nextFollowUpDateController.text,
        "By_User_Id": loginUserId,
        "By_User_Name": loginUserName,
        "To_User_Id": form.selectedUserId ?? 0,
        "To_User_Name": selectedUser.userDetailsName,
        "Branch_Id": form.selectedBranchId ?? 0,
        "Branch_Name": form.branchController.text,
        "Department_Id": form.selectedDepartmentId,
        "Department_Name": form.departmentController.text,
        "customFields": customFieldLeadStatusKey.currentState?.getFieldValuesAsJson(),
        "Remark": form.messageController.text,
        "Audio_Files": uploadedAudioFiles,
        "Amount": amountController.text,
      },
      "Customer_Id": int.parse(form.customerId.toString()),
      "FollowUp_Flag": form.nextFollowUpDateController.text.isNotEmpty ? 1 : 0,
    }));
    if (mounted) {
      Navigator.of(context).pop();
    }

    // Clear audio files after successful save
    audioProvider.clearAudios();
  }

  bool _validateFollowUpForm(
    LeadFormControllers form,
    DropDownState dropDownState,
    String? statusName,
    String? userDetailsName,
    SettingsState settingsState,
  ) {
    String? errorMessage;
    final validation = customFieldLeadStatusKey.currentState?.validateForm();

    if (form.statusController.text.isEmpty ||
        statusName == null ||
        statusName.isEmpty) {
      errorMessage = 'Follow Up Status Required';
    } else if (form.searchUserController.text.isEmpty ||
        userDetailsName == null ||
        userDetailsName.isEmpty) {
      errorMessage = 'Please Assign Staff';
    } else if (form.isFollowupRequired(dropDownState.followUpData) &&
        form.nextFollowUpDateController.text.isEmpty) {
      errorMessage = 'Please select followup Date';
    } else if (form.selectedBranchId! <= 0 &&
        form.selectedDepartmentId <= 0) {
      errorMessage = 'Please select Branch And Department';
    } else if (validation?.isValid == false) {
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

  Padding _addFollowUpSection({
    required SettingsState settingsState,
    required LeadFormControllers form,
    required DropDownState dropDownState,
    required AudioFileBloc audioProvider,
  }) {
    final leadsState = context.watch<LeadsBloc>().state;
    final menuIsViewMap = context.watch<PermissionBloc>().state.menuIsViewMap;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: ListView(
        shrinkWrap: true,
        children: [
          SizedBox(height: 4),
          CommonDropdown<int>(
            hintText: 'Status*',

            // ✅ Filter out null IDs
            items: _filteredFollowUpStatuses
                .where((status) => status.statusId != null)
                .map((status) => DropdownItem<int>(
                      id: status.statusId!, // ✅ guaranteed unique
                      name: status.statusName ?? '',
                    ))
                .toList(),

            controller: form.statusController,

            onItemSelected: (selectedId) async {
              form.selectedStatusId = selectedId;

              if (selectedId != null) {
                final selectedItem = _filteredFollowUpStatuses.firstWhere(
                  (status) => status.statusId == selectedId,
                  orElse: () => LeadStatusItem(statusId: selectedId, statusName: ''),
                );

                // ✅ Sync controller text
                form.statusController.text =
                    selectedItem.statusName ?? '';

                // Check if selected status has isAmount == 1
                final statusData =
                    await _fetchStatusById(selectedId.toString());
                final transferStatusesData = await _fetchTransferStatusById(selectedId.toString());

                bool mainHasAmount = (statusData.isNotEmpty && statusData.first.isAmount == 1) ||
                                     (transferStatusesData.isNotEmpty && transferStatusesData.first.isAmount == 1);

                if (mounted) {
                  setState(() {
                    showAmountForMain = mainHasAmount;
                    showAmountForSecondary = false; // reset secondary when main changes
                    showTransferStatus = transferStatusesData.isNotEmpty &&
                        transferStatusesData.first.isTransferStatus == 1;
                    showTime = transferStatusesData.isNotEmpty && transferStatusesData.first.isTime == 1;
                    showTransfer = transferStatusesData.isNotEmpty && transferStatusesData.first.isTransfer == 1;
                    _filteredTransferStatuses = transferStatusesData.isNotEmpty
                        ? transferStatusesData.first.transferStatuses
                                ?.map((s) => LeadStatusItem(
                                      statusId: s.subStatusId,
                                      statusName: s.subStatusName,
                                    ))
                                .toList() ??
                            []
                        : [];
                  });
                }
              }
            },

            // ✅ Only set value if it exists EXACTLY ONCE
            selectedValue: form.selectedStatusId ?? 0,
          ),
          if (showTransferStatus) const SizedBox(height: 16),
          if (showTransferStatus)
            CommonDropdown<int>(
              hintText: 'Secondary Status',

              // ✅ Filter out null IDs
              items: _filteredTransferStatuses
                  .where((status) => status.statusId != null)
                  .map((status) => DropdownItem<int>(
                        id: status.statusId!, // ✅ guaranteed unique
                        name: status.statusName ?? '',
                      ))
                  .toList(),

              controller: form.transferStatusController,

              onItemSelected: (selectedId) async {
                form.selectedTransferStatusId = selectedId;

                if (selectedId != null) {
                  final selectedItem = _filteredTransferStatuses.firstWhere(
                    (status) => status.statusId == selectedId,
                    orElse: () => LeadStatusItem(statusId: selectedId, statusName: ''),
                  );

                  // ✅ Sync controller text
                  form.transferStatusController.text =
                      selectedItem.statusName ?? '';

                  // Check if secondary status requires amount
                  final statusData =
                      await _fetchStatusById(selectedId.toString());
                  final transferStatusesData = await _fetchTransferStatusById(selectedId.toString());

                  bool secondaryHasAmount = (statusData.isNotEmpty && statusData.first.isAmount == 1) ||
                                           (transferStatusesData.isNotEmpty && transferStatusesData.first.isAmount == 1);

                  if (mounted) {
                    setState(() {
                      showAmountForSecondary = secondaryHasAmount;
                    });
                  }
                }
              },

              // ✅ Only set value if it exists EXACTLY ONCE
              selectedValue: form.selectedTransferStatusId ?? 0,
            ),
          if (showAmount) ...[
            const SizedBox(height: 16),
            CustomTextField(
              readOnly: false,
              height: 54,
              controller: amountController,
              hintText: 'Amount',
              labelText: '',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
              ],
            ),
          ],
          const SizedBox(height: 16),

          if (showTransfer) ...[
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
                setState(() {
                  form.selectedBranchId = selectedId;
                  final selectedBranch = settingsState.branches
                      .firstWhere((branch) => branch.branchId == selectedId);
                  form.branchController.text =
                      selectedBranch.branchName ?? '';

                  form.selectedDepartmentId = 0;
                  form.departmentController.clear();
                  form.selectedUserId = 0;
                  form.searchUserController.clear();

                  context.read<DropDownBloc>().add(FilterStaffByBranchDeptEvent(branchId: selectedId, departmentId: null));
                });
              },
            ),
            const SizedBox(height: 8),
            CommonDropdown<int>(
              key: ValueKey(form.selectedBranchId),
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
                setState(() {
                  form.selectedDepartmentId = selectedId;
                  final selectedDepartment = settingsState.departments
                      .firstWhere((dept) => dept.departmentId == selectedId);
                  form.departmentController.text =
                      selectedDepartment.departmentName ?? '';

                  form.selectedUserId = 0;
                  form.searchUserController.clear();

                  context.read<DropDownBloc>().add(FilterStaffByBranchDeptEvent(branchId: form.selectedBranchId, departmentId: selectedId));
                });
              },
            ),
            const SizedBox(height: 16),
            BlocBuilder<DropDownBloc, DropDownState>(
      builder: (context, dropDownState) {
                return CustomAutocompleteSearch<UserDetailItem>(
                  focusNode: staffNode,
                  showOptionsOnTap: true,
                  maxHeight: 300,
                  optionsViewOpenDirection: OptionsViewOpenDirection.down,
                  items: dropDownState.filteredStaffData,
                  displayStringFunction: (staff) => staff.userDetailsName ?? '',
                  defaultText: form.searchUserController.text,
                  labelText: 'Assigned Staff*',
                  controller: form.searchUserController,
                  suffixIcon: const Icon(Icons.search),
                  onSelected: (UserDetailItem selected) {
                    form.selectedUserId = selected.userDetailsId;

                    form.searchUserController.text =
                        selected.userDetailsName ?? '';
                  },
                  onChanged: (value) {
                    context.read<DropDownBloc>().add(FilterStaffEvent(value));
                  },
                  onSearch: (query) async {
                    context.read<DropDownBloc>().add(FilterStaffEvent(query));
                  },
                );
              },
            )
            // CommonDropdown<int>(
            //   hintText: 'Assigned Staff*',
            //   items: dropDownState.filteredStaffData
            //       .map((staff) => DropdownItem<int>(
            //             id: staff.userDetailsId,
            //             name: staff.userDetailsName,
            //           ))
            //       .toList(),
            //   controller: form.searchUserController,
            //   onItemSelected: (selectedId) {
            //     setState(() {
            //       form.selectedUserId = selectedId;
            //       final selectedStaff = dropDownState.filteredStaffData
            //           .firstWhere((staff) => staff.userDetailsId == selectedId);
            //       form.searchUserController.text =
            //           selectedStaff.userDetailsName;
            //     });
            //   },
            //   selectedValue: form.selectedUserId,
            //   enabled: form.selectedBranchId != null,
            // ),
          ],

          const SizedBox(height: 16),

          CustomTextfieldWidgetMobile(
            controller: form.messageController,
            labelText: 'Remarks',
            focusNode: _leadNameFocusNode,
            maxLines: 4,
            minLines: 2,
          ),

          const SizedBox(height: 16),

          if (form.isFollowupRequired(dropDownState.followUpData))
            CustomTextField(
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  form.nextFollowUpDateController.text =
                      DateFormat('dd MMM yyyy').format(picked);
                }
              },
              readOnly: true,
              height: 54,
              controller: form.nextFollowUpDateController,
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
                    form.nextFollowUpDateController.text =
                        DateFormat('dd MMM yyyy').format(picked);
                  }
                },
              ),
              labelText: '',
            ),
          const SizedBox(height: 16),
          if (showTime)
            CustomTextField(
              onTap: () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null) {
                  // Format as 12-hour with AM/PM or 24-hour as needed
                  form.followUpTimeController.text =
                      picked.format(context);
                  // OR for custom format (e.g., 14:30):
                  // form.nextFollowUpDateController.text =
                  //     '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                }
              },
              readOnly: true,
              height: 54,
              controller: form.followUpTimeController,
              hintText: 'Time*', // Updated hint
              suffixIcon: IconButton(
                icon: const Icon(Icons.access_time), // Changed icon
                onPressed: () async {
                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) {
                    form.followUpTimeController.text =
                        picked.format(context);
                  }
                },
              ),
              labelText: '',
            ),

          if (form.isFollowupRequired(dropDownState.followUpData))
            const SizedBox(height: 16),

          if (form.selectedStatusId != null &&
              form.selectedStatusId != 0)
            if (leadsState.customFieldsByStatus.isNotEmpty)
              CustomFieldSectionWidget(
                controllerKey: CustomFieldControllerkey.leadStatus.value,
                key: customFieldLeadStatusKey,
                showMore: (menuIsViewMap[67] ?? 0) == 1,
                onFieldValuesChanged: (p0) {
                  print("kikisdhuqe $p0");
                  var f = [];
                  for (var element in p0) {
                    f.add(element.toJson());
                  }
                  print("kikisdhuqe de $f");
                },
                customFields: leadsState.customFieldsByStatus,
                initialFieldValues: leadsState.customFieldsByStatus
                    .map((e) => FieldValueModel(
                        customFieldId: e.customFieldId, value: e.datavalue))
                    .toList(),
              ),

          const SizedBox(height: 16),

          // Audio Recording Section
          if ((menuIsViewMap[67] ?? 0) == 1)
            _buildAudioSection(audioProvider),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildAudioSection(AudioFileBloc provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.greyMid.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.greyMid.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: provider.isRecording
                  ? AppColors.error.withValues(alpha: 0.1)
                  : AppColors.greyMid.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: provider.isRecording ? AppColors.error : AppColors.greyMid,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Recording Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (provider.isRecording) ...[
                      Icon(
                        provider.isRecordingPaused
                            ? Icons.pause
                            : Icons.fiber_manual_record,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        provider.isRecordingPaused
                            ? 'Recording Paused'
                            : 'Recording...',
                        style: const TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        provider.formattedRecordingDuration,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else
                      ...[],
                  ],
                ),

                // Web-specific instructions
                if (kIsWeb) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: AppColors.navy, size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Web Recording: Allow microphone access when prompted',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Recording Control Buttons
                if (!provider.isRecording) ...[
                  // Recording start buttons
                  if (kIsWeb) ...[
                    // Two options for web recording
                    Column(
                      children: [
                        // Primary recording button (record package)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              provider.debugRecordingState();
                              await provider.startRecording();
                              provider.debugRecordingState();
                            },
                            icon: const Icon(Icons.mic, size: 20),
                            label: const Text('Start Recording'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: AppColors.surfaceLight,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 8,
                        ),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await provider.addAudioFile();
                            },
                            icon: const Icon(Icons.audiotrack, size: 20),
                            label: const Text('Add Audio file'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: AppColors.surfaceLight,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Mobile recording button
                    ElevatedButton.icon(
                      onPressed: () async {
                        provider.debugRecordingState();
                        await provider.startRecording();
                        provider.debugRecordingState();
                      },
                      icon: const Icon(Icons.mic, size: 20),
                      label: const Text('Start Recording'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: AppColors.surfaceLight,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ] else ...[
                  // Recording control buttons (pause, stop, cancel)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      // Pause/Resume Button (only for record package, not native web)
                      if (provider.nativeMediaRecorder == null) ...[
                        ElevatedButton.icon(
                          onPressed: provider.isRecordingPaused
                              ? provider.resumeRecording
                              : provider.pauseRecording,
                          icon: Icon(
                              provider.isRecordingPaused
                                  ? Icons.play_arrow
                                  : Icons.pause,
                              size: 20),
                          label: Text(
                              provider.isRecordingPaused ? 'Resume' : 'Pause'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.warning,
                            foregroundColor: AppColors.surfaceLight,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],

                      // Stop Button
                      ElevatedButton.icon(
                        onPressed: () async {
                          print('=== STOPPING RECORDING ===');
                          provider.debugRecordingState();

                          // Use appropriate stop method based on which recorder is active
                          if (kIsWeb && provider.nativeMediaRecorder != null) {
                            await provider.stopNativeWebRecording();
                          } else {
                            await provider.stopRecording();
                          }

                          provider.debugRecordingState();
                        },
                        icon: const Icon(Icons.stop, size: 20),
                        label: const Text('Stop'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: AppColors.surfaceLight,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),

                      // Cancel Button
                      ElevatedButton.icon(
                        onPressed: () async {
                          print('=== CANCELLING RECORDING ===');
                          provider.debugRecordingState();
                          await provider.cancelRecording();
                          provider.debugRecordingState();
                        },
                        icon: const Icon(Icons.cancel, size: 20),
                        label: const Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.greyMid,
                          foregroundColor: AppColors.surfaceLight,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.audio_file, size: 16, color: AppColors.greyMid),
              const SizedBox(width: 8),
              Text(
                'Audio Files (${provider.audios.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.greyMid,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (provider.audios.isEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.greyMid.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.greyMid.withValues(alpha: 0.2)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.audiotrack, size: 48, color: AppColors.greyMid),
                  SizedBox(height: 8),
                  Text(
                    'No audio files yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.greyMid,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Record audio or upload files to get started',
                    style: TextStyle(fontSize: 12, color: AppColors.greyMid),
                  ),
                ],
              ),
            ),
          ] else ...[
            Column(
              children: provider.audios.asMap().entries.map((entry) {
                int index = entry.key;
                AudioFile audioFile = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.navy.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.greyMid.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: audioFile.isRecording
                              ? AppColors.error.withValues(alpha: 0.1)
                              : AppColors.navy.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(
                          audioFile.isRecording ? Icons.mic : Icons.audiotrack,
                          color:
                              audioFile.isRecording ? AppColors.error : AppColors.navy,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              audioFile.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                if (audioFile.isRecording) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'RECORDED',
                                      style: TextStyle(
                                        color: AppColors.surfaceLight,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  '${(audioFile.data.length / 1024).toStringAsFixed(1)} KB',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.greyMid,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '.${audioFile.extension}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.greyMid,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (audioFile.isPlaying) {
                                provider.pauseAudio(index);
                              } else {
                                provider.playAudio(index);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.navy,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                audioFile.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: AppColors.surfaceLight,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => provider.stopAudio(),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.warning,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.stop,
                                color: AppColors.surfaceLight,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Remove Audio File'),
                                    content: Text(
                                        'Remove "${audioFile.name}" from this follow-up?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          provider.removeAudio(index);
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Audio file "${audioFile.name}" removed.'),
                                              duration:
                                                  const Duration(seconds: 2),
                                            ),
                                          );
                                        },
                                        child: const Text('Remove',
                                            style:
                                                TextStyle(color: AppColors.error)),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.close,
                                color: AppColors.error,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

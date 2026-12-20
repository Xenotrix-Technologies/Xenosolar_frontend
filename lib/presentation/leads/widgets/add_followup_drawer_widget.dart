import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/core/audio_file_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/leads/leads_state.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/enums.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/custom_field_by_status.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/field_value_model.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class AddFollowupDrawerWidget extends StatefulWidget {
  final String? amount;
  final int? customerId;
  final int? initialStatusId;
  final String? initialStatusName;
  final int? initialBranchId;
  final String? initialBranchName;
  final int? initialDepartmentId;
  final String? initialDepartmentName;
  final int? initialUserId;
  final String? initialUserName;

  const AddFollowupDrawerWidget({
    super.key,
    this.amount,
    this.customerId,
    this.initialStatusId,
    this.initialStatusName,
    this.initialBranchId,
    this.initialBranchName,
    this.initialDepartmentId,
    this.initialDepartmentName,
    this.initialUserId,
    this.initialUserName,
  });

  @override
  State<AddFollowupDrawerWidget> createState() =>
      _AddFollowupDrawerWidgetState();
}

class _AddFollowupDrawerWidgetState extends State<AddFollowupDrawerWidget> {
  late FocusNode _leadNameFocusNode;
  bool showAmount = false;
  late TextEditingController amountController;

  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _branchController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _searchUserController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _nextFollowUpDateController =
      TextEditingController();

  int? _selectedStatusId;
  int? _selectedBranchId;
  int _selectedDepartmentId = 0;
  int? _selectedUserId;

  @override
  void initState() {
    super.initState();
    _leadNameFocusNode = FocusNode();

    _selectedStatusId = widget.initialStatusId;
    _statusController.text = widget.initialStatusName ?? '';
    _selectedBranchId = widget.initialBranchId;
    _branchController.text = widget.initialBranchName ?? '';
    _selectedDepartmentId = widget.initialDepartmentId ?? 0;
    _departmentController.text = widget.initialDepartmentName ?? '';
    _selectedUserId = widget.initialUserId;
    _searchUserController.text = widget.initialUserName ?? '';

    double? parsedAmount = double.tryParse(widget.amount ?? '');
    if (parsedAmount != null && parsedAmount > 0) {
      if (parsedAmount == parsedAmount.toInt()) {
        amountController =
            TextEditingController(text: parsedAmount.toInt().toString());
      } else {
        amountController = TextEditingController(text: parsedAmount.toString());
      }
    } else {
      amountController = TextEditingController();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _leadNameFocusNode.requestFocus();
      final leadsBloc = context.read<LeadsBloc>();
      final dropDownState = context.read<DropDownBloc>().state;
      final custId = widget.customerId ?? leadsBloc.state.customerId;

      leadsBloc.add(LoadLeadCustomFieldsByStatusEvent(
        statusId: _selectedStatusId ?? 0,
        leadId: custId,
      ));

      if (_selectedStatusId != null && _selectedStatusId != 0) {
        final selectedItem = dropDownState.followUpData.firstWhere(
          (status) => status.statusId == _selectedStatusId,
          orElse: () =>
              LeadStatusItem(statusId: _selectedStatusId, statusName: ''),
        );
        if (mounted) {
          setState(() {
            showAmount = selectedItem.isAmount == 1;
            if (_statusController.text.isEmpty) {
              _statusController.text = selectedItem.statusName ?? '';
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _leadNameFocusNode.dispose();
    amountController.dispose();
    _statusController.dispose();
    _branchController.dispose();
    _departmentController.dispose();
    _searchUserController.dispose();
    _messageController.dispose();
    _nextFollowUpDateController.dispose();
    super.dispose();
  }

  bool _isFollowupRequiredNew(List<LeadStatusItem> followUpData) {
    if (_selectedStatusId == null || _selectedStatusId == 0) return false;
    try {
      final selected =
          followUpData.firstWhere((s) => s.statusId == _selectedStatusId);
      return selected.followup == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final leadsState = context.watch<LeadsBloc>().state;
    final dropDownState = context.watch<DropDownBloc>().state;
    final settingsState = context.watch<SettingsBloc>().state;
    final menuIsViewMap =
        context.watch<PermissionBloc>().state.menuIsViewMap;
    final audioProvider = context.watch<AudioFileBloc>();
    final custId = widget.customerId ?? leadsState.customerId;

    return BlocListener<LeadsBloc, LeadsState>(
      listenWhen: (prev, curr) => prev.actionStatus != curr.actionStatus,
      listener: (context, state) {
        if (state.actionStatus == LeadsActionStatus.followUpSaved) {
          context.read<AudioFileBloc>().clearAudios();
          if (mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Container(
        color: AppColors.surfaceLight,
        width: AppStyles.isWebScreen(context)
            ? MediaQuery.of(context).size.width / 3
            : MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              Text(
                'Add follow-up',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              CommonDropdown<int>(
                hintText: 'Follow-up Status*',
                items: dropDownState.followUpData
                    .map((status) => DropdownItem<int>(
                          id: status.statusId ?? 0,
                          name: status.statusName ?? '',
                        ))
                    .toList(),
                controller: _statusController,
                onItemSelected: (selectedId) {
                  final selectedItem = dropDownState.followUpData.firstWhere(
                    (status) => status.statusId == selectedId,
                    orElse: () => LeadStatusItem(
                        statusId: selectedId, statusName: ''),
                  );
                  context.read<LeadsBloc>().add(
                        LoadLeadCustomFieldsByStatusEvent(
                          leadId: custId,
                          statusId: selectedId,
                        ),
                      );
                  setState(() {
                    _selectedStatusId = selectedId;
                    _statusController.text = selectedItem.statusName ?? '';
                    showAmount = selectedItem.isAmount == 1;
                  });
                },
                selectedValue: _selectedStatusId,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: CommonDropdown<int>(
                        hintText: 'Branch*',
                        selectedValue: _selectedBranchId,
                        items: settingsState.branches
                            .map((source) => DropdownItem<int>(
                                  id: source.branchId ?? 0,
                                  name: source.branchName ?? '',
                                ))
                            .toList(),
                        controller: _branchController,
                        onItemSelected: (selectedId) {
                          final selectedBranch = settingsState.branches
                              .firstWhere(
                                  (branch) => branch.branchId == selectedId);
                          setState(() {
                            _selectedBranchId = selectedId;
                            _branchController.text =
                                selectedBranch.branchName ?? '';
                            _selectedDepartmentId = 0;
                            _departmentController.clear();
                            _selectedUserId = 0;
                            _searchUserController.clear();
                          });
                          context.read<DropDownBloc>().add(
                                FilterStaffByBranchDeptEvent(
                                  branchId: selectedId,
                                  departmentId: null,
                                ),
                              );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: CommonDropdown<int>(
                        key: ValueKey(_selectedBranchId),
                        hintText: 'Department*',
                        selectedValue: _selectedDepartmentId,
                        items: settingsState.departments
                            .map((source) => DropdownItem<int>(
                                  id: source.departmentId,
                                  name: source.departmentName ?? '',
                                ))
                            .toList(),
                        controller: _departmentController,
                        onItemSelected: (selectedId) {
                          final selectedDepartment = settingsState.departments
                              .firstWhere(
                                  (dept) => dept.departmentId == selectedId);
                          setState(() {
                            _selectedDepartmentId = selectedId;
                            _departmentController.text =
                                selectedDepartment.departmentName ?? '';
                            _selectedUserId = 0;
                            _searchUserController.clear();
                          });
                          context.read<DropDownBloc>().add(
                                FilterStaffByBranchDeptEvent(
                                  branchId: _selectedBranchId,
                                  departmentId: selectedId,
                                ),
                              );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: CommonDropdown<int>(
                  hintText: 'Assigned Staff*',
                  items: dropDownState.filteredStaffData
                      .map((staff) => DropdownItem<int>(
                            id: staff.userDetailsId,
                            name: staff.userDetailsName,
                          ))
                      .toList(),
                  controller: _searchUserController,
                  onItemSelected: (selectedId) {
                    final selectedStaff = dropDownState.filteredStaffData
                        .firstWhere(
                            (staff) => staff.userDetailsId == selectedId);
                    setState(() {
                      _selectedUserId = selectedId;
                      _searchUserController.text =
                          selectedStaff.userDetailsName;
                    });
                  },
                  selectedValue: _selectedUserId,
                  enabled: _selectedBranchId != null,
                ),
              ),
              const SizedBox(height: 10),
              if (_selectedStatusId != null && _selectedStatusId != 0)
                if (leadsState.customFieldsByStatus.isNotEmpty)
                  CustomFieldSectionWidget(
                    controllerKey: CustomFieldControllerkey.leadStatus.value,
                    key: customFieldLeadStatusKey,
                    showMore: (menuIsViewMap[67] ?? 0) == 1,
                    onFieldValuesChanged: (p0) {
                      var f = [];
                      for (var element in p0) {
                        f.add(element.toJson());
                      }
                    },
                    customFields: leadsState.customFieldsByStatus,
                    initialFieldValues: leadsState.customFieldsByStatus
                        .map((e) => FieldValueModel(
                            customFieldId: e.customFieldId, value: e.datavalue))
                        .toList(),
                  ),
              const SizedBox(height: 16),
              CustomTextField(
                height: 90,
                controller: _messageController,
                hintText: 'Remarks',
                labelText: '',
                focusNode: _leadNameFocusNode,
                minLines: 3,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 16),
              if (_isFollowupRequiredNew(dropDownState.followUpData))
                CustomTextField(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      _nextFollowUpDateController.text =
                          DateFormat('dd MMM yyyy').format(picked);
                    }
                  },
                  readOnly: true,
                  height: 54,
                  controller: _nextFollowUpDateController,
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
                        _nextFollowUpDateController.text =
                            DateFormat('dd MMM yyyy').format(picked);
                      }
                    },
                  ),
                  labelText: '',
                ),
              const SizedBox(height: 16),
              if ((menuIsViewMap[67] ?? 0) == 1)
                _buildAudioSection(audioProvider),
              if (_isFollowupRequiredNew(dropDownState.followUpData))
                const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomElevatedButton(
                    buttonText: 'Cancel',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    backgroundColor: AppColors.whiteColor,
                    borderColor: AppColors.appViolet,
                    textColor: AppColors.appViolet,
                  ),
                  const SizedBox(width: 8),
                  CustomElevatedButton(
                    buttonText: 'Add follow-up',
                    isLoading:
                        leadsState.actionStatus == LeadsActionStatus.loading,
                    onPressed: () {
                      if (leadsState.actionStatus ==
                          LeadsActionStatus.loading) {
                        return;
                      }
                      _saveFollowUp(
                        leadsState,
                        dropDownState,
                        audioProvider,
                        custId,
                      );
                    },
                    backgroundColor: AppColors.appViolet,
                    borderColor: AppColors.appViolet,
                    textColor: AppColors.whiteColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveFollowUp(
    LeadsState leadsState,
    DropDownState dropDownState,
    AudioFileBloc audioProvider,
    int custId,
  ) async {
    final selectedStatus = dropDownState.followUpData.firstWhere(
      (status) => status.statusId == _selectedStatusId,
      orElse: () => const LeadStatusItem(
        followup: 0,
        statusId: 0,
        statusName: '',
        statusOrder: 0,
      ),
    );

    final selectedUser = dropDownState.searchUserDetails.firstWhere(
      (user) => user.userDetailsId == _selectedUserId,
      orElse: () => const UserDetailItem(
        userDetailsId: 0,
        userDetailsName: '',
      ),
    );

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
      leadsState.customFieldsByStatus,
      dropDownState.followUpData,
    )) {
      return;
    }

    List<Map<String, String>> uploadedAudioFiles = [];
    if (audioProvider.audios.isNotEmpty) {
      uploadedAudioFiles = await audioProvider.uploadAllAudios(
        custId.toString(),
        context,
      );
    }

    String formattedFollowUpDate = _nextFollowUpDateController.text;
    if (formattedFollowUpDate.isNotEmpty) {
      try {
        final parsed = DateFormat('dd MMM yyyy').parse(formattedFollowUpDate);
        formattedFollowUpDate = DateFormat('yyyy-MM-dd').format(parsed);
      } catch (_) {}
    }

    final storage = sl<StorageService>();
    final loginUserId = storage.userId;
    final loginUserName = storage.userName;

    if (!mounted) return;
    context.read<LeadsBloc>().add(SaveFollowUpEvent({
          "FollowUp": {
            "Status_Id": _selectedStatusId ?? 0,
            "Status_Name": selectedStatus.statusName ?? '',
            "Next_FollowUp_date": formattedFollowUpDate,
            "By_User_Id": loginUserId,
            "By_User_Name": loginUserName,
            "To_User_Id": _selectedUserId ?? 0,
            "To_User_Name": selectedUser.userDetailsName,
            "Branch_Id": _selectedBranchId ?? 0,
            "Branch_Name": _branchController.text,
            "Department_Id": _selectedDepartmentId,
            "Department_Name": _departmentController.text,
            "customFields":
                customFieldLeadStatusKey.currentState?.getFieldValuesAsJson(),
            "Remark": _messageController.text,
            "Audio_Files": uploadedAudioFiles,
            "Transfer_Status_Id": "0",
            "Transfer_Status_Name": "",
            "Followup_Time": "",
            "amount": amountController.text,
          },
          "Customer_Id": custId,
        }));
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
                    ],
                  ],
                ),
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
                if (!provider.isRecording) ...[
                  if (kIsWeb) ...[
                    Column(
                      children: [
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
                        const SizedBox(height: 8),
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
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
                      ElevatedButton.icon(
                        onPressed: () async {
                          provider.debugRecordingState();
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
                      ElevatedButton.icon(
                        onPressed: () async {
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
                                builder: (BuildContext dialogContext) {
                                  return AlertDialog(
                                    title: const Text('Remove Audio File'),
                                    content: Text(
                                        'Remove "${audioFile.name}" from this follow-up?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          provider.removeAudio(index);
                                          Navigator.pop(dialogContext);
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

  bool _validateFollowUpForm(
    List<CustomFieldByStatusId> customFields,
    List<LeadStatusItem> followUpData,
  ) {
    String? errorMessage;

    final validation = customFieldLeadStatusKey.currentState?.validateForm();

    int missingMandatoryDocumentCount = 0;
    for (var field in customFields) {
      if (field.missingMandatoryDocumentNames != null &&
          field.missingMandatoryDocumentNames!.isNotEmpty) {
        missingMandatoryDocumentCount +=
            field.missingMandatoryDocumentNames!.length;
      }
    }

    if (missingMandatoryDocumentCount > 0) {
      errorMessage = 'document uploads pending';
    } else if (_selectedStatusId == null || _selectedStatusId == 0) {
      errorMessage = 'Follow Up Status Required';
    } else if (_selectedBranchId == null ||
        _selectedBranchId == 0 ||
        _selectedBranchId == -1) {
      errorMessage = 'Please select Branch';
    } else if (_selectedDepartmentId <= 0 || _selectedDepartmentId == -1) {
      errorMessage = 'Please select Department';
    } else if (_selectedUserId == null || _selectedUserId == 0) {
      errorMessage = 'Please Assign Staff';
    } else if (_isFollowupRequiredNew(followUpData) &&
        (_nextFollowUpDateController.text.isEmpty ||
            _nextFollowUpDateController.text.trim().isEmpty)) {
      errorMessage = 'Please select followup Date';
    } else if (validation != null && validation.isValid == false) {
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
}

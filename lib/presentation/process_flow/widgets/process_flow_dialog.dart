import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/tasks/task_page_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_report_model.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/dropdown_repository.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_details_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:xeno_crm_flutter/application/forms/form_settings_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';

import 'package:xeno_crm_flutter/application/core/image_upload_bloc.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/presentation/forms/widgets/custom_form_filler_view.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';

class ProcessFlowDialog extends StatefulWidget {
  final TaskReportModel task;

  const ProcessFlowDialog({
    super.key,
    required this.task,
  });

  @override
  State<ProcessFlowDialog> createState() => ProcessFlowDialogState();
}

class ProcessFlowDialogState extends State<ProcessFlowDialog> {
  late Future<List<TaskTypeStatusItem>> statusOptionsFuture;
  late TaskTypeStatusItem selectedStatus;
  bool isSaving = false;
  bool isInitialized = false;
  bool showScheduleNotes = false;
  bool showDescription = false;
  bool showFollowUpDate = false;

  @override
  void initState() {
    super.initState();

    statusOptionsFuture = getStatusType(widget.task.taskTypeId.toString());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reportsProvider =
          context.read<TaskPageBloc>();
      final dropDownProvider =
          context.read<DropDownBloc>().state;
      final formProvider = context.read<FormSettingsBloc>().state;

      reportsProvider.descriptionController.clear();
      final imageProvider =
          context.read<ImageUploadBloc>();
      imageProvider.clearFiles();

      if (widget.task.nextFollowupDate != null &&
          widget.task.nextFollowupDate!.isNotEmpty) {
        try {
          DateTime dt = DateTime.parse(widget.task.nextFollowupDate!);
          reportsProvider.followUpDateController.text =
              DateFormat('dd MMM yyyy').format(dt);
          showFollowUpDate = true;
        } catch (e) {
          reportsProvider.followUpDateController.text =
              widget.task.nextFollowupDate!;
          showFollowUpDate = true;
        }
      }

      context.read<DropDownBloc>().add(const LoadDocumentTypesEvent());

      debugPrint(
          "DEBUG: Opening dialog for Task: ${widget.task.taskId}, Type: ${widget.task.taskTypeId}");

      // Clear previous forms to ensure fresh load and show spinner
      

      // Initial proactive fetch
      context.read<FormSettingsBloc>().add(LoadCustomerFormDataEvent(customerId: widget.task.customerId.toString(), taskTypeId: widget.task.taskTypeId.toString(), taskId: widget.task.taskId.toString()));
    });
  }

  @override
  void dispose() {
    // Clear description on close
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final reportsProvider =
            context.read<TaskPageBloc>();
        reportsProvider.clearDescription();
      }
    });
    super.dispose();
  }

  Future<List<TaskTypeStatusItem>> getStatusType(String taskTypeId) async {
    return sl<DropDownRepository>().getStatusByTaskTypeId(taskTypeId, '3');
  }

  void _refreshData() {
    final reportsProvider =
        context.read<TaskPageBloc>();
    int statusId = selectedStatus.statusId ?? 0;
    int tasktypeId = selectedStatus.taskTypeId ?? 0;
    int customerId = widget.task.customerId;
    int enquiryForId = widget.task.enquiryForId;
    reportsProvider.fetchTaskTypes(
        tasktypeId, statusId, customerId, enquiryForId, context);
  }

  @override
  Widget build(BuildContext context) {
    final reportsProvider =
        context.read<TaskPageBloc>();
    return Scaffold(
      backgroundColor: AppColors.surfaceLight, // Subtle grey background
      appBar: AppBar(
        backgroundColor: AppColors.surfaceLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => Navigator.pop(context, false),
        ),
        titleSpacing: 0,
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) {
                      return CustomerDetailsScreen(
                          customerId: widget.task.customerId.toString(),
                          report: 'false');
                    },
                  ));
                },
                child: Text(
                  widget.task.customerName,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.navy.withValues(alpha: 0.8),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.navy.withValues(alpha: 0.4),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "| ${widget.task.taskTypeName}",
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      body: FutureBuilder<List<TaskTypeStatusItem>>(
        future: statusOptionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const CommonEmptyState(message: 'Error loading status options');
          } else {
            final statusOptions = snapshot.data!;

            if (!isInitialized) {
              // Priority 1: Match by exact ID
              int? matchingIndex = statusOptions.indexWhere(
                (status) => status.statusId == widget.task.taskStatusId,
              );

              // Priority 2: Match by common names if ID fails (case-insensitive)
              if (matchingIndex == -1) {
                String currentStatusName =
                    widget.task.taskStatusName.toLowerCase();
                matchingIndex = statusOptions.indexWhere((status) {
                  String optionName = (status.statusName ?? "").toLowerCase();
                  return optionName == currentStatusName ||
                      (currentStatusName.contains("progress") &&
                          optionName.contains("progress")) ||
                      (currentStatusName.contains("complete") &&
                          optionName.contains("complete"));
                });
              }

              selectedStatus = matchingIndex != -1
                  ? statusOptions[matchingIndex]
                  : statusOptions.first;

              isInitialized = true;

              int statusId = selectedStatus.statusId ?? 0;
              int tasktypeId = selectedStatus.taskTypeId ?? 0;
              int customerId = widget.task.customerId;
              int enquiryForId = widget.task.enquiryForId;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                reportsProvider.fetchTaskTypes(
                    tasktypeId, statusId, customerId, enquiryForId, context);

                // Always ensure forms are fetched with the determined initial task type
                // The provider's internal check will still prevent redundant network calls
                final formProvider =
                    context.read<FormSettingsBloc>().state;
                context.read<FormSettingsBloc>().add(LoadCustomerFormDataEvent(customerId: customerId.toString(), taskTypeId: tasktypeId.toString(), taskId: widget.task.taskId.toString()));
              });
            }

            return Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        children: [
                          // Status Segmented Control (Wrap instead of horizontal scroll)
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: statusOptions.map((status) {
                                bool isSelected =
                                    selectedStatus.statusId == status.statusId;
                                return GestureDetector(
                                  onTap: () async {
                                    setState(() {
                                      selectedStatus = status;
                                    });

                                    int statusId = selectedStatus.statusId ?? 0;
                                    int tasktypeId =
                                        selectedStatus.taskTypeId ?? 0;
                                    int customerId = widget.task.customerId;
                                    int enquiryForId = widget.task.enquiryForId;

                                    await reportsProvider.fetchTaskTypes(
                                        tasktypeId,
                                        statusId,
                                        customerId,
                                        enquiryForId,
                                        context);

                                    debugPrint(
                                        "DEBUG: Status changed to ${status.statusName}, refreshing forms for taskTypeId: $tasktypeId");
                                    context.read<FormSettingsBloc>().add(
                                        LoadCustomerFormDataEvent(
                                            customerId: customerId.toString(),
                                            taskTypeId: tasktypeId.toString(),
                                            taskId: widget.task.taskId
                                                .toString()));
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.navy
                                              .withValues(alpha: 0.1)
                                          : AppColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.navy
                                            : AppColors.transparent,
                                      ),
                                    ),
                                    child: Text(
                                      (status.statusName ?? '').toUpperCase(),
                                      style: GoogleFonts.plusJakartaSans(
                                        color: isSelected
                                            ? AppColors.navy
                                            : AppColors.navy,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // CustomField
                          BlocBuilder<TaskPageBloc, TaskPageState>(builder: (context, child) { final reportsProvider = context.watch<TaskPageBloc>();
                              if (reportsProvider.showCustomFields.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 24),
                                  Text(
                                    'CUSTOM FIELDS',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.greyMid,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  CustomFieldSectionWidget(
                                    key:
                                        customFieldTaskStatusKey, // Make sure this GlobalKey is defined
                                    customFields:
                                        reportsProvider.showCustomFields,
                                    controllerKey:
                                        'task_status_${widget.task.taskId}', // Unique key
                                    showEditButton: false,
                                    enabled: true,
                                    showMore: false,
                                    onFieldValuesChanged: (values) {
                                      int statusId =
                                          selectedStatus.statusId ?? 0;
                                      int tasktypeId =
                                          selectedStatus.taskTypeId ?? 0;
                                      int customerId = widget.task.customerId;
                                      int enquiryForId =
                                          widget.task.enquiryForId;
                                      reportsProvider.fetchTaskTypesWithCustomFields(
                                          tasktypeId,
                                          statusId,
                                          customerId,
                                          enquiryForId,
                                          context);
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 8),

                          // --- Section: Tasks ---
                          BlocBuilder<TaskPageBloc, TaskPageState>(builder: (context, child) { final reportsProvider = context.watch<TaskPageBloc>();
                              if (reportsProvider.taskTypeModel.isNotEmpty) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionHeader('SELECT TASKS'),
                                    const SizedBox(height: 8),
                                    ...reportsProvider.taskTypeModel
                                        .map((dynamic task) {
                                      final taskTypeIdStr =
                                          (task?.taskTypeId ?? 0).toString();
                                      final deptName =
                                          (task?.departmentName ?? '')
                                              .toString();
                                      final typeName =
                                          (task?.taskTypeName ?? '').toString();
                                      bool isSelected = reportsProvider
                                          .selectedTaskTypeIds
                                          .contains(taskTypeIdStr);
                                      return _buildInteractiveCard(
                                        onTap: () => reportsProvider
                                            .toggleTaskTypeSelection(
                                                taskTypeIdStr),
                                        isSelected: isSelected,
                                        title: deptName.isNotEmpty
                                            ? '$typeName ($deptName)'
                                            : typeName,
                                      );
                                    }),
                                    const SizedBox(height: 8),
                                  ],
                                );
                              }
                              return const SizedBox();
                            },
                          ),

                          // --- Section: Schedule & Notes ---
                          _buildExpansionCard(
                            onTap: () {
                              setState(() {
                                showScheduleNotes = !showScheduleNotes;
                              });
                            },
                            isExpanded: showScheduleNotes,
                            title: 'Schedule & Notes',
                            icon: Icons.event_note_outlined,
                            children: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Next FollowUp Date'),
                                _buildInputField(
                                  controller:
                                      reportsProvider.followUpDateController,
                                  hint: 'Choose FollowUp Date',
                                  icon: Icons.calendar_today,
                                  readOnly: true,
                                  onTap: () async {
                                    DateTime? pickedDate = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime(2101),
                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                              primary: AppColors.navy,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (pickedDate != null) {
                                      reportsProvider
                                              .followUpDateController.text =
                                          DateFormat('dd MMM yyyy')
                                              .format(pickedDate);
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildFieldLabel('Add Notes'),
                                _buildInputField(
                                  controller:
                                      reportsProvider.descriptionController,
                                  hint: 'Enter detailed description...',
                                  maxLines: 4,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          BlocBuilder<FormSettingsBloc, FormSettingsState>(builder: (context, formProvider) {
                              if (formProvider.isLoading) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              }
                              final forms = formProvider.forms
                                  .where((f) =>
                                      f.id.isNotEmpty &&
                                      f.id != "0" &&
                                      f.name.isNotEmpty)
                                  .toList();

                              if (forms.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              // Deduplicate forms locally for this dialog to ensure "One button per form type"
                              // We prioritize the "Definition" (instanceId == null) so that clicking it
                              // opens a fresh form.
                              final Map<String, FormModel> uniqueForms = {};
                              for (var f in forms) {
                                if (!uniqueForms.containsKey(f.id)) {
                                  uniqueForms[f.id] = f;
                                } else {
                                  // If we already have one, prefer the definition (null instanceId)
                                  if (f.instanceId == null &&
                                      uniqueForms[f.id]!.instanceId != null) {
                                    uniqueForms[f.id] = f;
                                  }
                                }
                              }
                              final displayForms = uniqueForms.values.toList();

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionHeader('Available Forms'),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: displayForms.map((form) {
                                      return ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.navy,
                                          foregroundColor: AppColors.surfaceLight,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 10),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                        ),
                                        icon: const Icon(Icons.description,
                                            size: 16),
                                        label: Text(
                                          (form.name.isNotEmpty
                                                  ? form.name
                                                  : "Form")
                                              .toUpperCase(),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        onPressed: () {
                                          _showTestFormDialog(context, form);
                                        },
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              );
                            },
                          ),

                          // --- Section: Pending Documents ---
                          BlocBuilder<TaskPageBloc, TaskPageState>(builder: (context, child) { final reportsProvider = context.watch<TaskPageBloc>();
                              if (reportsProvider
                                  .documentTypeModel.isNotEmpty) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionHeader('PENDING DOCUMENTS'),
                                    const SizedBox(height: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: AppColors.silver),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                AppColors.ink.withValues(alpha: 0.02),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ListView.separated(
                                        shrinkWrap: true,
                                        padding: EdgeInsets.zero,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: reportsProvider
                                            .documentTypeModel.length,
                                        separatorBuilder: (context, index) =>
                                            const Divider(
                                                height: 1,
                                                indent: 16,
                                                endIndent: 16,
                                                color: AppColors.surfaceLight),
                                        itemBuilder: (context, index) {
                                          var doc = reportsProvider
                                              .documentTypeModel[index];
                                          return _buildDocumentTile(
                                            title: doc.documentTypeName,
                                            onTap: () async {
                                              final imageProvider = context.read<ImageUploadBloc>();
                                              imageProvider.clearFiles();
                                              imageProvider.setCutomerId(widget
                                                  .task.customerId
                                                  .toString());
                                              imageProvider.updateDocumentType(
                                                  doc.documentTypeId,
                                                  doc.documentTypeName);

                                              await _showPickOptions(
                                                  context, imageProvider);

                                              if (imageProvider
                                                  .fileInfoList.isNotEmpty) {
                                                await imageProvider
                                                    .uploadAllDocumentsGrouped(
                                                        context,
                                                        shouldPop: false);
                                                _refreshData();
                                              }
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                );
                              }
                              return const SizedBox();
                            },
                          ),

                          // --- Section: Mandatory Tasks ---
                          const SizedBox(height: 8),
                          BlocBuilder<TaskPageBloc, TaskPageState>(builder: (context, child) { final reportsProvider = context.watch<TaskPageBloc>();
                              if (reportsProvider.statusData.isNotEmpty) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionHeader('MANDATORY TASKS'),
                                    const SizedBox(height: 8),
                                    ...reportsProvider.statusData.map((task) {
                                      return Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceLight,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: AppColors.surfaceSubtle),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.error_outline,
                                                color: AppColors.error,
                                                size: 18),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                "${task.taskTypeName} - ${task.requiredStatuses}",
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppColors.error,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                    const SizedBox(height: 8),
                                  ],
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Floating Bottom Buttons
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.surfaceLight.withValues(alpha: 0),
                          AppColors.surfaceLight.withValues(alpha: 0.9),
                          AppColors.surfaceLight,
                        ],
                        stops: const [0.0, 0.4, 1.0],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surfaceLight,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              side: const BorderSide(color: AppColors.silver),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              elevation: 0,
                            ),
                            child: Text(
                              'Close',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                                    // Validation logic
                                    if (reportsProvider.statusData.isNotEmpty) {
                                      // Show warning (reusing existing alert logic but styled)
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text(
                                              "Required Status Incomplete"),
                                          content: const Text(
                                              "Please complete the required tasks first."),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text("OK"),
                                            ),
                                          ],
                                        ),
                                      );
                                      return;
                                    }

                                    if (reportsProvider
                                        .documentTypeModel.isNotEmpty) {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text("Unable to Save"),
                                          content: const Text(
                                              "Documents not uploaded."),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text("OK"),
                                            ),
                                          ],
                                        ),
                                      );
                                      return;
                                    }

                                    setState(() {
                                      isSaving = true;
                                    });

                                    try {
                                      bool isSuccess = await reportsProvider
                                          .changeTaskStatus(
                                              context,
                                              selectedStatus,
                                              widget.task.taskId,
                                              widget.task.locationTracking == 1
                                                  ? await reportsProvider
                                                      .getCurrentLocation()
                                                  : null);

                                      if (isSuccess) {
                                        Navigator.of(context).pop(true);
                                      } else {
                                        setState(() {
                                          isSaving = false;
                                        });
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Failed to update status')),
                                        );
                                      }
                                    } catch (e) {
                                      setState(() {
                                        isSaving = false;
                                      });
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.navy.withValues(alpha: 0.8),
                              foregroundColor: AppColors.surfaceLight,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              elevation: 2,
                              shadowColor:
                                  AppColors.navy.withValues(alpha: 0.2),
                            ),
                            child: isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: AppColors.surfaceLight, strokeWidth: 2),
                                  )
                                : Text(
                                    'Save',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  void _showTestFormDialog(BuildContext context, FormModel form) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, animation, secondaryAnimation) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomFormFillerView(
            form: form,
            taskId: widget.task.taskId,
            customerId: widget.task.customerId,
            taskTypeId: widget.task.taskTypeId.toString(),
            enquiryForId: widget.task.enquiryForId,
            formDataDetailsId: form.instanceId?.toString(),
            onSaved: () {
              // Refresh forms or parent data if needed
            },
          ),
        ),
      ),
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 2, top: 0),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.greyMid,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 2),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
    );
  }

  Widget _buildInteractiveCard({
    required VoidCallback onTap,
    required bool isSelected,
    required String title,
    String? subtitle,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected
                ? AppColors.navy.withValues(alpha: 0.4)
                : AppColors.surfaceLight,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.navy.withValues(alpha: 0.08)
                  : AppColors.ink.withValues(alpha: 0.02),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          title: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected
                  ? AppColors.navy.withValues(alpha: 0.8)
                  : AppColors.navy,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 12, color: AppColors.navy),
                )
              : null,
          trailing: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? AppColors.navy.withValues(alpha: 0.6)
                  : AppColors.transparent,
              border: Border.all(
                color: isSelected
                    ? AppColors.navy.withValues(alpha: 0.4)
                    : AppColors.surfaceSubtle,
                width: 1.2,
              ),
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 14, color: AppColors.surfaceLight)
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildExpansionCard({
    required VoidCallback onTap,
    required bool isExpanded,
    required String title,
    IconData? icon,
    Widget? children,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.fastOutSlowIn,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isExpanded
              ? AppColors.navy.withValues(alpha: 0.4)
              : AppColors.surfaceLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isExpanded
                ? AppColors.navy.withValues(alpha: 0.06)
                : AppColors.ink.withValues(alpha: 0.01),
            blurRadius: isExpanded ? 10 : 4,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon,
                        size: 20,
                        color: isExpanded
                            ? AppColors.navy.withValues(alpha: 0.8)
                            : AppColors.navy),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isExpanded
                            ? AppColors.navy.withValues(alpha: 0.8)
                            : AppColors.navy,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: isExpanded
                          ? AppColors.navy.withValues(alpha: 0.8)
                          : AppColors.navy,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            curve: Curves.fastOutSlowIn,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding:
                        const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                    child: children,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    bool readOnly = false,
    VoidCallback? onTap,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight, // Faint grey background for inputs
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
        enableInteractiveSelection: false,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          color: AppColors.navy,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: InputBorder.none,
          hintText: hint,
          hintStyle: GoogleFonts.plusJakartaSans(
            color: AppColors.greyMid,
            fontSize: 13,
          ),
          suffixIcon: icon != null
              ? Icon(icon, size: 18, color: AppColors.greyMid)
              : null,
        ),
      ),
    );
  }

  Future<void> _showPickOptions(
      BuildContext context, ImageUploadBloc provider) async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.navy),
              title: const Text('Take Photo'),
              onTap: () async {
                await provider.addPhotoMobile(allowCamera: true);
                if (context.mounted) Navigator.pop(context);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: AppColors.navy),
              title: const Text('Pick from Gallery'),
              onTap: () async {
                await provider.addPhotoMobile(allowCamera: false);
                if (context.mounted) Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.description, color: AppColors.navy),
              title: const Text('Upload Document (PDF/Image)'),
              onTap: () async {
                await provider.addFileMobile();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentTile({
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(Icons.upload_rounded,
            size: 16, color: AppColors.navy.withValues(alpha: 0.8)),
      ),
    );
  }
}

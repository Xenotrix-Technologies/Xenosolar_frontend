import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/chat_launcher.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_check_in_helper.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_history_dialog.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/new_drawer_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_action_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class LeadCard extends ConsumerStatefulWidget {
  final SearchLeadModel lead;
  final bool isExpanded;
  final bool isLead;
  final VoidCallback onTap;
  final VoidCallback? onSaved;

  const LeadCard({
    super.key,
    required this.lead,
    required this.isLead,
    required this.isExpanded,
    required this.onTap,
    this.onSaved,
  });

  @override
  ConsumerState<LeadCard> createState() => _LeadCardState();
}

class _LeadCardState extends ConsumerState<LeadCard> {
  bool _isNoteClicked = false;

  @override
  void didUpdateWidget(covariant LeadCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isExpanded && oldWidget.isExpanded) {
      if (mounted) {
        setState(() {
          _isNoteClicked = false;
        });
      }
    } else if (widget.isExpanded && !oldWidget.isExpanded) {
      _initializeNoteData();
    }
  }

  void _initializeNoteData() {
    final dropDownState =
        context.read<DropDownBloc>().state;
    final form = ref.read(leadFormProvider);
    final settingsState =
        context.read<SettingsBloc>().state;
    try {
      form.selectedStatusId =
          int.parse(widget.lead.statusId.toString());
      form.statusController.text = widget.lead.statusName;
      form.selectedUserId =
          int.parse(widget.lead.toUserId.toString());
      form.searchUserController.text = widget.lead.toUserName;
      form.branchController.text = widget.lead.branchName;
      form.selectedBranchId = widget.lead.branchId;
      form.departmentController.text = widget.lead.departmentName;
      form.selectedDepartmentId =
          int.tryParse(widget.lead.departmentId.toString()) ?? 0;
      form.nextFollowUpDateController.text =
          widget.lead.nextFollowUpDate.isNotEmpty
              ? _formatDateSafely(widget.lead.nextFollowUpDate)
              : '';
      form.messageController.clear();
      context.read<DropDownBloc>().add(FilterStaffByBranchDeptEvent(
        branchId: widget.lead.branchId,
        departmentId: int.tryParse(widget.lead.departmentId.toString()) ?? 0,
      ));
    } catch (e) {}
  }

  @override
  void initState() {
    super.initState();
    if (widget.isExpanded) {
      _initializeNoteData();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeadCheckInBloc>().add(InitLeadCheckInStatusEvent(widget.lead.customerId));
    });
  }

  void _showConvertDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Convert'),
          content: const Text('Are you sure you want to convert this lead?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final form =
                    ref.read(leadFormProvider);
                context.read<LeadsBloc>().add(ConvertLeadEvent({'Customer_Id': widget.lead.customerId}, widget.lead.customerId.toString()));
              },
              child: const Text(
                'Convert',
                style: TextStyle(color: AppColors.success),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.read(leadFormProvider);
    final permState = context.watch<PermissionBloc>().state;
    final menuIsViewMap = permState.menuIsViewMap;
    final menuIsSaveMap = permState.menuIsSaveMap;
    final menuIsEditMap = permState.menuIsEditMap;

    Color getAvatarColor(String name) {
      final colors = [
        AppColors.navy.withValues(alpha: .75),
        AppColors.violet.withValues(alpha: .75),
        AppColors.warning.withValues(alpha: .75),
        AppColors.success.withValues(alpha: .75),
        AppColors.error.withValues(alpha: .75),
        AppColors.navy.withValues(alpha: .75),
        AppColors.success.withValues(alpha: .75),
        AppColors.warning.withValues(alpha: .75),
        AppColors.navy.withValues(alpha: .75),
        AppColors.slate.withValues(alpha: .75),
      ];
      final nameHash = name.hashCode.abs();
      return colors[nameHash % colors.length];
    }

    return Column(
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width,
          color: AppColors.whiteColor,
          child: Column(
            children: [
              // Header Section
              GestureDetector(
                onTap: widget.onTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: getAvatarColor(widget.lead.customerName)
                                .withValues(alpha: .4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: widget.lead.customerName,
                                            style: GoogleFonts.plusJakartaSans(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textBlack),
                                          ),
                                          if (widget.lead.displayAddress
                                              .isNotEmpty) ...[
                                            TextSpan(
                                              text:
                                                  ' , ${widget.lead.displayAddress}',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color:
                                                          AppColors.textGrey3),
                                            ),
                                          ]
                                        ],
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'ID ${widget.lead.customerId}',
                                    style: TextStyle(
                                      color: AppColors.textGrey3,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.parseColor(
                                              widget.lead.colorCode)
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      widget.lead.statusName.toUpperCase(),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.parseColor(
                                            widget.lead.colorCode),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (widget.lead.createdByName.isNotEmpty)
                                    Text(
                                      'By ${widget.lead.createdByName}',
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textGrey3),
                                    ),
                                  if (widget.lead.createdByName.isNotEmpty &&
                                      widget.lead.toUserName.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4.0),
                                      child: Text('|',
                                          style: TextStyle(
                                              color: AppColors.textGrey3,
                                              fontSize: 12)),
                                    ),
                                  if (widget.lead.toUserName.isNotEmpty)
                                    Flexible(
                                      child: Text(
                                        'To ${widget.lead.toUserName}',
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textGrey3),
                                      ),
                                    ),
                                ],
                              ),
                              if (widget.lead.remark.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  widget.lead.remark,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGrey4),
                                ),
                              ],
                              if (menuIsViewMap[142] == 1)
                                Text(
                                  'Location : ${widget.lead.locationName ?? ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGrey4),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              widget.lead.nextFollowUpDate.toFormattedDate(),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: widget.lead.lateFollowUp == 0
                                    ? AppColors.statusGreen
                                    : AppColors.btnRed,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Icon(
                              widget.isExpanded
                                  ? Icons.keyboard_arrow_up_outlined
                                  : Icons.keyboard_arrow_down_outlined,
                              color: AppColors.textGrey3,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Expanded Content
              if (widget.isExpanded)
                Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8, bottom: 16),
                  child: Column(
                    children: [
                      // Follow-up section (Always visible when expanded)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          BlocBuilder<DropDownBloc, DropDownState>(
                            builder: (context, dropDownState) {
                              final settingsState = context.watch<SettingsBloc>().state;
                              return Column(
                                children: [
                                  // Status Selection Chips
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: dropDownState.followUpData
                                          .map((status) {
                                        final isSelected =
                                            form.selectedStatusId ==
                                                status.statusId;
                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              form.selectedStatusId =
                                                  status.statusId ?? 0;
                                              context.read<LeadsBloc>().add(
                                                  LoadLeadCustomFieldsByStatusEvent(
                                                      leadId: form.customerId,
                                                      statusId:
                                                          status.statusId ?? 0));
                                              form
                                                      .statusController.text =
                                                  status.statusName ?? '';
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? AppColors.bluebutton
                                                      .withValues(alpha: 0.1)
                                                  : AppColors.surfaceSubtle,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                  color: isSelected
                                                      ? AppColors.bluebutton
                                                      : AppColors.transparent),
                                            ),
                                            child: Text(
                                              status.statusName
                                                      ?.toUpperCase() ??
                                                  '',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 11,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: isSelected
                                                    ? AppColors.bluebutton
                                                    : AppColors.greyMid,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  CustomTextField(
                                    readOnly: true,
                                    controller: form
                                        .nextFollowUpDateController,
                                    hintText: 'Next Follow-up Date*',
                                    onTap: () async {
                                      final date = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime(2100));
                                      if (date != null) {
                                        form.nextFollowUpDateController
                                                .text =
                                            DateFormat('yyyy-MM-dd')
                                                .format(date);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  CustomTextField(
                                    controller: form.messageController,
                                    hintText: 'Remarks',
                                    maxLines: 3,
                                  ),

                                  if (_isNoteClicked) ...[
                                    const SizedBox(height: 8),
                                    // Branch Selection Chips
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text('Branch*',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700)),
                                            const SizedBox(width: 8),
                                            const Expanded(
                                                child: Divider(
                                                    thickness: 1,
                                                    color: AppColors.silver)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: settingsState.branches
                                              .map((branch) {
                                            final isSelected = form
                                                    .selectedBranchId ==
                                                branch.branchId;
                                            return GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  form.selectedBranchId =
                                                      branch.branchId;
                                                  form.branchController
                                                          .text =
                                                      branch.branchName ?? '';
                                                  form.selectedDepartmentId =
                                                      0;
                                                  form
                                                      .departmentController
                                                      .clear();
                                                  form.selectedUserId = 0;
                                                  form
                                                      .searchUserController
                                                      .clear();
                                                  context
                                                      .read<DropDownBloc>()
                                                      .add(
                                                          FilterStaffByBranchDeptEvent(
                                                        branchId: branch.branchId,
                                                        departmentId: null,
                                                      ));
                                                });
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.bluebutton
                                                          .withValues(alpha: 0.1)
                                                      : AppColors.surfaceSubtle,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  border: Border.all(
                                                      color: isSelected
                                                          ? AppColors.bluebutton
                                                          : AppColors.transparent),
                                                ),
                                                child: Text(
                                                  branch.branchName
                                                          ?.toUpperCase() ??
                                                      '',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 11,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                    color: isSelected
                                                        ? AppColors.bluebutton
                                                        : AppColors.ink,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Department Selection Chips
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text('Department',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                            const SizedBox(width: 8),
                                            const Expanded(
                                                child: Divider(
                                                    thickness: 1,
                                                    color: AppColors.silver)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: settingsState
                                              .departments
                                              .map((dept) {
                                            final isSelected = form
                                                    .selectedDepartmentId ==
                                                dept.departmentId;
                                            return GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  form.selectedDepartmentId =
                                                      dept.departmentId;
                                                  form
                                                          .departmentController
                                                          .text =
                                                      dept.departmentName ?? '';
                                                  form.selectedUserId = 0;
                                                  form
                                                      .searchUserController
                                                      .clear();
                                                  context
                                                      .read<DropDownBloc>()
                                                      .add(
                                                          FilterStaffByBranchDeptEvent(
                                                        branchId: form
                                                            .selectedBranchId,
                                                        departmentId:
                                                            dept.departmentId,
                                                      ));
                                                });
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.bluebutton
                                                          .withValues(alpha: 0.1)
                                                      : AppColors.surfaceSubtle,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  border: Border.all(
                                                      color: isSelected
                                                          ? AppColors.bluebutton
                                                          : AppColors.transparent),
                                                ),
                                                child: Text(
                                                  dept.departmentName
                                                      .toUpperCase(),
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 11,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                    color: isSelected
                                                        ? AppColors.bluebutton
                                                        : AppColors.ink,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Staff Selection Chips
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text('Assigned Staff*',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                            const SizedBox(width: 8),
                                            const Expanded(
                                                child: Divider(
                                                    thickness: 1,
                                                    color: AppColors.silver)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: (() {
                                            final staffList =
                                                List<UserDetailItem>.from(
                                                    dropDownState
                                                        .filteredStaffData);
                                            final selectedId = dropDownState
                                                    .selectedUserId ??
                                                0;
                                            if (selectedId != 0 &&
                                                form
                                                    .searchUserController
                                                    .text
                                                    .isNotEmpty) {
                                              if (!staffList.any((u) =>
                                                  u.userDetailsId ==
                                                  selectedId)) {
                                                staffList.insert(
                                                    0,
                                                    UserDetailItem(
                                                        userDetailsId:
                                                            selectedId,
                                                        userDetailsName:
                                                            form
                                                                .searchUserController
                                                                .text));
                                              }
                                            }
                                            return staffList;
                                          })()
                                              .map((user) {
                                            final isSelected = dropDownState
                                                    .selectedUserId ==
                                                user.userDetailsId;
                                            return GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  form.selectedUserId =
                                                      user.userDetailsId;
                                                  form
                                                          .searchUserController
                                                          .text =
                                                      user.userDetailsName;
                                                });
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.bluebutton
                                                          .withValues(alpha: 0.1)
                                                      : AppColors.surfaceSubtle,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  border: Border.all(
                                                      color: isSelected
                                                          ? AppColors.bluebutton
                                                          : AppColors.transparent),
                                                ),
                                                child: Text(
                                                  user.userDetailsName
                                                          .toUpperCase() ??
                                                      '',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 11,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                    color: isSelected
                                                        ? AppColors.bluebutton
                                                        : AppColors.ink,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      SizedBox(
                                        width: 90,
                                        height: 32,
                                        child: ElevatedButton(
                                          onPressed: () async {
                                            final selectedUser =
                                                dropDownState
                                                    .filteredStaffData
                                                    .firstWhere(
                                              (u) =>
                                                  u.userDetailsId ==
                                                  dropDownState
                                                      .selectedUserId,
                                              orElse: () => UserDetailItem(
                                                  userDetailsId: 0,
                                                  userDetailsName: ''),
                                            );
                                            final storage = sl<StorageService>();
                                            final loginUserId = int.tryParse(storage.userId) ?? 0;
                                            final loginUserName = storage.userName;
                                            final nextDate = form.nextFollowUpDateController.text;
                                            context.read<LeadsBloc>().add(SaveFollowUpEvent({
                                              "FollowUp": {
                                                "Status_Id": form.selectedStatusId ?? 0,
                                                "Status_Name": form.statusController.text,
                                                "Next_FollowUp_date": nextDate,
                                                "By_User_Id": loginUserId,
                                                "By_User_Name": loginUserName,
                                                "To_User_Id": form.selectedUserId ?? 0,
                                                "To_User_Name": selectedUser.userDetailsName,
                                                "Branch_Id": form.selectedBranchId ?? 0,
                                                "Branch_Name": form.branchController.text,
                                                "Department_Id": form.selectedDepartmentId,
                                                "Department_Name": form.departmentController.text,
                                                "Remark": form.messageController.text,
                                                "Audio_Files": [],
                                              },
                                              "Customer_Id": int.parse(widget.lead.customerId.toString()),
                                              "FollowUp_Flag": nextDate.isNotEmpty ? 1 : 0,
                                            }));
                                            widget.onSaved?.call();
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.bluebutton,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4)),
                                          ),
                                          child: Text('Save',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      color: AppColors.surfaceLight,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Action Buttons Row 1
                      Row(
                        children: [
                          if (menuIsViewMap[90] == 1)
                            _buildActionButton(
                              onTap: () => setState(
                                  () => _isNoteClicked = !_isNoteClicked),
                              icon: Icons.note,
                              text: 'Note',
                              color: AppColors.error,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsViewMap[91] == 1)
                            _buildActionButton(
                              onTap: () async {
                                // final url = 'https://wa.me/91${widget.lead.contactNumber}';
                                // if (await canLaunchUrl(Uri.parse(url))) await launchUrl(Uri.parse(url));
                                String phone = widget.lead.contactNumber;

                                if (phone.isEmpty) {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );

                                  try {
                                    final leadDetails = await sl<LeadsRepository>()
                                        .fetchLeadDetails(
                                            widget.lead.customerId.toString());
                                    if (leadDetails != null) {
                                      phone = leadDetails.contactNumber;
                                    }
                                  } catch (e) {
                                    print("Error fetching fallback phone: $e");
                                  } finally {
                                    if (context.mounted) {
                                      Navigator.pop(context);
                                    }
                                  }
                                }
                                if (phone.isNotEmpty) {
                                  ChatLauncher.handleChat(context, phone);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Mobile number not found for this customer')),
                                  );
                                }
                              },
                              icon: FontAwesomeIcons.whatsapp,
                              text: 'Chat',
                              color: AppColors.textGreen,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsViewMap[95] == 1)
                            _buildActionButton(
                              onTap: () => context.push('${RouteNames.customerDetailMobile}${widget.lead.customerId}/${widget.isLead}'),
                              icon: Icons.visibility_outlined,
                              text: 'View',
                              color: AppColors.appViolet,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsViewMap[92] == 1)
                            _buildActionButton(
                              onTap: () async {
                                final url = 'tel:${widget.lead.contactNumber}';
                                if (await canLaunchUrl(Uri.parse(url))) {
                                  await launchUrl(Uri.parse(url));
                                }
                              },
                              icon: Icons.call,
                              text: 'Call',
                              color: AppColors.bluebutton,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsViewMap[93] == 1)
                            Expanded(
                              child: BlocBuilder<LeadCheckInBloc, LeadCheckInState>(
                                builder: (context, checkInState) {
                                  final isCheckedIn = checkInState.isCheckedIn;
                                  return CustomActionButton(
                                    onTap: () {
                                      performLeadCheckIn(
                                        context: context,
                                        customerId: widget.lead.customerId,
                                        isCheckIn: !isCheckedIn,
                                        leadName: widget.lead.customerName,
                                      );
                                    },
                                    icon: isCheckedIn
                                        ? Icons.location_off_outlined
                                        : Icons.location_on_outlined,
                                    text: 'In/Out',
                                    imageColor:
                                        isCheckedIn ? AppColors.error : AppColors.success,
                                    height: 38,
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Action Buttons Row 2
                      Row(
                        children: [
                          if (menuIsSaveMap[13] == 1)
                            _buildActionButton(
                              onTap: () {
                                context.read<CustomerDetailsBloc>().add(
                                    SetCustomerDetailsIdEvent(widget.lead.customerId));
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const UnmigratedFeaturePage(
                                          title: 'Add Task'),
                                    ));
                              },
                              icon: Icons.task,
                              text: 'Task',
                              color: AppColors.warning,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsSaveMap[19] == 1)
                            _buildActionButton(
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const UnmigratedFeaturePage(
                                        title: 'Add Document'),
                                  )),
                              icon: Icons.upload_file,
                              text: 'Docs',
                              color: AppColors.appViolet,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsEditMap[3] == 1)
                            _buildActionButton(
                              onTap: () async {
                                showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => const Center(
                                        child: CircularProgressIndicator()));
                                final leadDetails = await sl<LeadsRepository>()
                                    .fetchLeadDetails(
                                        widget.lead.customerId.toString());
                                if (!context.mounted) return;
                                final form = ref.read(leadFormProvider);
                                form.customerId = int.tryParse(
                                        widget.lead.customerId.toString()) ??
                                    0;
                                if (leadDetails != null) {
                                  form.enquirySourceController.text =
                                      leadDetails.enquirySourceName.toString();
                                  form.selectedEnquirySourceId =
                                      leadDetails.enquirySourceId;
                                }
                                context.read<LeadsBloc>().add(const LoadLeadDropdownsEvent());
                                Navigator.pop(context);
                                showDialog(
                                    context: context,
                                    builder: (_) => const NewLeadDrawerWidget(
                                        isEdit: true));
                              },
                              icon: Icons.edit_outlined,
                              text: 'Edit',
                              color: AppColors.secondaryBlue,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsSaveMap[16] == 1)
                            _buildActionButton(
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (c) => const UnmigratedFeaturePage(
                                      title: 'Add Quotation',
                                    ),
                                  )),
                              icon: Icons.request_quote_outlined,
                              text: 'Quote',
                              color: AppColors.bluebutton,
                            ),
                          const SizedBox(width: 4),
                          if (menuIsViewMap[94] == 1)
                            _buildActionButton(
                              onTap: _showConvertDialog,
                              icon: Icons.change_circle_outlined,
                              text: 'Convert',
                              color: AppColors.success,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Action Buttons Row 3
                      Row(
                        children: [
                          _buildActionButton(
                            onTap: () {
                              LeadHistoryDialog.show(
                                context,
                                customerId: widget.lead.customerId.toString(),
                                customerName: widget.lead.customerName,
                              );
                            },
                            icon: Icons.history_rounded,
                            text: 'History',
                            color: AppColors.slate,
                          ),
                          const SizedBox(width: 4),
                          const Expanded(child: SizedBox()),
                          const SizedBox(width: 4),
                          const Expanded(child: SizedBox()),
                          const SizedBox(width: 4),
                          const Expanded(child: SizedBox()),
                          const SizedBox(width: 4),
                          const Expanded(child: SizedBox()),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (widget.isExpanded) const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildActionButton(
      {required VoidCallback onTap,
      required dynamic icon,
      required String text,
      required Color color}) {
    return Expanded(
      child: CustomActionButton(
        onTap: onTap,
        icon: icon,
        text: text,
        imageColor: color,
        height: 38,
      ),
    );
  }

  String _formatDateSafely(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (e) {
      return '';
    }
  }
}

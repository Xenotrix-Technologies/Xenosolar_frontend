import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_state.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/amc_notification_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/custom_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/customer_outstanding_summary_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/dashboard_count_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/lead_overview_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/payment_reminder_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/task_overview_tab.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/work_overview_tab.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/add_attendance.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/side_drawer_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_app_bar_mobile.dart';

class DashBoardPage extends StatefulWidget {
  const DashBoardPage({super.key});

  @override
  State<DashBoardPage> createState() => _DashBoardPageState();
}

class _DashBoardPageState extends State<DashBoardPage> {
  int userId = 0;
  String userName = "";
  String userType = "";
  bool _isCompletedToday = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final dropDownBloc = context.read<DropDownBloc>();
      final settingsBloc = context.read<SettingsBloc>();
      final dashboardBloc = context.read<DashboardBloc>();
      final menuIsViewMap =
          context.read<PermissionBloc>().state.menuIsViewMap;

      dropDownBloc.add(const LoadUserDetailsEvent());
      dropDownBloc.add(const LoadFollowUpStatusEvent('1'));
      settingsBloc.add(const LoadBranchesSettingsEvent());
      settingsBloc.add(const LoadDepartmentsSettingsEvent());

      final storage = sl<StorageService>();
      userId = int.tryParse(storage.userId.isNotEmpty ? storage.userId : "0") ?? 0;
      userName = storage.userName;
      userType = storage.userType;

      if (userType != "1") {
        dashboardBloc.add(SetUserFilterStatusEvent(userId));
      } else {
        dashboardBloc.add(const ClearDashboardFlagsEvent());
      }

      final allowedTabs = <int>[
        if ((menuIsViewMap[84] ?? 1).toString() != '0') 6,
        if ((menuIsViewMap[49] ?? 1).toString() != '0') 0,
        if ((menuIsViewMap[50] ?? 1).toString() != '0') 1,
        if ((menuIsViewMap[76] ?? 1).toString() != '0') 4,
        if ((menuIsViewMap[77] ?? 1).toString() != '0') 5,
        if ((menuIsViewMap[51] ?? 1).toString() != '0') 2,
        if ((menuIsViewMap[52] ?? 1).toString() != '0') 3,
        if ((menuIsViewMap[152] ?? 1).toString() != '0') 7,
      ];

      if (allowedTabs.isNotEmpty) {
        if (!mounted) return;
        final safeIndex =
            dashboardBloc.state.tabIndex.clamp(0, allowedTabs.length - 1);
        final activeTab = allowedTabs[safeIndex];
        dashboardBloc.add(LoadDashboardTabEvent(activeTab));
      }

      if (userId != 0) {
        _isCompletedToday =
            storage.getBool('is_completed_today_$userId') ?? false;
      }

      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashState = context.watch<DashboardBloc>().state;
    final menuIsViewMap =
        context.watch<PermissionBloc>().state.menuIsViewMap;

    final allowedTabs = <int>[
      if ((menuIsViewMap[84] ?? 1).toString() != '0') 6,
      if ((menuIsViewMap[49] ?? 1).toString() != '0') 0,
      if ((menuIsViewMap[50] ?? 1).toString() != '0') 1,
      if ((menuIsViewMap[76] ?? 1).toString() != '0') 4,
      if ((menuIsViewMap[77] ?? 1).toString() != '0') 5,
      if ((menuIsViewMap[51] ?? 1).toString() != '0') 2,
      if ((menuIsViewMap[52] ?? 1).toString() != '0') 3,
      if ((menuIsViewMap[152] ?? 1).toString() != '0') 7,
    ];

    final int activeTab = allowedTabs.isNotEmpty
        ? allowedTabs[dashState.tabIndex.clamp(0, allowedTabs.length - 1)]
        : 6;

    Widget dateFilterBtn = Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () => onClickTopButton(context, activeTab),
        borderRadius: BorderRadius.circular(4),
        child: Ink(
          height: AppStyles.isWebScreen(context) ? 38 : 34,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 10),
              const Icon(Icons.calendar_today_rounded,
                  size: 13, color: AppColors.secondaryBlue),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  dashState.fromDate == null && dashState.toDate == null
                      ? 'All Dates'
                      : '${dashState.formattedFromDate} - ${dashState.formattedToDate}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondaryBlue,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Widget staffFilterBtn = Material(
      color: AppColors.transparent,
      child: Ink(
        height: AppStyles.isWebScreen(context) ? 38 : 34,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
        ),
        child: _buildAssignedStaffFilter(dashState, activeTab),
      ),
    );

    Widget attendanceBtn = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 140),
      child: Builder(
        builder: (context) {
          if (menuIsViewMap[26].toString() != '1') {
            return const SizedBox.shrink();
          }

          final isWeb = AppStyles.isWebScreen(context);
          final btnHeight = isWeb ? 38.0 : 74.0;

          if (_isCompletedToday) {
            return Container(
              height: btnHeight,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: isWeb
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.success, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Done',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.success, size: 18),
                        const SizedBox(height: 2),
                        Text(
                          'Done',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
            );
          }

          return Container(
            height: btnHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                colors: [
                  AppColors.secondaryBlue,
                  AppColors.secondaryBlue.withValues(alpha: 0.85),
                ],
              ),
            ),
            child: ElevatedButton(
              onPressed: () {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return const AddAttendanceWidget(
                        editId: '0', isEdit: false, user: '', userId: 0);
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.transparent,
                foregroundColor: AppColors.surfaceLight,
                shadowColor: AppColors.transparent,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: isWeb ? 16 : 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
              child: isWeb
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fingerprint_rounded, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Attendance',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fingerprint_rounded, size: 20),
                        const SizedBox(height: 2),
                        Text(
                          'Attendance',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );

    return Scaffold(
      drawer: AppStyles.isWebScreen(context) ? null : const SidebarDrawer(),
      appBar: !AppStyles.isWebScreen(context)
          ? CustomAppBar(
              title: 'Dashboard',
              showSearch: false,
              showFilterIcon: false,
              showSort: false,
              onSearch: (String query) {},
            )
          : null,
      backgroundColor: AppColors.scaffoldColor,
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<DashboardBloc>().add(const RefreshDashboardEvent());
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.only(
                  top: 4, left: 16, right: 16, bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: AppStyles.isWebScreen(context)
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          flex: 4,
                          child: CustomTab(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(flex: 2, child: dateFilterBtn),
                        const SizedBox(width: 12),
                        Expanded(flex: 2, child: staffFilterBtn),
                        const SizedBox(width: 12),
                        attendanceBtn,
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomTab(),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  dateFilterBtn,
                                  const SizedBox(height: 6),
                                  staffFilterBtn,
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            attendanceBtn,
                          ],
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Builder(builder: (context) {
                if (allowedTabs.isEmpty) {
                  return const SizedBox.shrink();
                }
                final safeIndex =
                    dashState.tabIndex.clamp(0, allowedTabs.length - 1);
                final currentActiveTab = allowedTabs[safeIndex];

                switch (currentActiveTab) {
                  case 6:
                    return AnimatedAlign(
                      duration: const Duration(milliseconds: 600),
                      alignment: safeIndex == allowedTabs.indexOf(6)
                          ? const Alignment(0, 0)
                          : const Alignment(-100, 0),
                      child: const DashboardCountTab(),
                    );
                  case 0:
                    return AnimatedAlign(
                      duration: const Duration(milliseconds: 600),
                      alignment: safeIndex == allowedTabs.indexOf(0)
                          ? const Alignment(0, 0)
                          : const Alignment(-100, 0),
                      child: LeadsOverViewTab(
                        taskAllocationData: dashState.taskAllocationSummaryData,
                        followUpLeadData: dashState.followUpSummaryData,
                        leadConversionData: dashState.conversionData,
                        countLeadData: dashState.conversionCountData,
                        pieData: dashState.leadProgressReport,
                      ),
                    );
                  case 1:
                    return AnimatedAlign(
                      duration: const Duration(milliseconds: 600),
                      alignment: safeIndex == 1
                          ? const Alignment(0, 0)
                          : const Alignment(0, -100),
                      child: WorkOverViewTab(
                        taskData: dashState.taskAllocationSummaryData,
                        data: dashState.conversionData,
                        countLeadData: dashState.conversionCountData,
                      ),
                    );
                  case 4:
                    return const AnimatedAlign(
                      duration: Duration(milliseconds: 600),
                      alignment: Alignment(0, 0),
                      child: AmcNotificationTab(),
                    );
                  case 5:
                    return const AnimatedAlign(
                      duration: Duration(milliseconds: 600),
                      alignment: Alignment(0, 0),
                      child: PaymentReminderTab(),
                    );
                  case 2:
                    return const AnimatedAlign(
                      duration: Duration(milliseconds: 600),
                      alignment: Alignment(0, 0),
                      child: TaskOverviewTab(),
                    );
                  case 3:
                    return const AnimatedAlign(
                      duration: Duration(milliseconds: 600),
                      alignment: Alignment(0, 0),
                      child: UnmigratedFeaturePage(title: 'Task Summary'),
                    );
                  case 7:
                    return const AnimatedAlign(
                      duration: Duration(milliseconds: 600),
                      alignment: Alignment(0, 0),
                      child: CustomerOutstandingSummaryTab(),
                    );
                }
                return const SizedBox.shrink();
              }),
            ),
          ],
        ),
      ),
    );
  }

  void onClickTopButton(BuildContext context, int activeTab) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => BlocBuilder<DashboardBloc, DashboardState>(
        builder: (contextx, dashState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            contentPadding: const EdgeInsets.all(10),
            content: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Center(
                      child: Text(
                        'Choose Date',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List<Widget>.generate(dateButtonTitles.length,
                          (index) {
                        String title = dateButtonTitles[index];
                        return ActionChip(
                          onPressed: () {
                            final bloc = context.read<DashboardBloc>();
                            bloc.add(SetDateFilterTitleEvent(title));
                            bloc.add(SelectDateFilterOptionEvent(index));
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              dashState.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : AppColors.surfaceLight,
                          labelStyle: TextStyle(
                            color: dashState.selectedDateFilterIndex == index
                                ? AppColors.surfaceLight
                                : AppColors.ink,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate:
                                    dashState.fromDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (pickedDate != null && context.mounted) {
                                context
                                    .read<DashboardBloc>()
                                    .add(SetFromDateEvent(pickedDate));
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: dashState.fromDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                      .format(dashState.fromDate!)
                                  : 'From Date',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: dashState.toDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (pickedDate != null && context.mounted) {
                                context
                                    .read<DashboardBloc>()
                                    .add(SetToDateEvent(pickedDate));
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: dashState.toDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                      .format(dashState.toDate!)
                                  : 'To Date',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context
                              .read<DashboardBloc>()
                              .add(LoadDashboardTabEvent(activeTab));
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.surfaceLight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Apply'),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          final bloc = context.read<DashboardBloc>();
                          bloc.add(const SelectDateFilterOptionEvent(null));
                          bloc.add(LoadDashboardTabEvent(activeTab));
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.textRed.withValues(alpha: 0.1),
                          foregroundColor: AppColors.textRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Clear'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<String> dateButtonTitles = [
    'Today',
    'Tomorrow',
  ];

  Widget _buildAssignedStaffFilter(DashboardState dashState, int activeTab) {
    return BlocBuilder<DropDownBloc, DropDownState>(
      builder: (context, dropDownState) {
        bool isAdmin = userType == "1" || userType == "0";
        int dropdownValue;
        List<DropdownMenuItem<int>> dropdownItems;

        if (isAdmin) {
          dropdownItems = [
                DropdownMenuItem<int>(
                  value: 0,
                  child: Text(
                    'All Staff',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryBlue,
                    ),
                  ),
                ),
              ] +
              dropDownState.searchUserDetails
                  .map((user) => DropdownMenuItem<int>(
                        value: user.userDetailsId,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: Text(
                            user.userDetailsName,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondaryBlue,
                            ),
                          ),
                        ),
                      ))
                  .toList();
          dropdownValue = dashState.selectedUser;
        } else {
          dropdownItems = [
            DropdownMenuItem<int>(
              value: userId,
              child: Text(
                userName.isNotEmpty ? userName : 'Current User',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryBlue,
                ),
              ),
            ),
          ];
          dropdownValue = userId;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: dropdownItems.any((item) => item.value == dropdownValue)
                  ? dropdownValue
                  : 0,
              isDense: true,
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  size: 14, color: AppColors.secondaryBlue.withValues(alpha: 0.5)),
              items: dropdownItems,
              selectedItemBuilder: (BuildContext context) {
                return dropdownItems.map<Widget>((DropdownMenuItem<int> item) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Icon(Icons.person_search_rounded,
                          size: 13, color: AppColors.secondaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: item.child,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryBlue,
              ),
              onChanged: isAdmin
                  ? (int? newValue) {
                      if (newValue != null) {
                        final bloc = context.read<DashboardBloc>();
                        bloc.add(SetUserFilterStatusEvent(newValue));
                        bloc.add(LoadDashboardTabEvent(activeTab));
                      }
                    }
                  : null,
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/notifications/notification_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/socket_service.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_details_page.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_page.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/pages/dashboard_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/expense_management.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/inventory_page.dart';
import 'package:xeno_crm_flutter/presentation/leads/pages/lead_page.dart';
import 'package:xeno_crm_flutter/presentation/leads/pages/lead_search_page.dart';
import 'package:xeno_crm_flutter/presentation/notifications/pages/notifications_page.dart';
import 'package:xeno_crm_flutter/presentation/process_flow/pages/process_flow_page.dart';
import 'package:xeno_crm_flutter/presentation/reports/pages/report_catalog.dart';
import 'package:xeno_crm_flutter/presentation/settings/pages/settings_page.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/side_bar_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/sidebar_option.dart';
import 'package:xeno_crm_flutter/presentation/tasks/pages/task_page.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';

class HomePage extends ConsumerStatefulWidget {
  static String route = RouteNames.home;
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Future<String> getUserName() async {
    final name = sl<StorageService>().userName;
    return name.isNotEmpty ? name : "Admin";
  }

  PackageInfo? packageInfo;
  String logo = '';

  @override
  void initState() {
    super.initState();
    initDevicePlugin();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await sl<SocketService>().initSocket();

      final userId = sl<StorageService>().userId.isNotEmpty
          ? sl<StorageService>().userId
          : "0";
      if (!mounted) return;
      context.read<PermissionBloc>().add(LoadMenuPermissionsEvent(userId));
      context.read<SettingsFormBloc>().getMenuPermissionData(userId, context);
      context.read<AuthBloc>().add(const LoadCompanyBrandingEvent());
    });
  }

  Future<void> initDevicePlugin() async {
    await PackageInfo.fromPlatform().then((value) {
      if (mounted) {
        setState(() {
          packageInfo = value;
        });
      }
    });
  }

  String _resolveDisplayLogo(String logo) {
    if (logo.isNotEmpty) {
      if (logo.startsWith('http')) {
        return logo;
      } else {
        return '${ApiConfig.imgBaseUrl}$logo';
      }
    }
    return AppStyles.logo();
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await sl<StorageService>()
                    .clearPreservingAttendanceAndBranding();

                if (context.mounted) {
                  context.read<AuthBloc>().add(const LogoutRequestedEvent());
                  context.go(RouteNames.login);
                }
              },
              child: const Text(
                'Confirm',
                style:
                    TextStyle(color: AppColors.error, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sidebarState = ref.watch(sidebarProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final permissionState = context.watch<PermissionBloc>().state;
    final authState = context.watch<AuthBloc>().state;
    final menuIsViewMap = permissionState.menuIsViewMap;
    final String logo = _resolveDisplayLogo(authState.branding.logo);

    final List<SidebarOption> sidebarOptions = [
      if (menuIsViewMap[12].toString() == '1')
        SidebarOption(
          title: 'DashBoard',
          iconPath: 'assets/images/dashboard_icon.svg',
          baseContent: const DashBoardPage(),
        ),
      if (menuIsViewMap[3].toString() == '1')
        SidebarOption(
          title: 'Leads',
          iconPath: 'assets/images/Leads.svg',
          baseContent: const LeadPage(),
        ),
      if (menuIsViewMap[4].toString() == '1')
        SidebarOption(
          title: 'Customers',
          iconPath: 'assets/images/user-group-03.svg',
          baseContent: const CustomerPage(),
          overlayContent: sidebarState.replaceCustomer
              ? null
              : CustomerDetailsScreen(
                  customerId: sidebarState.customerId,
                  report: 'false',
                ),
        ),
      if (menuIsViewMap[120].toString() == '1')
        SidebarOption(
          title: 'Lead Search',
          iconPath: 'assets/images/Leads.svg',
          baseContent: const LeadSearchPage(),
        ),
      if (menuIsViewMap[35].toString() == '1')
        SidebarOption(
          title: 'Task',
          iconPath: 'assets/images/task.svg',
          baseContent: const TaskPage(),
        ),
      if (menuIsViewMap[29].toString() == '1')
        SidebarOption(
          title: 'Inventory',
          iconPath: 'assets/images/inventory.svg',
          baseContent: const InventoryPage(),
        ),
      if (menuIsViewMap[2].toString() == '1')
        SidebarOption(
          title: 'Settings',
          iconPath: 'assets/images/settings-02.svg',
          baseContent: const SettingsPage(),
        ),
      if (menuIsViewMap[36].toString() == '1')
        SidebarOption(
          title: 'Process Flow',
          iconPath: 'assets/images/flow.svg',
          baseContent: const ProcessFlowPage(),
        ),
      if ((menuIsViewMap[48] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Expense Management',
          iconPath: 'assets/images/inventory.svg',
          baseContent: const ExpenseManagement(),
        ),
      if ((menuIsViewMap[48] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Expense Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.expenseReports(),
        ),
      if (menuIsViewMap[7].toString() == '1')
        SidebarOption(
          title: 'Task Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.taskReports(),
        ),
      if (menuIsViewMap[89].toString() == '1')
        SidebarOption(
          title: 'Task Summary Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.taskSummaryReports(),
        ),
      if (menuIsViewMap[123].toString() == '1')
        SidebarOption(
          title: 'Customer Task Month Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.customerTaskMonthReport(),
        ),
      if (menuIsViewMap[8].toString() == '1')
        SidebarOption(
          title: 'Complaint Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.complaintReports(),
        ),
      if (menuIsViewMap[9].toString() == '1')
        SidebarOption(
          title: 'Periodic service Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.periodicServiceReports(),
        ),
      if (menuIsViewMap[112].toString() == '1')
        SidebarOption(
          title: 'Out Of Warranty Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.outOfWarrantyReports(),
        ),
      if (menuIsViewMap[117].toString() == '1')
        SidebarOption(
          title: 'Upcoming Warranty Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.upcomingWarrantyReports(),
        ),
      if (menuIsViewMap[10].toString() == '1')
        SidebarOption(
          title: 'Conversion Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.conversionReports(),
        ),
      if (menuIsViewMap[11].toString() == '1')
        SidebarOption(
          title: 'Invoice Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.invoiceReports(),
        ),
      if (menuIsViewMap[25].toString() == '1')
        SidebarOption(
          title: 'Work Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.workReports(),
        ),
      if (menuIsViewMap[80].toString() == '1')
        SidebarOption(
          title: 'Stock Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.stockReports(),
        ),
      if (menuIsViewMap[121].toString() == '1')
        SidebarOption(
          title: 'Stock Use Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.stockUseReports(),
        ),
      if (menuIsViewMap[122].toString() == '1')
        SidebarOption(
          title: 'Stock Return Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.stockReturnReports(),
        ),
      if (menuIsViewMap[24].toString() == '1')
        SidebarOption(
          title: 'Time Track Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.timeTrackReports(),
        ),
      if (menuIsViewMap[119].toString() == '1')
        SidebarOption(
          title: 'Enquiry Source Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.enquirySourceReports(),
        ),
      if (menuIsViewMap[26].toString() == '1')
        SidebarOption(
          title: 'Attendance Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.attendanceReports(),
        ),
      if (menuIsViewMap[96].toString() == '1')
        SidebarOption(
          title: 'Check-in Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.checkInReports(),
        ),
      if (menuIsViewMap[115].toString() == '1')
        SidebarOption(
          title: 'Followup Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.followupReports(),
        ),
      if (menuIsViewMap[153].toString() == '1')
        SidebarOption(
          title: 'Followup Amount Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.followupAmountReport(),
        ),
      if (menuIsViewMap[118].toString() == '1')
        SidebarOption(
          title: 'Quotation Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.quotationReports(),
        ),
      if (menuIsViewMap[56].toString() == '1')
        SidebarOption(
          title: 'Lead Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.leadReports(),
        ),
      if (menuIsViewMap[113].toString() == '1')
        SidebarOption(
          title: 'Commission Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.commissionReports(),
        ),
      if (menuIsViewMap[114].toString() == '1')
        SidebarOption(
          title: 'Sub Contract Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.subContractReports(),
        ),
      if (menuIsViewMap[97].toString() == '1')
        SidebarOption(
          title: 'Solar Lead Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.solarLeadReports(),
        ),
      if (menuIsViewMap[98].toString() == '1')
        SidebarOption(
          title: 'Sales Pipeline',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.salesPipeline(),
        ),
      if (menuIsViewMap[99].toString() == '1')
        SidebarOption(
          title: 'Balance Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.balanceReports(),
        ),
      if (menuIsViewMap[72].toString() == '1')
        SidebarOption(
          title: 'Payment Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.paymentReports(),
        ),
      if (menuIsViewMap[88].toString() == '1')
        SidebarOption(
          title: 'Receipt Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.receiptReports(),
        ),
      if (menuIsViewMap[73].toString() == '1')
        SidebarOption(
          title: 'Upcoming Payment Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.upcomingPaymentReports(),
        ),
      if (menuIsViewMap[74].toString() == '1')
        SidebarOption(
          title: 'Total Outstanding Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.totalOutstandingReports(),
        ),
      if (menuIsViewMap[75].toString() == '1')
        SidebarOption(
          title: 'Outstanding Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.outstandingReports(),
        ),
      if (menuIsViewMap[152].toString() == '1')
        SidebarOption(
          title: 'Customer Outstanding Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.customerOutstandingReports(),
        ),
      if (menuIsViewMap[144].toString() == '1')
        SidebarOption(
          title: 'Sales Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: ReportCatalog.salesReports(),
        ),
    ];

    bool hideMainAppBar =
        (sidebarState.selectedName == 'Leads' && !sidebarState.replaceLead) ||
            (sidebarState.selectedName == 'Customers' &&
                !sidebarState.replaceCustomer) ||
            sidebarState.selectedName == 'Inventory' ||
            sidebarState.selectedName == 'Process Flow' ||
            sidebarState.selectedName == 'Expense Management' ||
            sidebarState.selectedName == 'Settings' ||
            (AppStyles.isWebScreen(context) &&
                (sidebarState.selectedName.contains('Report') ||
                    sidebarState.selectedName == 'Sales Pipeline'));

    return Scaffold(
      appBar: hideMainAppBar
          ? null
          : AppBar(
              backgroundColor: AppColors.surfaceLight,
              surfaceTintColor: AppColors.surfaceLight,
              leadingWidth: 56,
              leading: Builder(
                builder: (context) => IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.sort,
                      size: 20,
                      color: AppColors.textBlue800,
                    ),
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              title: ['DashBoard', 'Leads', 'Customers', 'Lead Search', 'Task']
                      .contains(sidebarState.selectedName)
                  ? Text(
                      sidebarState.selectedName == 'Task'
                          ? 'Tasks'
                          : sidebarState.selectedName == 'DashBoard'
                              ? 'Dashboard'
                              : sidebarState.selectedName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
              actions: [
                FutureBuilder<String>(
                  future: getUserName(),
                  builder: (context, snapshot) {
                    final userName = snapshot.data ?? '';
                    if (userName.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 6.0, horizontal: 4.0),
                      child: PopupMenuButton<String>(
                        offset: const Offset(0, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 8,
                        color: AppColors.surfaceLight,
                        onSelected: (value) {
                          if (value == 'logout') {
                            _showLogoutDialog(context);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem<String>(
                            value: 'logout',
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.error
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.logout_rounded,
                                      color: AppColors.error, size: 16),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Logout',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.secondaryBlue.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.textBlue800,
                                child: Text(
                                  userName.isNotEmpty
                                      ? userName[0].toUpperCase()
                                      : 'U',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: AppColors.surfaceLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                userName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.textBlue800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: AppColors.textBlue800.withValues(alpha: 0.7),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                BlocBuilder<NotificationBloc, NotificationState>(
                  builder: (context, notificationState) {
                    final count = notificationState.totalCount;

                    return Stack(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 28,
                          ),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(
                              builder: (context) {
                                return const NotificationsPage();
                              },
                            ));
                          },
                        ),
                        if (count > 0)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                count > 99 ? '99+' : count.toString(),
                                style: const TextStyle(
                                  color: AppColors.surfaceLight,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
      drawer: Drawer(
        child: FutureBuilder<String>(
          future: getUserName(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const CommonEmptyState(message: 'Error loading username');
            } else {
              final userName = snapshot.data ?? '';
              return CustomSidebar(
                userName: userName,
                options: sidebarOptions,
                isDrawer: true,
                logo: logo,
                width: screenWidth * 0.85,
                appVersion: (null != packageInfo
                    ? "${packageInfo!.version}.${packageInfo!.buildNumber}"
                    : "0.0"),
              );
            }
          },
        ),
      ),
      body: Row(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                if (sidebarOptions.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                SidebarOption? selectedOption;
                try {
                  var matchingOptions = sidebarOptions
                      .where(
                          (option) => option.title == sidebarState.selectedName)
                      .toList();

                  if (matchingOptions.isNotEmpty) {
                    selectedOption = matchingOptions.first;
                  } else if (sidebarState.selectedIndex < sidebarOptions.length) {
                    selectedOption =
                        sidebarOptions[sidebarState.selectedIndex];
                  }
                } catch (e) {
                  return Container(
                    color: AppColors.surfaceSubtle,
                    child: Center(
                      child: Text(
                        "No content to display",
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.greyMid,
                        ),
                      ),
                    ),
                  );
                }

                if (selectedOption == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final baseContent = selectedOption.baseContent;

                final overlayContent =
                    selectedOption.title == "Leads"
                        ? (sidebarState.replaceLead
                            ? null
                            : CustomerDetailsScreen(
                                customerId: sidebarState.customerId.toString(),
                                report: 'false'))
                        : selectedOption.title == "Customers"
                            ? (sidebarState.replaceCustomer
                                ? null
                                : CustomerDetailsScreen(
                                    customerId:
                                        sidebarState.customerId.toString(),
                                    report: 'false'))
                            : null;

                return Container(
                  color: AppColors.surfaceSubtle,
                  child: Stack(
                    children: [
                      baseContent,
                      if (overlayContent != null)
                        Positioned.fill(
                          child: Material(
                            color: AppColors.slate,
                            child: overlayContent,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

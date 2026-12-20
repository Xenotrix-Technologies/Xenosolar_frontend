import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/expense_management.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/inventory_page.dart';
import 'package:xeno_crm_flutter/presentation/process_flow/pages/process_flow_page.dart';
import 'package:xeno_crm_flutter/presentation/reports/pages/report_catalog.dart';
import 'package:xeno_crm_flutter/presentation/settings/pages/settings_page.dart';

class SidebarDrawer extends ConsumerStatefulWidget {
  const SidebarDrawer({super.key});

  @override
  ConsumerState<SidebarDrawer> createState() => _SidebarDrawerState();
}

class _SidebarDrawerState extends ConsumerState<SidebarDrawer> {
  PackageInfo? packageInfo;

  @override
  void initState() {
    super.initState();
    initDevicePlugin();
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

  @override
  Widget build(BuildContext context) {
    final permissionState = context.watch<PermissionBloc>().state;
    final authState = context.watch<AuthBloc>().state;
    final menuIsViewMap = permissionState.menuIsViewMap;
    final displayLogo = _resolveDisplayLogo(authState.branding.logo);

    // Report items
    final List<Map<String, dynamic>> reportItems = [
      if (menuIsViewMap[7].toString() == '1')
        {'title': 'Task Reports', 'page': ReportCatalog.taskReports()},
      if (menuIsViewMap[8].toString() == '1')
        {'title': 'Complaint Reports', 'page': ReportCatalog.complaintReports()},
      if (menuIsViewMap[9].toString() == '1')
        {
          'title': 'Periodic Service Reports',
          'page': ReportCatalog.periodicServiceReports()
        },
      if (menuIsViewMap[112].toString() == '1')
        {
          'title': 'Out Of Warranty Reports',
          'page': ReportCatalog.outOfWarrantyReports()
        },
      if (menuIsViewMap[117].toString() == '1')
        {
          'title': 'Upcoming Warranty Reports',
          'page': ReportCatalog.upcomingWarrantyReports()
        },
      if (menuIsViewMap[10].toString() == '1')
        {
          'title': 'Conversion Reports',
          'page': ReportCatalog.conversionReports()
        },
      if (menuIsViewMap[11].toString() == '1')
        {'title': 'Invoice Reports', 'page': ReportCatalog.invoiceReports()},
      if (menuIsViewMap[25].toString() == '1')
        {'title': 'Work Reports', 'page': ReportCatalog.workReports()},
      if (menuIsViewMap[24].toString() == '1')
        {
          'title': 'Time Track Reports',
          'page': ReportCatalog.timeTrackReports()
        },
      if ((menuIsViewMap[48] ?? 0).toString() == '1')
        {'title': 'Expense Reports', 'page': ReportCatalog.expenseReports()},
      if (menuIsViewMap[119].toString() == '1')
        {
          'title': 'Enquiry Source Reports',
          'page': ReportCatalog.enquirySourceReports()
        },
      if (menuIsViewMap[119].toString() == '1' ||
          menuIsViewMap[89].toString() == '1')
        {
          'title': 'Employee Summary Reports',
          'page': ReportCatalog.employeeSummaryReports()
        },
      if (menuIsViewMap[119].toString() == '1' ||
          menuIsViewMap[89].toString() == '1')
        {
          'title': 'Enquiry For Summary Reports',
          'page': ReportCatalog.enquiryForSummaryReports()
        },
      if (menuIsViewMap[26].toString() == '1')
        {
          'title': 'Attendance Reports',
          'page': ReportCatalog.attendanceReports()
        },
      if (menuIsViewMap[96].toString() == '1')
        {'title': 'Check-in Reports', 'page': ReportCatalog.checkInReports()},
      if (menuIsViewMap[115].toString() == '1')
        {'title': 'Followup Reports', 'page': ReportCatalog.followupReports()},
      if (menuIsViewMap[153].toString() == '1')
        {
          'title': 'Followup Amount Report',
          'page': ReportCatalog.followupAmountReport()
        },
      if (menuIsViewMap[118].toString() == '1')
        {
          'title': 'Quotation Reports',
          'page': ReportCatalog.quotationReports()
        },
      if (menuIsViewMap[56].toString() == '1')
        {'title': 'Lead Reports', 'page': ReportCatalog.leadReports()},
      if (menuIsViewMap[97].toString() == '1')
        {
          'title': 'Solar Lead Reports',
          'page': ReportCatalog.solarLeadReports()
        },
      if (menuIsViewMap[98].toString() == '1')
        {'title': 'Sales Pipeline', 'page': ReportCatalog.salesPipeline()},
      if (menuIsViewMap[99].toString() == '1')
        {'title': 'Balance Reports', 'page': ReportCatalog.balanceReports()},
      if (menuIsViewMap[72].toString() == '1')
        {'title': 'Payment Reports', 'page': ReportCatalog.paymentReports()},
      if (menuIsViewMap[73].toString() == '1')
        {
          'title': 'Upcoming Payment Reports',
          'page': ReportCatalog.upcomingPaymentReports()
        },
      if (menuIsViewMap[74].toString() == '1')
        {
          'title': 'Total Outstanding Reports',
          'page': ReportCatalog.totalOutstandingReports()
        },
      if (menuIsViewMap[75].toString() == '1')
        {
          'title': 'Outstanding Reports',
          'page': ReportCatalog.outstandingReports()
        },
      if (menuIsViewMap[89].toString() == '1')
        {
          'title': 'Task Summary Reports',
          'page': ReportCatalog.taskSummaryReports()
        },
      if (menuIsViewMap[80].toString() == '1')
        {'title': 'Stock Reports', 'page': ReportCatalog.stockReports()},
      if (menuIsViewMap[121].toString() == '1')
        {'title': 'Stock Use Reports', 'page': ReportCatalog.stockUseReports()},
      if (menuIsViewMap[122].toString() == '1')
        {
          'title': 'Stock Return Reports',
          'page': ReportCatalog.stockReturnReports()
        },
      if (menuIsViewMap[113].toString() == '1')
        {
          'title': 'Commission Reports',
          'page': ReportCatalog.commissionReports()
        },
      if (menuIsViewMap[114].toString() == '1')
        {
          'title': 'Sub Contract Reports',
          'page': ReportCatalog.subContractReports()
        },
      if (menuIsViewMap[88].toString() == '1')
        {'title': 'Receipt Reports', 'page': ReportCatalog.receiptReports()},
      if (menuIsViewMap[123].toString() == '1')
        {
          'title': 'Customer Task Month Report',
          'page': ReportCatalog.customerTaskMonthReport()
        },
      if (menuIsViewMap[144].toString() == '1')
        {'title': 'Sales Reports', 'page': ReportCatalog.salesReports()},
      if (menuIsViewMap[152].toString() == '1')
        {
          'title': 'Customer Outstanding Reports',
          'page': ReportCatalog.customerOutstandingReports()
        },
    ];

    Future<String> getUserName() async {
      final name = sl<StorageService>().userName;
      return name.isNotEmpty ? name : "Admin";
    }

    return Drawer(
      backgroundColor: AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      width: 280,
      child: Column(
        children: [
          // Premium Header Section
          _buildHeader(displayLogo, getUserName),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              children: [
                const SizedBox(height: 12),
                _buildSectionTitle('MAIN MENU'),

                if (menuIsViewMap[29].toString() == '1')
                  _buildModernMenuItem(
                    context: context,
                    title: 'Inventory',
                    iconPath: 'assets/images/inventory.svg',
                    page: const InventoryPage(),
                    activeColor: AppColors.navy,
                    lightColor: AppColors.silver,
                  ),

                if (menuIsViewMap[36].toString() == '1')
                  _buildModernMenuItem(
                    context: context,
                    title: 'Process Flow',
                    iconPath: 'assets/images/flow.svg',
                    page: const ProcessFlowPage(),
                    activeColor: AppColors.navy,
                    lightColor: AppColors.surfaceLight,
                  ),

                if ((menuIsViewMap[48] ?? 0).toString() == '1')
                  _buildModernMenuItem(
                    context: context,
                    title: 'Expenses',
                    iconPath: 'assets/images/inventory.svg',
                    page: const ExpenseManagement(),
                    activeColor: AppColors.warning,
                    lightColor: AppColors.surfaceLight,
                  ),

                const SizedBox(height: 16),
                _buildSectionTitle('ANALYSIS'),

                if (reportItems.isNotEmpty)
                  _buildReportsExpansionTile(
                    context: context,
                    reportItems: reportItems,
                  ),

                const SizedBox(height: 16),
                _buildSectionTitle('OTHERS'),

                if (menuIsViewMap[2].toString() == '1')
                  _buildModernMenuItem(
                    context: context,
                    title: 'Settings',
                    iconPath: 'assets/images/settings-02.svg',
                    page: const SettingsPage(),
                    activeColor: AppColors.success,
                    lightColor: AppColors.surfaceLight,
                  ),

                const SizedBox(height: 32),
              ],
            ),
          ),

          // Footer Section
          _buildFooter(context, packageInfo),
        ],
      ),
    );
  }

  Widget _buildHeader(
      String displayLogo, Future<String> Function() getUserName) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navy, AppColors.navy],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.person_rounded, color: AppColors.surfaceLight, size: 28),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<String>(
                      future: getUserName(),
                      builder: (context, snapshot) {
                        return Text(
                          snapshot.data ?? 'Admin',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                    Text(
                      'Welcome Back!',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.greyMid,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Opacity(
              opacity: 0.8,
              child: displayLogo.startsWith('http')
                  ? Image.network(
                      displayLogo,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset(AppStyles.logo(), height: 40),
                    )
                  : Image.asset(
                      displayLogo,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8, top: 8),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.surfaceMuted,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildModernMenuItem({
    required BuildContext context,
    required String title,
    required String iconPath,
    required Widget page,
    required Color activeColor,
    required Color lightColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            ref.read(sidebarProvider.notifier).setReportPage(page);
          },
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lightColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: SvgPicture.asset(
                    iconPath,
                    width: 18,
                    height: 18,
                    colorFilter: ColorFilter.mode(activeColor, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 20, color: AppColors.surfaceMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportsExpansionTile({
    required BuildContext context,
    required List<Map<String, dynamic>> reportItems,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.silver,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SvgPicture.asset(
              'assets/images/Reports.svg',
              width: 18,
              height: 18,
              colorFilter:
                  const ColorFilter.mode(AppColors.navy, BlendMode.srcIn),
            ),
          ),
          title: Text(
            'Reports',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          iconColor: AppColors.navy,
          collapsedIconColor: AppColors.surfaceMuted,
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: reportItems.map((report) {
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              dense: true,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)),
              title: Text(
                report['title'],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slate,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                ref.read(sidebarProvider.notifier).setReportPage(report['page']);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, PackageInfo? packageInfo) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(top: BorderSide(color: AppColors.surfaceSubtle!)),
      ),
      child: Column(
        children: [
          Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: () => _handleLogout(context),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(4),
                  color: AppColors.error.withValues(alpha: 0.05),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout_rounded,
                        color: AppColors.error, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Logout',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            packageInfo != null
                ? "v${packageInfo.version} (${packageInfo.buildNumber})"
                : "v1.0.0",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.surfaceMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
            'Logout',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Are you sure you want to log out from Vidyanexis?',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.greyMid,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: ElevatedButton(
                onPressed: () async {
                  final storage = sl<StorageService>();
                  final userId = storage.userId;

                  if (userId.isNotEmpty) {
                    try {
                      if (!kIsWeb) {
                        final String topicName = '${AppStyles.name()}-$userId';
                        await FirebaseMessaging.instance
                            .unsubscribeFromTopic(topicName);
                      }
                    } catch (e) {
                      if (kDebugMode) print(e);
                    }
                  }

                  await storage.clearPreservingAttendanceAndBranding();

                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (context.mounted) {
                    context
                        .read<AuthBloc>()
                        .add(const LogoutRequestedEvent());
                    context.go(RouteNames.login);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.surfaceLight,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
                child: Text(
                  'Logout',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

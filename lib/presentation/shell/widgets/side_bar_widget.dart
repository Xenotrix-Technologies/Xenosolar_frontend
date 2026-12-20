import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/sidebar_option.dart';

class CustomSidebar extends ConsumerStatefulWidget {
  final List<SidebarOption> options;
  final String title;
  final String userName;
  final String logo;
  final double? width;
  final bool isDrawer;
  final String? appVersion;
  final void Function()? onPressed;

  const CustomSidebar({
    super.key,
    required this.options,
    this.title = 'KRE',
    this.width,
    this.isDrawer = false,
    required this.userName,
    this.onPressed,
    this.appVersion,
    required this.logo,
  });

  @override
  ConsumerState<CustomSidebar> createState() => _CustomSidebarState();
}

class _CustomSidebarState extends ConsumerState<CustomSidebar> {
  bool isReportsExpanded = false;

  List<SidebarOption> getNonReportOptions() {
    return widget.options
        .where((option) =>
            !option.title.contains('Report') &&
            option.title != 'Sales Pipeline')
        .toList();
  }

  List<SidebarOption> getReportOptions() {
    return widget.options
        .where((option) =>
            option.title.contains('Report') || option.title == 'Sales Pipeline')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final nonReportOptions = getNonReportOptions();
    final reportOptions = getReportOptions();
    final sidebarState = ref.watch(sidebarProvider);

    return Container(
      width: widget.width,
      color: AppColors.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo Section
          SizedBox(
            height: 64,
            child: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: Row(
                      children: [
                        widget.logo.startsWith('assets/')
                            ? Image.asset(
                                widget.logo,
                                height: 80,
                                width: 80,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container();
                                },
                              )
                            : Image.network(
                                widget.logo,
                                height: 80,
                                width: 80,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    AppStyles.logo(),
                                    height: 80,
                                    width: 80,
                                    fit: BoxFit.contain,
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
                if (widget.isDrawer)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
              ],
            ),
          ),
          // Main Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Regular menu items
                ...List.generate(nonReportOptions.length, (index) {
                  return _buildMenuItem(
                      context, sidebarState, nonReportOptions[index], index);
                }),

                // Reports Section
                if (reportOptions.isNotEmpty)
                  ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                    childrenPadding: const EdgeInsets.all(0),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    onExpansionChanged: (expanded) {
                      setState(() {
                        isReportsExpanded = expanded;
                      });
                    },
                    leading: SvgPicture.asset(
                      'assets/images/Reports.svg',
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(
                        isReportsExpanded
                            ? AppColors.primaryBlue
                            : AppColors.textGrey4,
                        BlendMode.srcIn,
                      ),
                    ),
                    title: Text(
                      'Reports',
                      style: GoogleFonts.plusJakartaSans(
                        color: isReportsExpanded
                            ? AppColors.primaryBlue
                            : AppColors.textGrey4,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    children: reportOptions.map((option) {
                      return _buildSubmenuItem(
                          context,
                          sidebarState,
                          option,
                          nonReportOptions.length +
                              reportOptions.indexOf(option));
                    }).toList(),
                  ),
              ],
            ),
          ),
          _buildLogoutButton(context),
          // Version Number
          Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Version ${widget.appVersion ?? ""}",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, SidebarState sidebarState,
      SidebarOption option, int index) {
    return Padding(
      padding: const EdgeInsets.all(0),
      child: Container(
        height: 35,
        decoration: BoxDecoration(
          color: sidebarState.selectedIndex == index
              ? AppColors.lightBlueColor
              : AppColors.whiteColor,
          borderRadius: BorderRadius.circular(4),
        ),
        child: InkWell(
          onTap: () {
            final notifier = ref.read(sidebarProvider.notifier);
            notifier.updateSelectedName(option.title);
            notifier.replaceWidget(true, '');
            notifier.replaceWidgetCustomer(true, '');
            context.go(RouteNames.home);
            notifier.setSelectedIndex(index);
            if (widget.isDrawer) {
              Navigator.of(context).pop();
            }
          },
          child: Row(
            children: [
              const SizedBox(width: 12),
              SvgPicture.asset(
                option.iconPath,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  sidebarState.selectedIndex == index
                      ? AppColors.primaryBlue
                      : AppColors.textGrey4,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                option.title,
                style: GoogleFonts.plusJakartaSans(
                  color: sidebarState.selectedIndex == index
                      ? AppColors.primaryBlue
                      : AppColors.textGrey4,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmenuItem(BuildContext context, SidebarState sidebarState,
      SidebarOption option, int index) {
    return Padding(
      padding: const EdgeInsets.only(left: 54, right: 0, top: 0, bottom: 0),
      child: InkWell(
        onTap: () {
          final notifier = ref.read(sidebarProvider.notifier);
          notifier.updateSelectedName(option.title);
          notifier.replaceWidget(true, '');
          notifier.replaceWidgetCustomer(true, '');
          context.go(RouteNames.home);
          notifier.setSelectedIndex(index);
          if (widget.isDrawer) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          height: 35,
          decoration: BoxDecoration(
            color: sidebarState.selectedIndex == index
                ? AppColors.lightBlueColor
                : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              option.title,
              style: GoogleFonts.plusJakartaSans(
                color: sidebarState.selectedIndex == index
                    ? AppColors.primaryBlue
                    : AppColors.textGrey4,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Tooltip(
      message: 'Logout',
      child: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.whiteColor,
            foregroundColor: AppColors.textRed,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(
                color: AppColors.textRed,
              ),
            ),
          ),
          child: const Text('Logout'),
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext dialogContext) {
                return AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.of(dialogContext).pop();
                        await sl<StorageService>()
                            .clearPreservingAttendanceAndBranding();
                        if (context.mounted) {
                          context
                              .read<AuthBloc>()
                              .add(const LogoutRequestedEvent());
                          context.go(RouteNames.login);
                        }
                      },
                      child: const Text(
                        'Confirm',
                        style: TextStyle(
                            color: AppColors.error, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

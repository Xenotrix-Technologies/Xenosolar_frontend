import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_state.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';

class CustomerOutstandingSummaryTab extends ConsumerWidget {
  const CustomerOutstandingSummaryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, dashState) {
        if (!dashState.isCustomerOutstandingSummaryLoaded) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final data = dashState.customerOutstandingSummary;
        if (data == null) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: Text('No customer outstanding data available'),
            ),
          );
        }

        String formatCurrency(String value) {
          final double parsed = double.tryParse(value) ?? 0.0;
          return NumberFormat.currency(locale: 'en_IN', symbol: '₹')
              .format(parsed);
        }

        void navigateToReport() {
          final notifier = ref.read(sidebarProvider.notifier);
          if (AppStyles.isWebScreen(context)) {
            final menuIsViewMap =
                context.read<PermissionBloc>().state.menuIsViewMap;
            int index = 0;
            if (menuIsViewMap[12].toString() == '1') index++;
            if (menuIsViewMap[3].toString() == '1') index++;
            if (menuIsViewMap[4].toString() == '1') index++;
            if (menuIsViewMap[120].toString() == '1') index++;
            if (menuIsViewMap[35].toString() == '1') index++;
            if (menuIsViewMap[29].toString() == '1') index++;
            if (menuIsViewMap[2].toString() == '1') index++;
            if (menuIsViewMap[36].toString() == '1') index++;
            if ((menuIsViewMap[48] ?? 0).toString() == '1') index++;

            final reportTitles = [
              if ((menuIsViewMap[48] ?? 0).toString() == '1')
                'Expense Reports',
              if (menuIsViewMap[7].toString() == '1') 'Task Reports',
              if (menuIsViewMap[89].toString() == '1') 'Task Summary Reports',
              if (menuIsViewMap[123].toString() == '1')
                'Customer Task Month Report',
              if (menuIsViewMap[8].toString() == '1') 'Complaint Reports',
              if (menuIsViewMap[9].toString() == '1')
                'Periodic service Reports',
              if (menuIsViewMap[112].toString() == '1')
                'Out Of Warranty Reports',
              if (menuIsViewMap[117].toString() == '1')
                'Upcoming Warranty Reports',
              if (menuIsViewMap[10].toString() == '1') 'Conversion Reports',
              if (menuIsViewMap[11].toString() == '1') 'Invoice Reports',
              if (menuIsViewMap[25].toString() == '1') 'Work Reports',
              if (menuIsViewMap[80].toString() == '1') 'Stock Reports',
              if (menuIsViewMap[121].toString() == '1') 'Stock Use Reports',
              if (menuIsViewMap[122].toString() == '1') 'Stock Return Reports',
              if (menuIsViewMap[24].toString() == '1') 'Time Track Reports',
              if (menuIsViewMap[119].toString() == '1')
                'Enquiry Source Reports',
              if (menuIsViewMap[26].toString() == '1') 'Attendance Reports',
              if (menuIsViewMap[96].toString() == '1') 'Check-in Reports',
              if (menuIsViewMap[115].toString() == '1') 'Followup Reports',
              if (menuIsViewMap[118].toString() == '1') 'Quotation Reports',
              if (menuIsViewMap[56].toString() == '1') 'Lead Reports',
              if (menuIsViewMap[113].toString() == '1') 'Commission Reports',
              if (menuIsViewMap[114].toString() == '1') 'Sub Contract Reports',
              if (menuIsViewMap[97].toString() == '1') 'Solar Lead Reports',
              if (menuIsViewMap[98].toString() == '1') 'Sales Pipeline',
              if (menuIsViewMap[99].toString() == '1') 'Balance Reports',
              if (menuIsViewMap[72].toString() == '1') 'Payment Reports',
              if (menuIsViewMap[88].toString() == '1') 'Receipt Reports',
              if (menuIsViewMap[73].toString() == '1')
                'Upcoming Payment Reports',
              if (menuIsViewMap[74].toString() == '1')
                'Total Outstanding Reports',
              if (menuIsViewMap[75].toString() == '1') 'Outstanding Reports',
              if (menuIsViewMap[152].toString() == '1' || kDebugMode)
                'Customer Outstanding Reports',
              if (menuIsViewMap[144].toString() == '1') 'Sales Reports',
            ];

            final reportIndex =
                reportTitles.indexOf('Customer Outstanding Reports');
            if (reportIndex != -1) {
              index += reportIndex;
            }

            notifier.updateSelectedName('Customer Outstanding Reports');
            notifier.replaceWidget(true, '');
            notifier.replaceWidgetCustomer(true, '');
            context.go(RouteNames.home);
            notifier.setSelectedIndex(index);
          } else {
            notifier.setReportPage(const UnmigratedFeaturePage(
                title: 'Customer Outstanding Report'));
          }
        }

        final items = [
          _CardData(
            title: 'Total Customers',
            value: data.totalCustomers.toString(),
            icon: Icons.people_alt_rounded,
            gradient: const LinearGradient(
              colors: [AppColors.navy, AppColors.navy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          _CardData(
            title: 'Total Project Cost',
            value: formatCurrency(data.totalProjectCost),
            icon: Icons.business_center_rounded,
            gradient: const LinearGradient(
              colors: [AppColors.success, AppColors.success],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          _CardData(
            title: 'Total Received',
            value: formatCurrency(data.totalReceived),
            icon: Icons.monetization_on_rounded,
            gradient: const LinearGradient(
              colors: [AppColors.navy, AppColors.navy],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          _CardData(
            title: 'Total Balance',
            value: formatCurrency(data.totalBalance),
            icon: Icons.account_balance_wallet_rounded,
            gradient: const LinearGradient(
              colors: [AppColors.warning, AppColors.error],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = AppStyles.isWebScreen(context) ? 4 : 2;
            const double spacing = 16.0;
            final double availableWidth =
                constraints.maxWidth - (spacing * (crossAxisCount - 1));
            final double itemWidth = availableWidth / crossAxisCount;
            const double itemHeight = 135.0;
            final double aspectRatio = itemWidth / itemHeight;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: aspectRatio,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return _OutstandingCard(
                  title: item.title,
                  value: item.value,
                  icon: item.icon,
                  gradient: item.gradient,
                  onTap: navigateToReport,
                );
              },
            );
          },
        );
      },
    );
  }
}

class _CardData {
  final String title;
  final String value;
  final IconData icon;
  final Gradient gradient;

  _CardData({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
  });
}

class _OutstandingCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const _OutstandingCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_OutstandingCard> createState() => _OutstandingCardState();
}

class _OutstandingCardState extends State<_OutstandingCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
                if (_isHovered)
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.surfaceLight.withValues(alpha: 0.9),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.icon,
                        color: AppColors.surfaceLight,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.surfaceLight,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

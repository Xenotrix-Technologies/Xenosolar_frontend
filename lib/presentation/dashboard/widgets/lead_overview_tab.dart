import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/chart.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/lead_enquiry_for_report_card.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/weekly_report_card.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/table_cell.dart';

class LeadsOverViewTab extends StatefulWidget {
  const LeadsOverViewTab({
    super.key,
    required this.leadConversionData,
    required this.pieData,
    required this.countLeadData,
    required this.followUpLeadData,
    required this.taskAllocationData,
  });

  final List<LeadConversionChart> leadConversionData;
  final List<CountLeadConversionChart> countLeadData;
  final List<FollowUpSummary> followUpLeadData;
  final List<TaskAllocationSummary> taskAllocationData;
  final List<LeadProgressReport> pieData;

  @override
  State<LeadsOverViewTab> createState() => _LeadsOverViewTabState();
}

class _LeadsOverViewTabState extends State<LeadsOverViewTab> {
  Color _colorForTitle(String title) {
    final t = title.toLowerCase();
    switch (t) {
      case 'new_leads':
        return AppColors.surfaceSubtle;
      case 'followup_leads':
      case 'pending_followups':
      case 'pending_followup':
        return AppColors.navy;
      case 'closed_leads':
        return AppColors.surfaceSubtle;
      case 'total_called':
        return AppColors.navy;
      case 'not_interested':
      case 'not interested':
        return AppColors.surfaceSubtle;
      case 'transferred_leads':
        return AppColors.navy;
      case 'missed_leads':
        return AppColors.surfaceSubtle;
      case 'fresh_leads':
        return AppColors.silver;
      case 'total_leads':
        return AppColors.surfaceSubtle;
      case 'upcoming_followup':
        return AppColors.errorSurface;
      default:
        return AppColors.surfaceMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final leadCounts =
        context.watch<DashboardBloc>().state.leadDashboardCountData;
    Widget countsGrid = const SizedBox.shrink();
    if (leadCounts.isNotEmpty) {
      countsGrid = Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = 2;
            if (constraints.maxWidth > 800) {
              crossAxisCount = 4;
            } else if (constraints.maxWidth > 600) {
              crossAxisCount = 3;
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: leadCounts.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 2.0,
              ),
              itemBuilder: (context, index) {
                final item = leadCounts[index];
                final color = _colorForTitle(item.title);
                return Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.title
                                  .replaceAll('_', ' ')
                                  .split(' ')
                                  .map((w) => w.isNotEmpty
                                      ? w[0].toUpperCase() + w.substring(1)
                                      : w)
                                  .join(' '),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.ink,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(4),
                            child: const Icon(Icons.question_mark,
                                size: 12, color: AppColors.ink),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.dataCount.toString(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "View Leads",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: AppColors.surfaceSubtle, width: 1.0),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.ink.withValues(alpha: 0.02),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Icon(Icons.analytics_outlined,
                                size: 20, color: AppColors.slate),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWeb = AppStyles.isWebScreen(context);
        const double spacing = 10.0;
        final double chartWidth =
            isWeb ? (constraints.maxWidth - spacing) / 2 : constraints.maxWidth;

        return Wrap(
          runSpacing: spacing,
          spacing: spacing,
          children: [
            // countsGrid, // Hidden as per user request
            SizedBox(
              width: chartWidth,
              child: LeadGraphBarChart(
                leadData: widget.leadConversionData,
              ),
            ),
            SizedBox(
              width: chartWidth,
              child: ConversionGraphBarChart(
                leadData: widget.leadConversionData,
              ),
            ),
            SizedBox(
              width: chartWidth,
              child: LeadDistributionPieChart(
                leadData: widget.leadConversionData,
              ),
            ),
            SizedBox(
              width: chartWidth,
              child: const LeadEnquiryForReportCard(),
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: WeeklyReportCard(
                isLeadOverView: true,
                data: widget.pieData,
              ),
            ),
          ],
        );
      },
    );
  }

  // ignore: unused_element
  Widget _buildDesktopRow(BuildContext context, int index,
      List<FollowUpSummary> followUpLeadData) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 12.0, horizontal: 25.0),
            child: Text("${index + 1}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                )),
          ),
        ),
        TableWidget(
          flex: 3,
          data: _buildEmployeeCell(context, index, followUpLeadData),
        ),
        TableWidget(flex: 1, title: followUpLeadData[index].total.toString()),
        TableWidget(
          flex: 2,
          title: followUpLeadData[index].pending,
        ),
        TableWidget(
          flex: 1,
          title: followUpLeadData[index].completed,
        ),
        TableWidget(
          flex: 1,
          title: '${followUpLeadData[index].performanceRate}%',
        ),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildMobileRow(BuildContext context, int index,
      List<FollowUpSummary> followUpLeadData) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEmployeeCell(context, index, followUpLeadData,
                    isMobile: true),
                const SizedBox(height: 4),
                Text(
                  followUpLeadData[index].toUserName ?? '',
                  style: const TextStyle(
                    color: AppColors.slate,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Assigned: ${followUpLeadData[index].total}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Pending: ${followUpLeadData[index].pending}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Rate: ${followUpLeadData[index].performanceRate}%',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCell(BuildContext context, int index,
      List<FollowUpSummary> followUpLeadData,
      {bool isMobile = false}) {
    return InkWell(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.silver,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/lead_profile.png',
              width: 15,
              height: 15,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                followUpLeadData[index].toUserName ?? '',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.bold,
                  fontSize: isMobile ? 13 : 14,
                ),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 8),
              Image.asset(
                'assets/images/forward.png',
                width: 12,
                height: 12,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

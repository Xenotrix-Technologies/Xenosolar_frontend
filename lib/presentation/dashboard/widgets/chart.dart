import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';

class LeadGraphBarChart extends StatelessWidget {
  const LeadGraphBarChart({
    super.key,
    required this.leadData,
  });

  final List<LeadConversionChart> leadData;

  @override
  Widget build(BuildContext context) {
    final bool isWeb = AppStyles.isWebScreen(context);

    Future<void> handlePointTap(ChartPointDetails details) async {
      if (details.pointIndex != null) {
        final item = leadData[details.pointIndex!];
        final dashboardState = context.read<DashboardBloc>().state;
        final dropDownState = context.read<DropDownBloc>().state;

        int? resolvedSourceId = item.enquirySourceId;
        if ((resolvedSourceId == null || resolvedSourceId == 0) &&
            item.enquirySource != null) {
          final sourceStr = item.enquirySource!.trim().toLowerCase();
          final matches = dropDownState.enquiryData
              .where((e) =>
                  e.enquirySourceName.trim().toLowerCase() == sourceStr)
              .toList();
          if (matches.isNotEmpty) {
            resolvedSourceId = matches.first.enquirySourceId;
          }
        }

        context.read<ReportsBloc>().add(LoadLeadReportEvent({
              'From_Date': dashboardState.formattedFromDate,
              'To_Date': dashboardState.formattedToDate,
              'Is_Date_Check': '0',
              'Status_Id': 0,
              'Enquiry_Source_Id': resolvedSourceId ?? 0,
              'Enquiry_For_Id': 0,
              'User_Details_Id': dashboardState.selectedUser,
            }));

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                const UnmigratedFeaturePage(title: 'Lead Report'),
          ),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(10),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Lead Graph',
                  style: AppStyles.getBodyTextStyle(
                      fontSize: 14, fontColor: AppColors.textGrey3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: isWeb ? 250 : 350,
            child: SfCartesianChart(
              primaryXAxis: isWeb
                  ? const CategoryAxis(labelRotation: 270)
                  : CategoryAxis(
                      labelRotation: 0,
                      labelIntersectAction: AxisLabelIntersectAction.none,
                      labelStyle: const TextStyle(
                          fontSize: 8, fontWeight: FontWeight.w500),
                      interval: 1,
                      maximumLabels: leadData.length,
                      labelAlignment: LabelAlignment.center,
                    ),
              borderColor: AppColors.surfaceLight,
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
              series: <CartesianSeries<LeadConversionChart, String>>[
                if (isWeb)
                  ColumnSeries<LeadConversionChart, String>(
                    dataSource: leadData,
                    enableTooltip: true,
                    color: AppColors.primaryBlue,
                    width: 0.3,
                    borderRadius: BorderRadius.circular(4),
                    xValueMapper: (LeadConversionChart lead, _) =>
                        lead.enquirySource.toString(),
                    yValueMapper: (LeadConversionChart lead, _) =>
                        lead.leadCount ?? 0,
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                    onPointTap: handlePointTap,
                  )
                else
                  BarSeries<LeadConversionChart, String>(
                    dataSource: leadData,
                    enableTooltip: true,
                    color: AppColors.primaryBlue,
                    width: 0.5,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                    xValueMapper: (LeadConversionChart lead, _) =>
                        lead.enquirySource.toString(),
                    yValueMapper: (LeadConversionChart lead, _) =>
                        lead.leadCount ?? 0,
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                    onPointTap: handlePointTap,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConversionGraphBarChart extends StatelessWidget {
  const ConversionGraphBarChart({
    super.key,
    required this.leadData,
  });

  final List<LeadConversionChart> leadData;

  @override
  Widget build(BuildContext context) {
    final bool isWeb = AppStyles.isWebScreen(context);

    Future<void> handlePointTap(ChartPointDetails details) async {
      if (details.pointIndex != null) {
        final item = leadData[details.pointIndex!];
        final dashboardState = context.read<DashboardBloc>().state;
        final dropDownState = context.read<DropDownBloc>().state;

        int? resolvedSourceId = item.enquirySourceId;
        if ((resolvedSourceId == null || resolvedSourceId == 0) &&
            item.enquirySource != null) {
          final sourceStr = item.enquirySource!.trim().toLowerCase();
          final matches = dropDownState.enquiryData
              .where((e) =>
                  e.enquirySourceName.trim().toLowerCase() == sourceStr)
              .toList();
          if (matches.isNotEmpty) {
            resolvedSourceId = matches.first.enquirySourceId;
          }
        }

        int convertedStatusId = 0;
        try {
          convertedStatusId = dashboardState.leadProgressReport
              .firstWhere((element) =>
                  element.statusName?.toLowerCase() == "converted" ||
                  element.statusName?.toLowerCase() == "confirm")
              .statusId;
        } catch (e) {
          convertedStatusId = 0;
        }

        context.read<ReportsBloc>().add(LoadLeadReportEvent({
              'From_Date': dashboardState.formattedFromDate,
              'To_Date': dashboardState.formattedToDate,
              'Is_Date_Check': '0',
              'Status_Id': convertedStatusId,
              'Enquiry_Source_Id': resolvedSourceId ?? 0,
              'Enquiry_For_Id': 0,
              'User_Details_Id': dashboardState.selectedUser,
            }));

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                const UnmigratedFeaturePage(title: 'Lead Report'),
          ),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(10),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Conversion Graph',
              style: AppStyles.getBodyTextStyle(
                  fontSize: 14, fontColor: AppColors.textGrey3),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: isWeb ? 250 : 350,
            child: SfCartesianChart(
              primaryXAxis: isWeb
                  ? const CategoryAxis(labelRotation: 270)
                  : CategoryAxis(
                      labelRotation: 0,
                      labelIntersectAction: AxisLabelIntersectAction.none,
                      labelStyle: const TextStyle(
                          fontSize: 8, fontWeight: FontWeight.w500),
                      interval: 1,
                      maximumLabels: leadData.length,
                      labelAlignment: LabelAlignment.center,
                    ),
              borderColor: AppColors.surfaceLight,
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
              series: <CartesianSeries<LeadConversionChart, String>>[
                if (isWeb)
                  ColumnSeries<LeadConversionChart, String>(
                    dataSource: leadData,
                    enableTooltip: true,
                    color: AppColors.secondaryBlue,
                    width: 0.3,
                    borderRadius: BorderRadius.circular(4),
                    xValueMapper: (LeadConversionChart lead, _) =>
                        lead.enquirySource.toString(),
                    yValueMapper: (LeadConversionChart lead, _) =>
                        int.tryParse(lead.convertedCount ?? "0") ?? 0,
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                    onPointTap: handlePointTap,
                  )
                else
                  BarSeries<LeadConversionChart, String>(
                    dataSource: leadData,
                    enableTooltip: true,
                    color: AppColors.secondaryBlue,
                    width: 0.5,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                    xValueMapper: (LeadConversionChart lead, _) =>
                        lead.enquirySource.toString(),
                    yValueMapper: (LeadConversionChart lead, _) =>
                        int.tryParse(lead.convertedCount ?? "0") ?? 0,
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                    onPointTap: handlePointTap,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LeadDistributionPieChart extends StatelessWidget {
  const LeadDistributionPieChart({
    super.key,
    required this.leadData,
  });

  final List<LeadConversionChart> leadData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Lead Graph',
              style: AppStyles.getBodyTextStyle(
                  fontSize: 14, fontColor: AppColors.textGrey3),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 350,
            child: SfCircularChart(
              tooltipBehavior: TooltipBehavior(enable: true),
              legend: const Legend(
                isVisible: true,
                overflowMode: LegendItemOverflowMode.wrap,
                position: LegendPosition.bottom,
              ),
              series: <CircularSeries<LeadConversionChart, String>>[
                PieSeries<LeadConversionChart, String>(
                  dataSource: leadData,
                  xValueMapper: (LeadConversionChart lead, _) =>
                      lead.enquirySource.toString(),
                  yValueMapper: (LeadConversionChart lead, _) =>
                      lead.leadCount ?? 0,
                  dataLabelSettings: const DataLabelSettings(isVisible: true),
                  enableTooltip: true,
                  onPointTap: (ChartPointDetails details) async {
                    final item = leadData[details.pointIndex!];
                    final dashboardState = context.read<DashboardBloc>().state;
                    final dropDownState = context.read<DropDownBloc>().state;

                    int? resolvedSourceId = item.enquirySourceId;
                    if ((resolvedSourceId == null || resolvedSourceId == 0) &&
                        item.enquirySource != null) {
                      final sourceStr =
                          item.enquirySource!.trim().toLowerCase();
                      final matches = dropDownState.enquiryData
                          .where((e) =>
                              e.enquirySourceName.trim().toLowerCase() ==
                              sourceStr)
                          .toList();
                      if (matches.isNotEmpty) {
                        resolvedSourceId = matches.first.enquirySourceId;
                      }
                    }

                    context.read<ReportsBloc>().add(LoadLeadReportEvent({
                          'From_Date': dashboardState.formattedFromDate,
                          'To_Date': dashboardState.formattedToDate,
                          'Is_Date_Check': '0',
                          'Status_Id': 0,
                          'Enquiry_Source_Id': resolvedSourceId ?? 0,
                          'Enquiry_For_Id': 0,
                          'User_Details_Id': dashboardState.selectedUser,
                        }));

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const UnmigratedFeaturePage(title: 'Lead Report'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TaskAllocationBarChart extends StatelessWidget {
  const TaskAllocationBarChart({
    super.key,
    required this.taskData,
  });

  final List<TaskAllocationSummary> taskData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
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
      child: Column(
        children: [
          SfCartesianChart(
            primaryXAxis: AppStyles.isWebScreen(context)
                ? const CategoryAxis(
                    labelRotation: 270,
                  )
                : CategoryAxis(
                    labelRotation: 90,
                    labelIntersectAction: AxisLabelIntersectAction.none,
                    labelStyle: const TextStyle(fontSize: 7),
                    interval: 1,
                    maximumLabels: taskData.length,
                    labelAlignment: LabelAlignment.center,
                  ),
            borderColor: AppColors.surfaceLight,
            tooltipBehavior: TooltipBehavior(enable: true, header: ''),
            series: <CartesianSeries<TaskAllocationSummary, String>>[
              ColumnSeries<TaskAllocationSummary, String>(
                dataSource: taskData,
                color: AppColors.primaryBlue,
                width: AppStyles.isWebScreen(context) ? 0.3 : 0.5,
                borderRadius: BorderRadius.circular(4),
                xValueMapper: (TaskAllocationSummary data, _) =>
                    data.userDetailsName,
                yValueMapper: (TaskAllocationSummary data, _) =>
                    num.tryParse(data.totalTasks) ?? 0,
                dataLabelSettings: const DataLabelSettings(isVisible: true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

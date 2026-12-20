import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/common_report_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';

class WeeklyReportCard extends StatelessWidget {
  const WeeklyReportCard({
    super.key,
    this.isLeadOverView = false,
    this.data,
  });
  final bool isLeadOverView;
  final List<LeadProgressReport>? data;

  @override
  Widget build(BuildContext context) {
    final dashboardState = context.watch<DashboardBloc>().state;
    return Container(
      decoration: BoxDecoration(
          boxShadow: const [BoxShadow(color: AppColors.surfaceMuted, blurRadius: 5)],
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4)),
      constraints: BoxConstraints(
          minWidth: 100,
          maxWidth: MediaQuery.of(context).size.width,
          maxHeight: isLeadOverView ? 500 : 420),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isLeadOverView
                  ? 'Lead Progress Report'
                  : 'Work Report Summary'),
            ],
          ),
          const SizedBox(height: 15),
          isLeadOverView
              ? Column(
                  children: [
                    SizedBox(
                      height: 250,
                      child: SfCartesianChart(
                        primaryXAxis: CategoryAxis(),
                        primaryYAxis: NumericAxis(),
                        series: <CartesianSeries<LeadProgressReport, String>>[
                          ColumnSeries<LeadProgressReport, String>(
                            dataSource: data ?? [],
                            width: AppStyles.isWebScreen(context) ? 0.3 : 0.5,
                            xValueMapper: (LeadProgressReport data, _) =>
                                data.statusName,
                            yValueMapper: (LeadProgressReport data, _) =>
                                data.count,
                            pointColorMapper: (LeadProgressReport data, _) =>
                                AppColors.parseColor(data.colorCode.toString()),
                            dataLabelSettings:
                                const DataLabelSettings(isVisible: true),
                            onPointTap: (ChartPointDetails details) async {
                              final statusId =
                                  data![details.pointIndex!].statusId;
                              context
                                  .read<ReportsBloc>()
                                  .add(LoadLeadReportEvent({
                                    'From_Date': dashboardState.formattedFromDate,
                                    'To_Date': dashboardState.formattedToDate,
                                    'Is_Date_Check': '0',
                                    'Status_Id': statusId,
                                    'Enquiry_Source_Id': 0,
                                    'Enquiry_For_Id': 0,
                                    'User_Details_Id':
                                        dashboardState.selectedUser,
                                  }));

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const UnmigratedFeaturePage(
                                          title: 'Lead Report'),
                                ),
                              );
                            },
                          )
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 100,
                      child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: data?.length ?? 0,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 260, mainAxisExtent: 30),
                        itemBuilder: (c, i) => newMethod(
                            data![i].statusName.toString(),
                            data![i].count.toString(),
                            AppColors.parseColor(
                                data![i].colorCode.toString())),
                      ),
                    ),
                  ],
                )
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  height: 350,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(4),
                    border:
                        Border.all(color: AppColors.surfaceSubtle, width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: dashboardState.dashBoardCountModel.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_outlined,
                                  size: 40, color: AppColors.surfaceMuted),
                              const SizedBox(height: 10),
                              Text(
                                'No records found',
                                style: TextStyle(
                                    color: AppColors.surfaceMuted, fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          shrinkWrap: true,
                          children: dashboardState.dashBoardCountModel
                              .asMap()
                              .entries
                              .map(
                                (e) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12.0),
                                  child: CommonReportWidget(
                                      index: e.key,
                                      image: 'assets/images/service.png',
                                      count: e.value.dataCount.toString(),
                                      label: e.value.title,
                                      title: e.value.title,
                                      id: e.value.tp),
                                ),
                              )
                              .toList()),
                ),
        ],
      ),
    );
  }

  Row newMethod(String title, String count, Color color) {
    return Row(
      children: [
        Container(
          height: 11,
          width: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
              text: title,
              style: AppStyles.getHeadingTextStyle(
                  fontSize: 12, fontColor: AppColors.textGrey4),
              children: [
                TextSpan(
                  text: "  ($count)",
                  style: AppStyles.getHeadingTextStyle(fontSize: 14),
                )
              ]),
        ),
      ],
    );
  }
}

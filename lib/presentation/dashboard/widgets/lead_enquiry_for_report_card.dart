import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_state.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';

class LeadEnquiryForReportCard extends StatelessWidget {
  const LeadEnquiryForReportCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state.isLeadEnquiryReportLoading) {
          return Container(
            height: 400,
            decoration: BoxDecoration(boxShadow: const [
              BoxShadow(color: AppColors.surfaceMuted, blurRadius: 5)
            ], color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(4)),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final data = state.leadEnquiryReport;

        return Container(
          decoration: BoxDecoration(boxShadow: const [
            BoxShadow(color: AppColors.surfaceMuted, blurRadius: 5)
          ], color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(4)),
          constraints: BoxConstraints(
              minWidth: 100,
              maxWidth: MediaQuery.of(context).size.width,
              maxHeight: 500),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Lead Enquiry For Report'),
                ],
              ),
              const SizedBox(height: 15),
              Column(
                children: [
                  SizedBox(
                    height: 250,
                    child: SfCartesianChart(
                      primaryXAxis: CategoryAxis(),
                      primaryYAxis: NumericAxis(),
                      series: <CartesianSeries<LeadEnquiryReport, String>>[
                        ColumnSeries<LeadEnquiryReport, String>(
                          dataSource: data,
                          width: AppStyles.isWebScreen(context) ? 0.3 : 0.5,
                          xValueMapper: (LeadEnquiryReport data, _) =>
                              data.enquiryForName,
                          yValueMapper: (LeadEnquiryReport data, _) =>
                              data.count,
                          pointColorMapper: (LeadEnquiryReport data, _) =>
                              AppColors.parseColor(data.colorCode),
                          dataLabelSettings:
                              const DataLabelSettings(isVisible: true),
                          onPointTap: (ChartPointDetails details) async {
                            final enquiryForId =
                                data[details.pointIndex!].enquiryForId;
                            context.read<ReportsBloc>().add(LoadLeadReportEvent({
                                  'From_Date': state.formattedFromDate,
                                  'To_Date': state.formattedToDate,
                                  'Is_Date_Check': '0',
                                  'Status_Id': 0,
                                  'Enquiry_Source_Id': 0,
                                  'Enquiry_For_Id': enquiryForId,
                                  'User_Details_Id': state.selectedUser,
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
                      itemCount: data.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 260, mainAxisExtent: 30),
                      itemBuilder: (c, i) => _buildLegendItem(
                          data[i].enquiryForName,
                          data[i].count.toString(),
                          AppColors.parseColor(data[i].colorCode)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Row _buildLegendItem(String title, String count, Color color) {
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

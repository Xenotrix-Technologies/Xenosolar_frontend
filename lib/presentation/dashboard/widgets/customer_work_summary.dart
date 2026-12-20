import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/count_widget.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/custom_dropdown.dart';

class CustomerWorkSummary extends StatelessWidget {
  const CustomerWorkSummary({super.key});

  final List<Color> statusColors = const [
    AppColors.success,
    AppColors.warning,
    AppColors.navy,
    AppColors.violet,
    AppColors.success,
    AppColors.warning,
    AppColors.error,
  ];

  Color getStatusColor(int index, String statusName) {
    return statusColors[index % statusColors.length];
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = context.watch<DashboardBloc>().state;
    final hasCustomerData = dashboardState.customersCount.isNotEmpty;
    final hasWorkSummary = dashboardState.workSummaryReportModel.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        boxShadow: const [BoxShadow(color: AppColors.surfaceMuted, blurRadius: 5)],
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
      ),
      constraints: const BoxConstraints(minWidth: 100, maxWidth: 400),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Customer Work Summary'),
              CustomDropDown(
                onChanged: (v) => context.read<DashboardBloc>().add(
                      FetchWorkSummaryEvent(
                        isFilter: v != "all",
                        filterValue: v == "all" ? null : v,
                      ),
                    ),
                value: dashboardState.selectedWorkSummaryValue,
              ),
            ],
          ),
          const SizedBox(height: 15),
          RichText(
            text: TextSpan(
              text: hasCustomerData
                  ? dashboardState.customersCount[0]['total'].toString()
                  : "0",
              style: AppStyles.getHeadingTextStyle(fontSize: 16),
              children: [
                TextSpan(
                  text: "  customers",
                  style: AppStyles.getHeadingTextStyle(
                      fontSize: 16, fontColor: AppColors.textGrey4),
                )
              ],
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: hasWorkSummary
                ? Container(
                    width: 200,
                    height: 200,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      children: [
                        ...dashboardState.workSummaryReportModel
                            .asMap()
                            .entries
                            .map((e) {
                          final percentage =
                              (num.tryParse(e.value.percentage.toString()) ??
                                      0) /
                                  100;
                          final startAngle = e.key == 0
                              ? 0.0
                              : dashboardState.workSummaryReportModel
                                  .sublist(0, e.key)
                                  .fold(
                                      0.0,
                                      (sum, item) =>
                                          sum +
                                          (num.tryParse(item.percentage
                                                      .toString()) ??
                                                  0) /
                                              100);

                          return CustomPaint(
                            size: const Size(200, 200),
                            painter: CircleSegmentPainter(
                              startAngle: startAngle * 2 * 3.14159,
                              sweepAngle: percentage * 2 * 3.14159,
                              color: getStatusColor(
                                  e.key, e.value.taskStatusName ?? ""),
                            ),
                          );
                        }),
                        Center(
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const Text("No Work Summary Available"),
          ),
          const SizedBox(height: 8),
          hasWorkSummary
              ? Column(
                  children: dashboardState.workSummaryReportModel
                      .asMap()
                      .entries
                      .map(
                        (entry) => CountWidget2(
                          count: entry.value.customerCount.toString(),
                          indicatorColor: getStatusColor(
                              entry.key, entry.value.taskStatusName ?? ''),
                          label: "customers",
                          title: entry.value.taskStatusName.toString(),
                          progress: "(${entry.value.percentage}%)",
                        ),
                      )
                      .toList(),
                )
              : const Text("No Work Summary Data", textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class CircleSegmentPainter extends CustomPainter {
  final double startAngle;
  final double sweepAngle;
  final Color color;

  CircleSegmentPainter({
    required this.startAngle,
    required this.sweepAngle,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      startAngle,
      sweepAngle,
      true,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

List<Color> colors = [
  AppColors.success,
  AppColors.error,
  AppColors.warning,
];

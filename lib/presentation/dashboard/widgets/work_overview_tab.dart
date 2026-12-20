import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/chart.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/customer_work_summary.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/widgets/weekly_report_card.dart';

class WorkOverViewTab extends StatefulWidget {
  const WorkOverViewTab({
    super.key,
    required this.data,
    required this.countLeadData,
    required this.taskData,
  });

  final List<LeadConversionChart> data;
  final List<CountLeadConversionChart> countLeadData;
  final List<TaskAllocationSummary> taskData;

  @override
  State<WorkOverViewTab> createState() => _WorkOverViewTabState();
}

class _WorkOverViewTabState extends State<WorkOverViewTab> {
  @override
  Widget build(BuildContext context) {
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
            SizedBox(
              width: chartWidth,
              child: TaskAllocationBarChart(
                taskData: widget.taskData,
              ),
            ),
            SizedBox(
              width: chartWidth,
              child: const WeeklyReportCard(),
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: const CustomerWorkSummary(),
            ),
          ],
        );
      },
    );
  }
}

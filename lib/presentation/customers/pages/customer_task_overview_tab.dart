import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_customer_model.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/task_history_popup.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';

class CustomerTaskOverviewTab extends StatefulWidget {
  final String customerId;
  const CustomerTaskOverviewTab({super.key, required this.customerId});

  @override
  State<CustomerTaskOverviewTab> createState() =>
      _CustomerTaskOverviewTabState();
}

class _CustomerTaskOverviewTabState extends State<CustomerTaskOverviewTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerTaskOverviewEvent(widget.customerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerDetailsBloc, CustomerDetailsState>(
      builder: (context, provider) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final tasks = provider.taskList;

        if (tasks.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.assignment_outlined, size: 64, color: AppColors.greyMid),
                SizedBox(height: 16),
                Text(
                  'No summary data available',
                  style: TextStyle(
                      fontSize: 16,
                      color: AppColors.greyMid,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        }

        final isWeb = AppStyles.isWebScreen(context);

        if (isWeb) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: tasks.map((task) {
                return _buildSummaryCard(task, isWeb: isWeb);
              }).toList(),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return _buildSummaryCard(task, isWeb: isWeb);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(TaskCustomerModel task, {bool isWeb = false}) {
    return InkWell(
      onTap: () {
        context
            .read<CustomerDetailsBloc>()
            .add(LoadTaskHistoryEvent(task.taskId.toString()));
        showDialog(
          context: context,
          builder: (context) => TaskHistoryPopup(
            taskId: task.taskId.toString(),
            taskName: task.taskTypeName,
          ),
        );
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: 220,
        margin: isWeb ? EdgeInsets.zero : const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              task.taskTypeName,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              task.taskStatusName,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getStatusColor(task.taskStatusName),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Created on \n ${_formatDate(task.entryDate?.toString() ?? '')}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Completed on \n ${_formatDate(task.completionDate?.toString() ?? '')}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'By ${task.toUsername}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String statusName) {
    final status = statusName.toLowerCase();
    if (status.contains('complete') ||
        status.contains('finish') ||
        status.contains('done')) {
      return AppColors.success;
    } else if (status.contains('pending') || status.contains('wait')) {
      return AppColors.warning;
    } else if (status.contains('hold') || status.contains('cancel')) {
      return AppColors.error;
    } else if (status.contains('progress')) {
      return AppColors.navy;
    }
    return AppColors.navy;
  }

  String _formatDate(String dateStr) {
    try {
      // Clean the input (handles "00:00:00.000" case)
      String cleaned = dateStr
          .replaceFirst(RegExp(r'00:00:00\.000\s*'), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');

      final dateTime = DateTime.parse(cleaned);

      // 12-hour format with AM/PM
      return DateFormat('dd/MM/yyyy hh:mm:ss a').format(dateTime);
    } catch (e) {
      return dateStr; // fallback
    }
  }
}

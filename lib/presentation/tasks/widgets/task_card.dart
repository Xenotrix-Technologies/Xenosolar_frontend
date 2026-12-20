import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart' hide StatusUtils;
import 'package:xeno_crm_flutter/application/customers/task_form_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/add_task_model.dart';
import 'package:xeno_crm_flutter/presentation/tasks/widgets/add_task.dart';
import 'package:xeno_crm_flutter/constants/status_utils.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_customer_model.dart';
// import '../../home/custom_text_widget.dart'; // Removed as it seems unused or path is wrong

class TaskCard extends StatelessWidget {
  final TaskCustomerModel task;

  const TaskCard({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final taskForm = context.read<TaskFormBloc>();

    // Status Color Logic
    // Status Color Logic
    Color statusColor = AppColors.greyMid;
    try {
      statusColor = StatusUtils.getTaskColor(task.taskStatusId);
    } catch (e) {
      statusColor = task.taskStatusName == "Completed"
          ? AppColors.success
          : task.taskStatusName == "Pending"
              ? AppColors.warning
              : AppColors.error;
    }

    // Calculate relative time
    String timeAgo = '';
    if (task.entryDate != null) {
      final now = DateTime.now();
      final difference = now.difference(task.entryDate!);
      if (difference.inDays > 365) {
        timeAgo =
            '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() > 1 ? 's' : ''} ago';
      } else if (difference.inDays > 30) {
        timeAgo =
            '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() > 1 ? 's' : ''} ago';
      } else if (difference.inDays > 0) {
        timeAgo =
            '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        timeAgo =
            '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        timeAgo =
            '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        timeAgo = 'Just now';
      }
    }

    return GestureDetector(
      onTap: () async {
        if (context.read<PermissionBloc>().state.menuIsEditMap[13] != 1) return;

        taskForm.customerId = task.customerId.toString();
        await taskForm.getTaskUsers(task.taskMasterId);

        taskForm.setTaskEditDropDown(
          task.taskTypeId,
          task.taskTypeName,
          task.toUserId,
          task.toUsername,
          task.taskStatusId,
          task.taskStatusName,
        );
        taskForm.taskDescriptionController.text = task.description;
        taskForm.taskChoosedateController.text =
            DateFormat('dd MMM yyyy').format(task.taskDate);
        taskForm.taskChoosetimeController.text = task.taskTime;

        taskForm.addTaskModel.taskUser = task.taskUser
            .map((e) => UserInTaskModel(
                  userDetailsId: e.toUserId,
                  userDetailsName: e.toUsername,
                ))
            .toList();

        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (BuildContext context) {
            return TaskCreationWidget(
              isEdit: true,
              taskId: task.taskId.toString(),
              task: task,
            );
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Task Type (Left)
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.error, // Or dynamic color based on type
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      task.taskTypeName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textBlack,
                      ),
                    ),
                  ],
                ),

                // Status Chip (Right)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    task.taskStatusName,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Date (Left)
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: AppColors.greyMid),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('EEE, MMM d').format(task.taskDate),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.greyMid,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                // Relative Time (Right)
                Text(
                  timeAgo,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.greyMid,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_state.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';

class TaskOverviewTab extends StatefulWidget {
  const TaskOverviewTab({super.key});

  @override
  State<TaskOverviewTab> createState() => _TaskOverviewTabState();
}

class _TaskOverviewTabState extends State<TaskOverviewTab> {
  final Set<int> _expandedDepartmentIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<DashboardBloc>().add(const FetchDashboardTaskDataEvent());
    });
  }

  final Map<String, Color> _taskColors = {
    "File Opening": AppColors.navy,
    "Installation": AppColors.success,
    "Payment 1": AppColors.warning,
    "KSEB Feasibility": AppColors.error,
    "Courtesy Call": AppColors.navy,
    "Load Enhancement": AppColors.warning,
    "Name change": AppColors.success,
    "Loan": AppColors.navy,
    "Subsidy Reg": AppColors.navy,
    "Subsidy Registration": AppColors.navy,
  };

  Color _getColorForTask(String? taskType) {
    if (taskType == null) return AppColors.secondaryBlue;
    return _taskColors[taskType] ??
        _taskColors.values.elementAt(taskType.hashCode % _taskColors.length);
  }

  int _calculateTotalTasks(List<DashboardDepartment> departments) {
    return departments.fold(0, (sum, dept) => sum + (dept.taskCount ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state.isLoading) {
          return _buildLoadingState();
        }

        final departments = state.departments;

        if (departments.isEmpty) {
          return _buildEmptyState("No task data available");
        }

        final totalTasks = _calculateTotalTasks(departments);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: "Departments",
                    value: departments.length.toString(),
                    icon: Icons.lan_rounded,
                    color: AppColors.secondaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    title: "Total Tasks",
                    value: totalTasks.toString(),
                    icon: Icons.assignment_rounded,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: departments.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final department = departments[index];
                return _buildDepartmentSection(department);
              },
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.surfaceLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textGrey3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentSection(DashboardDepartment department) {
    final isExpanded = _expandedDepartmentIds.contains(department.departmentId);
    final tasks = department.tasks;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isExpanded
              ? AppColors.secondaryBlue.withValues(alpha: 0.3)
              : AppColors.surfaceLight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedDepartmentIds.remove(department.departmentId);
                } else {
                  if (department.departmentId != null) {
                    _expandedDepartmentIds.add(department.departmentId!);
                  }
                }
              });
            },
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.business_rounded,
                        size: 20, color: AppColors.secondaryBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          department.departmentName ?? 'Unknown Department',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textBlack,
                          ),
                        ),
                        Text(
                          "${department.taskCount ?? 0} task categories",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textGrey3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textGrey3,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: tasks.isEmpty
                  ? _buildEmptyTasksState()
                  : Column(
                      children: tasks.map((task) => _buildTaskItem(task)).toList(),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(DashboardTask task) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 32,
            decoration: BoxDecoration(
              color: _getColorForTask(task.taskTypeName),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.taskTypeName ?? 'Unknown Task',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textBlack,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            child: Text(
              task.subTaskCount?.toString() ?? '0',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.secondaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTasksState() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          "No task categories found",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: AppColors.textGrey3,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(
          4,
          (index) => Container(
                height: 80,
                margin: const EdgeInsets.only(bottom: 12),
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
                child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
              )),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      height: 300,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in_outlined,
              size: 64, color: AppColors.textGrey2.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textGrey3,
            ),
          ),
        ],
      ),
    );
  }
}

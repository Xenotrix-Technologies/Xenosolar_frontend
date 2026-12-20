import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/presentation/settings/pages/add_task_type_mobile_page.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/add_task_type.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/manage_status_widget.dart';

class TaskTypeContent extends StatefulWidget {
  const TaskTypeContent({super.key});

  @override
  State<TaskTypeContent> createState() => _TaskTypeContentState();
}

class _TaskTypeContentState extends State<TaskTypeContent> {
  late SettingsFormBloc settingsProvider;

  @override
  void initState() {
    settingsProvider = context.read<SettingsFormBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      settingsProvider.searchTaskType('', context);
      settingsProvider.searchTaskTypeController.clear();
      settingsProvider.setOnAddPressed(_openAddDialog);
    });
    super.initState();
  }

  @override
  void dispose() {
    if (settingsProvider.onAddPressed == _openAddDialog) {
      settingsProvider.setOnAddPressed(null);
    }
    super.dispose();
  }

  void _openAddDialog() {
    final isWeb = AppStyles.isWebScreen(context);
    if (isWeb) {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return const AddTaskType(
            editId: '0',
            isEdit: false,
            status: '',
          );
        },
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AddTaskTypeMobilePage(
            editId: '0',
            isEdit: false,
            status: '',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppStyles.isWebScreen(context);
    const double minContentWidth = 800.0;
    final settingsProvider = context.watch<SettingsFormBloc>();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: SizedBox(
            width: isWeb
                ? (constraints.maxWidth < minContentWidth
                    ? minContentWidth
                    : constraints.maxWidth)
                : constraints.maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The List
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: settingsProvider.taskType.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.surfaceSubtle!,
                    ),
                    itemBuilder: (context, index) {
                      final task = settingsProvider.taskType[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Task type badge – fixed min-width so names align
                            SizedBox(
                              width: 200,
                              child: _buildTaskTypeBadge(task.taskTypeName),
                            ),
                            // Department name – fixed width column
                            SizedBox(
                              width: 160,
                              child: Text(
                                task.departmentName ?? '',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.greyMid,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Description fills remaining space
                            if (task.description != null &&
                                task.description!.isNotEmpty)
                              Expanded(
                                child: Text(
                                  task.description!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.greyMid,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            else
                              const Expanded(child: SizedBox()),
                            _buildActionButtons(
                                context, settingsProvider, index),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTaskTypeBadge(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        name,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.ink,
        ),
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, SettingsFormBloc settingsProvider, int index) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (settingsProvider.menuIsEditMap[41] == 1)
          IconButton(
            onPressed: () {
              final isWeb = AppStyles.isWebScreen(context);
              if (isWeb) {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return AddTaskType(
                      editId: settingsProvider.taskType[index].taskTypeId
                          .toString(),
                      status: settingsProvider.taskType[index].taskTypeName,
                      isEdit: true,
                      taskType: settingsProvider.taskType[index],
                    );
                  },
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddTaskTypeMobilePage(
                      editId: settingsProvider.taskType[index].taskTypeId
                          .toString(),
                      status: settingsProvider.taskType[index].taskTypeName,
                      isEdit: true,
                      taskType: settingsProvider.taskType[index],
                    ),
                  ),
                );
              }
            },
            icon: Icon(Icons.edit_outlined,
                color: AppColors.primaryBlue, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            tooltip: 'Edit',
          ),
        const SizedBox(width: 8),
        if (settingsProvider.menuIsDeleteMap[41] == 1)
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Confirm Delete'),
                    content: const Text('Are you sure you want to delete?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          settingsProvider.deleteTaskType(
                            context,
                            settingsProvider.taskType[index].taskTypeId,
                          );
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
            icon:
                Icon(Icons.delete_outline, color: AppColors.textRed, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            visualDensity: VisualDensity.compact,
            tooltip: 'Delete',
          ),
      ],
    );
  }

  Future<dynamic> assignStatusDialog(BuildContext context) {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return ManageStatusWidget();
      },
    );
  }
}

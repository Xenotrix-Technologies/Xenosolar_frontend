import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/application/tasks/task_page_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/add_task_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_customer_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_user_list_model.dart';

part 'task_form_bloc.freezed.dart';

@freezed
sealed class TaskFormEvent with _$TaskFormEvent {
  const factory TaskFormEvent.refresh() = _Refresh;
}

@freezed
abstract class TaskFormState with _$TaskFormState {
  const factory TaskFormState({
    @Default(0) int revision,
  }) = _TaskFormState;
}

class TaskFormBloc extends Bloc<TaskFormEvent, TaskFormState> {
  final CustomerRepository _repository;
  final StorageService _storageService;

  TaskFormBloc(this._repository, this._storageService)
      : super(const TaskFormState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
  }

  void _notify() {
    if (!isClosed) {
      add(const TaskFormEvent.refresh());
    }
  }

  String customerId = '0';
  AddTaskModel addTaskModel = AddTaskModel(taskUser: []);

  final TextEditingController taskDescriptionController = TextEditingController();
  final TextEditingController taskChoosedateController = TextEditingController();
  final TextEditingController taskChoosetimeController = TextEditingController();
  final TextEditingController amcStatusNameController = TextEditingController();
  final TextEditingController taskTypeController = TextEditingController();
  final TextEditingController commissionController = TextEditingController();
  final TextEditingController assignWorkerController = TextEditingController();

  int? _selectedTaskType;
  int? get selectedTaskType => _selectedTaskType;

  String? _selectedTaskTypeName;
  String? get selectedTaskTypeName => _selectedTaskTypeName;

  int? _selectedAssignWorker;
  int? get selectedAssignWorker => _selectedAssignWorker;

  String _selectedAssignWorkerName = '';
  String get selectedAssignWorkerName => _selectedAssignWorkerName;

  int? _selectedAMCStatus;
  int? get selectedAMCStatus => _selectedAMCStatus;

  String? _selectedAMCStatusName;
  String? get selectedAMCStatusName => _selectedAMCStatusName;

  List<TaskUserListModel> _taskUsers = [];
  List<TaskUserListModel> get taskUsers => _taskUsers;

  void updateTaskType(int value, String taskTypeName) {
    _selectedTaskType = value;
    _selectedTaskTypeName = taskTypeName;
    _notify();
  }

  void updateAMCStatus(int value, String amcStatusName) {
    _selectedAMCStatus = value;
    _selectedAMCStatusName = amcStatusName;
    _notify();
  }

  void addAssignedWorker(UserInTaskModel user) {
    addTaskModel.taskUser ??= [];
    if (!addTaskModel.taskUser!
        .any((u) => u.userDetailsId == user.userDetailsId)) {
      addTaskModel.taskUser!.add(user);
      _selectedAssignWorker = user.userDetailsId;
      _selectedAssignWorkerName = user.userDetailsName ?? '';
      _notify();
    }
  }

  void removeAssignedWorker(UserInTaskModel user) {
    addTaskModel.taskUser
        ?.removeWhere((u) => u.userDetailsId == user.userDetailsId);
    if (_selectedAssignWorker == user.userDetailsId) {
      if (addTaskModel.taskUser?.isNotEmpty ?? false) {
        _selectedAssignWorker = addTaskModel.taskUser!.last.userDetailsId;
        _selectedAssignWorkerName =
            addTaskModel.taskUser!.last.userDetailsName ?? '';
      } else {
        _selectedAssignWorker = null;
        _selectedAssignWorkerName = '';
      }
    }
    _notify();
  }

  void clearTaskDetails() {
    _selectedTaskType = null;
    _selectedAssignWorker = null;
    taskDescriptionController.clear();
    taskChoosedateController.clear();
    taskChoosetimeController.clear();
    amcStatusNameController.clear();
    taskTypeController.clear();
    _selectedAssignWorkerName = '';
    _selectedAMCStatusName = null;
    _selectedAMCStatus = null;
    commissionController.clear();
    assignWorkerController.clear();
    addTaskModel.taskUser = [];
    _notify();
  }

  void setTaskEditDropDown(
    int taskTypeId,
    String taskTypeName,
    int toUserId,
    String toUserName,
    int taskStatusId,
    String taskStatusName,
  ) {
    _selectedTaskType = taskTypeId;
    _selectedAssignWorker = toUserId;
    _selectedAssignWorkerName = toUserName;
    _selectedTaskTypeName = taskTypeName;
    _selectedAMCStatus = taskStatusId;
    _selectedAMCStatusName = taskStatusName;
    _notify();
  }

  Future<void> getTaskUsers(int taskMasterId) async {
    _taskUsers = await _repository.getTaskUsers(taskMasterId);
    _notify();
  }

  Future<void> saveTask(
    String taskId,
    String taskMasterId,
    String taskType,
    String description,
    String date,
    String time,
    String assignedWorker,
    BuildContext context,
    bool isEdit,
    List<Map<String, String>>? audioFiles, {
    bool dismissDialog = true,
  }) async {
    try {
      if (!isEdit) {
        final existing = await _repository.getTaskList(customerId);
        final targetTaskTypeId = int.tryParse(taskType) ?? 0;
        final alreadyExists =
            existing.any((task) => task.taskTypeId == targetTaskTypeId);
        if (alreadyExists) {
          if (context.mounted) {
            showDialog(
              context: context,
              builder: (BuildContext ctx) {
                return AlertDialog(
                  title: const Text(
                    'Cannot save',
                    style: TextStyle(
                      color: AppColors.appViolet,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: const Text(
                    'This task type has already been created for this customer.',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          color: AppColors.appViolet,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          }
          return;
        }
      }

      String formattedDate = '';
      if (date.isNotEmpty) {
        DateTime parsedDate;
        try {
          parsedDate = DateFormat('dd MMM yyyy').parse(date);
        } catch (_) {
          parsedDate = DateTime.parse(date);
        }
        formattedDate = DateFormat('yyyy-MM-dd').format(parsedDate);
      }

      final userId = _storageService.userId;

      if (audioFiles != null && audioFiles.isNotEmpty) {
        addTaskModel.taskFiles = audioFiles
            .map((file) => TaskFile(
                  filePath: file['File_Path'],
                  fileName: file['File_Name'],
                  fileType: file['File_Type'],
                ))
            .toList();
      }
      addTaskModel.taskMasterId = int.tryParse(taskMasterId) ?? 0;
      addTaskModel.taskId = int.tryParse(taskId) ?? 0;
      addTaskModel.taskStatusId = _selectedAMCStatus ?? 1;
      addTaskModel.taskStatusName =
          (_selectedAMCStatusName != null && _selectedAMCStatusName!.isNotEmpty)
              ? _selectedAMCStatusName!
              : 'Not Started';
      addTaskModel.customerId = int.tryParse(customerId) ?? 0;
      addTaskModel.createdBy = int.tryParse(userId) ?? 0;
      if (formattedDate.isNotEmpty) {
        addTaskModel.taskDate = DateTime.parse(formattedDate);
      }
      addTaskModel.taskTypeId = int.tryParse(taskType) ?? 0;
      addTaskModel.taskTypeName = _selectedTaskTypeName.toString();
      addTaskModel.description = description;
      addTaskModel.taskTime = DateFormat('HH:mm').format(DateTime.now());
      addTaskModel.completionDate = '';
      addTaskModel.completionTime = '';
      addTaskModel.commissionNumber =
          int.tryParse(commissionController.text) ?? 0;

      final ok = await _repository.saveTask(addTaskModel.toJson());

      if (ok) {
        clearTaskDetails();
        if (context.mounted) {
          context.read<CustomerDetailsBloc>().add(LoadCustomerTasksEvent(customerId));
          if (isEdit) {
            context.read<CustomerDetailsBloc>().add(LoadTaskDetailsEvent(taskMasterId));
          }
          try {
            context.read<DashboardBloc>().add(const FetchTaskInfoDashboardEvent());
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(isEdit
                      ? 'Task edited successfully!'
                      : 'Task added successfully!'),
                ],
              ),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(10),
            ),
          );
          if (dismissDialog) {
            Navigator.pop(context);
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save task. Server Error.')),
          );
        }
      }
    } catch (e) {
      debugPrint('Exception occurred while saving task: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred while saving task')),
        );
      }
    }
  }

  Future<void> deleteTask(
    String taskId,
    String custId,
    BuildContext context,
  ) async {
    final ok = await _repository.deleteTask(taskId);
    if (ok && context.mounted) {
      context.read<CustomerDetailsBloc>().add(LoadCustomerTasksEvent(custId));
      try {
        await context.read<TaskPageBloc>().searchTaskByCustomer(context);
      } catch (_) {}
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete Task')),
      );
    }
  }

  @override
  Future<void> close() {
    taskDescriptionController.dispose();
    taskChoosedateController.dispose();
    taskChoosetimeController.dispose();
    amcStatusNameController.dispose();
    taskTypeController.dispose();
    commissionController.dispose();
    assignWorkerController.dispose();
    return super.close();
  }
}

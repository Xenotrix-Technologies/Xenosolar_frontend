import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/tasks/repositories/tasks_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_history_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/customer_task_month_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_summary_model.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

class SearchTasksEvent extends TaskEvent {
  final bool resetList;
  const SearchTasksEvent({this.resetList = true});
  @override
  List<Object?> get props => [resetList];
}

class SetTaskFiltersEvent extends TaskEvent {
  final String? search;
  final String? status;
  final String? toUserId;
  final String? fromDate;
  final String? toDate;
  final String? taskType;
  final String? enquiryFor;
  final String? entryType;
  const SetTaskFiltersEvent({
    this.search,
    this.status,
    this.toUserId,
    this.fromDate,
    this.toDate,
    this.taskType,
    this.enquiryFor,
    this.entryType,
  });
}

class ChangeTaskStatusEvent extends TaskEvent {
  final Map<String, dynamic> payload;
  const ChangeTaskStatusEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class SaveTaskDataEvent extends TaskEvent {
  final Map<String, dynamic> payload;
  const SaveTaskDataEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class LoadTaskSummaryEvent extends TaskEvent {
  final String fromDate;
  final String toDate;
  final int isDateCheck;
  const LoadTaskSummaryEvent({
    required this.fromDate,
    required this.toDate,
    required this.isDateCheck,
  });
  @override
  List<Object?> get props => [fromDate, toDate, isDateCheck];
}

class LoadCustomerTaskMonthEvent extends TaskEvent {
  final String fromDate;
  final String toDate;
  const LoadCustomerTaskMonthEvent({
    required this.fromDate,
    required this.toDate,
  });
  @override
  List<Object?> get props => [fromDate, toDate];
}

class TaskState extends Equatable {
  final bool isLoading;
  final bool isActionLoading;
  final List<TaskReportModel> taskList;
  final int totalCount;
  final int pageIndex;
  final int pageSize;
  final String search;
  final String status;
  final String toUserId;
  final String fromDate;
  final String toDate;
  final String taskType;
  final String enquiryFor;
  final String entryType;
  final int orderBy;
  final String sortOrder;
  final List<TaskHistoryModel> taskHistory;
  final List<TaskFlowModel> taskFlows;
  final List<TaskSummaryModel> taskSummary;
  final List<CustomerTaskMonthModel> customerTaskMonths;
  final String? errorMessage;

  const TaskState({
    this.isLoading = false,
    this.isActionLoading = false,
    this.taskList = const [],
    this.totalCount = 0,
    this.pageIndex = 1,
    this.pageSize = 20,
    this.search = '',
    this.status = '0',
    this.toUserId = '0',
    this.fromDate = '',
    this.toDate = '',
    this.taskType = '0',
    this.enquiryFor = '0',
    this.entryType = '',
    this.orderBy = 0,
    this.sortOrder = 'DESC',
    this.taskHistory = const [],
    this.taskFlows = const [],
    this.taskSummary = const [],
    this.customerTaskMonths = const [],
    this.errorMessage,
  });

  TaskState copyWith({
    bool? isLoading,
    bool? isActionLoading,
    List<TaskReportModel>? taskList,
    int? totalCount,
    int? pageIndex,
    int? pageSize,
    String? search,
    String? status,
    String? toUserId,
    String? fromDate,
    String? toDate,
    String? taskType,
    String? enquiryFor,
    String? entryType,
    int? orderBy,
    String? sortOrder,
    List<TaskHistoryModel>? taskHistory,
    List<TaskFlowModel>? taskFlows,
    List<TaskSummaryModel>? taskSummary,
    List<CustomerTaskMonthModel>? customerTaskMonths,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TaskState(
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      taskList: taskList ?? this.taskList,
      totalCount: totalCount ?? this.totalCount,
      pageIndex: pageIndex ?? this.pageIndex,
      pageSize: pageSize ?? this.pageSize,
      search: search ?? this.search,
      status: status ?? this.status,
      toUserId: toUserId ?? this.toUserId,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      taskType: taskType ?? this.taskType,
      enquiryFor: enquiryFor ?? this.enquiryFor,
      entryType: entryType ?? this.entryType,
      orderBy: orderBy ?? this.orderBy,
      sortOrder: sortOrder ?? this.sortOrder,
      taskHistory: taskHistory ?? this.taskHistory,
      taskFlows: taskFlows ?? this.taskFlows,
      taskSummary: taskSummary ?? this.taskSummary,
      customerTaskMonths: customerTaskMonths ?? this.customerTaskMonths,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isActionLoading,
        taskList,
        totalCount,
        pageIndex,
        pageSize,
        search,
        status,
        toUserId,
        fromDate,
        toDate,
        taskType,
        enquiryFor,
        entryType,
        orderBy,
        sortOrder,
        taskHistory,
        taskFlows,
        taskSummary,
        customerTaskMonths,
        errorMessage,
      ];
}

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TasksRepository _repository;
  final StorageService _storageService;

  TaskBloc(this._repository, this._storageService) : super(const TaskState()) {
    on<SearchTasksEvent>(_onSearchTasks);
    on<SetTaskFiltersEvent>(_onSetFilters);
    on<ChangeTaskStatusEvent>(_onChangeStatus);
    on<SaveTaskDataEvent>(_onSaveTaskData);
    on<LoadTaskSummaryEvent>(_onLoadTaskSummary);
    on<LoadCustomerTaskMonthEvent>(_onLoadCustomerTaskMonth);
  }

  Future<void> _onSearchTasks(
    SearchTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    final page = event.resetList ? 1 : state.pageIndex;
    emit(state.copyWith(isLoading: true, pageIndex: page, clearError: true));
    try {
      final isDate =
          (state.fromDate.isNotEmpty || state.toDate.isNotEmpty) ? '1' : '0';
      final result = await _repository.searchTaskByCustomer(
        search: state.search,
        status: state.status,
        toUserId: state.toUserId,
        isDate: isDate,
        fromDate: state.fromDate,
        toDate: state.toDate,
        taskType: state.taskType,
        enquiryFor: state.enquiryFor,
        pageIndex: page,
        pageSize: state.pageSize,
        orderBy: state.orderBy,
        sortOrder: state.sortOrder,
        entryType: state.entryType,
      );
      final updated = event.resetList
          ? result.items
          : <TaskReportModel>[...state.taskList, ...result.items];
      emit(state.copyWith(
        isLoading: false,
        taskList: updated,
        totalCount: result.totalCount,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onSetFilters(SetTaskFiltersEvent event, Emitter<TaskState> emit) {
    emit(state.copyWith(
      search: event.search,
      status: event.status,
      toUserId: event.toUserId,
      fromDate: event.fromDate,
      toDate: event.toDate,
      taskType: event.taskType,
      enquiryFor: event.enquiryFor,
      entryType: event.entryType,
    ));
  }

  Future<void> _onChangeStatus(
    ChangeTaskStatusEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true));
    await _repository.changeTaskStatus(event.payload);
    emit(state.copyWith(isActionLoading: false));
    await _onSearchTasks(const SearchTasksEvent(), emit);
  }

  Future<void> _onSaveTaskData(
    SaveTaskDataEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isActionLoading: true));
    await _repository.saveTaskData(event.payload);
    emit(state.copyWith(isActionLoading: false));
    await _onSearchTasks(const SearchTasksEvent(), emit);
  }

  Future<void> _onLoadTaskSummary(
    LoadTaskSummaryEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getTaskSummary(
      fromDate: event.fromDate,
      toDate: event.toDate,
      isDateCheck: event.isDateCheck,
      loginUserId: _storageService.userId,
    );
    emit(state.copyWith(isLoading: false, taskSummary: list));
  }

  Future<void> _onLoadCustomerTaskMonth(
    LoadCustomerTaskMonthEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getCustomerTaskMonth(
      fromDate: event.fromDate,
      toDate: event.toDate,
    );
    emit(state.copyWith(isLoading: false, customerTaskMonths: list));
  }
}

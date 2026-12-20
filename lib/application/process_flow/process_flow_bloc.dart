import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/process_flow/repositories/process_flow_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/models/process_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_type_model.dart';

abstract class ProcessFlowEvent extends Equatable {
  const ProcessFlowEvent();
  @override
  List<Object?> get props => [];
}

class LoadProcessFlowsEvent extends ProcessFlowEvent {
  const LoadProcessFlowsEvent();
}

class LoadProcessFlowDropdownsEvent extends ProcessFlowEvent {
  const LoadProcessFlowDropdownsEvent();
}

class LoadTaskTypeByDepartmentEvent extends ProcessFlowEvent {
  final int departmentId;
  const LoadTaskTypeByDepartmentEvent(this.departmentId);
  @override
  List<Object?> get props => [departmentId];
}

class SaveProcessFlowEvent extends ProcessFlowEvent {
  final Map<String, dynamic> payload;
  const SaveProcessFlowEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteProcessFlowEvent extends ProcessFlowEvent {
  final int flowId;
  const DeleteProcessFlowEvent(this.flowId);
  @override
  List<Object?> get props => [flowId];
}

class ProcessFlowState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final List<ProcessFlowModel> flows;
  final List<TaskTypeModel> departmentTaskTypes;
  final dynamic dropdownData;
  final String? message;
  final bool? lastSaveSuccess;

  const ProcessFlowState({
    this.isLoading = false,
    this.isSaving = false,
    this.flows = const [],
    this.departmentTaskTypes = const [],
    this.dropdownData,
    this.message,
    this.lastSaveSuccess,
  });

  ProcessFlowState copyWith({
    bool? isLoading,
    bool? isSaving,
    List<ProcessFlowModel>? flows,
    List<TaskTypeModel>? departmentTaskTypes,
    dynamic dropdownData,
    String? message,
    bool clearMessage = false,
    bool? lastSaveSuccess,
  }) {
    return ProcessFlowState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      flows: flows ?? this.flows,
      departmentTaskTypes: departmentTaskTypes ?? this.departmentTaskTypes,
      dropdownData: dropdownData ?? this.dropdownData,
      message: clearMessage ? null : (message ?? this.message),
      lastSaveSuccess: lastSaveSuccess ?? this.lastSaveSuccess,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        flows,
        departmentTaskTypes,
        dropdownData,
        message,
        lastSaveSuccess,
      ];
}

class ProcessFlowBloc extends Bloc<ProcessFlowEvent, ProcessFlowState> {
  final ProcessFlowRepository _repository;

  ProcessFlowBloc(this._repository) : super(const ProcessFlowState()) {
    on<LoadProcessFlowsEvent>(_onLoadFlows);
    on<LoadProcessFlowDropdownsEvent>(_onLoadDropdowns);
    on<LoadTaskTypeByDepartmentEvent>(_onLoadTaskTypes);
    on<SaveProcessFlowEvent>(_onSave);
    on<DeleteProcessFlowEvent>(_onDelete);
  }

  Future<void> _onLoadFlows(
      LoadProcessFlowsEvent e, Emitter<ProcessFlowState> emit) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    final list = await _repository.getAllProcessFlows();
    emit(state.copyWith(isLoading: false, flows: list));
  }

  Future<void> _onLoadDropdowns(
      LoadProcessFlowDropdownsEvent e, Emitter<ProcessFlowState> emit) async {
    final data = await _repository.getProcessFlowDropdownData();
    emit(state.copyWith(dropdownData: data));
  }

  Future<void> _onLoadTaskTypes(
      LoadTaskTypeByDepartmentEvent e, Emitter<ProcessFlowState> emit) async {
    final list = await _repository.getTaskTypeByDepartment(e.departmentId);
    emit(state.copyWith(departmentTaskTypes: list));
  }

  Future<void> _onSave(
      SaveProcessFlowEvent e, Emitter<ProcessFlowState> emit) async {
    emit(state.copyWith(isSaving: true, clearMessage: true));
    final (ok, msg) = await _repository.saveProcessFlow(e.payload);
    final list = ok ? await _repository.getAllProcessFlows() : state.flows;
    emit(state.copyWith(
      isSaving: false,
      flows: list,
      lastSaveSuccess: ok,
      message: msg,
    ));
  }

  Future<void> _onDelete(
      DeleteProcessFlowEvent e, Emitter<ProcessFlowState> emit) async {
    final ok = await _repository.deleteProcessFlowById(e.flowId);
    if (ok) {
      final list = await _repository.getAllProcessFlows();
      emit(state.copyWith(flows: list));
    }
  }
}

import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/forms/repositories/forms_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';

abstract class FormSettingsEvent extends Equatable {
  const FormSettingsEvent();
  @override
  List<Object?> get props => [];
}

class FetchAvailableFieldsEvent extends FormSettingsEvent {
  const FetchAvailableFieldsEvent();
}

class FetchFormsEvent extends FormSettingsEvent {
  final String name;
  const FetchFormsEvent({this.name = ''});
  @override
  List<Object?> get props => [name];
}

class SaveFormEvent extends FormSettingsEvent {
  final Map<String, dynamic> payload;
  const SaveFormEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class LoadCustomerFormDataEvent extends FormSettingsEvent {
  final String customerId;
  final String? taskTypeId;
  final String? taskId;
  const LoadCustomerFormDataEvent({
    required this.customerId,
    this.taskTypeId,
    this.taskId,
  });
  @override
  List<Object?> get props => [customerId, taskTypeId, taskId];
}

class SaveTaskFormDataEvent extends FormSettingsEvent {
  final Map<String, dynamic> payload;
  const SaveTaskFormDataEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class SetFormSearchQueryEvent extends FormSettingsEvent {
  final String query;
  const SetFormSearchQueryEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class FormSettingsState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final List<DepartmentModel> departments;
  final List<CustomFieldModel> availableFields;
  final List<FormModel> forms;
  final dynamic customerFormData;
  final int? lastSavedFormDataId;
  final Uint8List? lastPdfBytes;
  final String searchQuery;

  List<FormModel> get filteredForms {
    if (searchQuery.trim().isEmpty) return forms;
    final q = searchQuery.toLowerCase();
    return forms
        .where((f) =>
            f.name.toLowerCase().contains(q) ||
            f.department.toLowerCase().contains(q) ||
            f.taskType.toLowerCase().contains(q))
        .toList();
  }

  const FormSettingsState({
    this.isLoading = false,
    this.isSaving = false,
    this.departments = const [],
    this.availableFields = const [],
    this.forms = const [],
    this.customerFormData,
    this.lastSavedFormDataId,
    this.lastPdfBytes,
    this.searchQuery = '',
  });

  FormSettingsState copyWith({
    bool? isLoading,
    bool? isSaving,
    List<DepartmentModel>? departments,
    List<CustomFieldModel>? availableFields,
    List<FormModel>? forms,
    dynamic customerFormData,
    int? lastSavedFormDataId,
    Uint8List? lastPdfBytes,
    String? searchQuery,
  }) {
    return FormSettingsState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      departments: departments ?? this.departments,
      availableFields: availableFields ?? this.availableFields,
      forms: forms ?? this.forms,
      customerFormData: customerFormData ?? this.customerFormData,
      lastSavedFormDataId: lastSavedFormDataId ?? this.lastSavedFormDataId,
      lastPdfBytes: lastPdfBytes ?? this.lastPdfBytes,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        departments,
        availableFields,
        forms,
        customerFormData,
        lastSavedFormDataId,
        lastPdfBytes,
        searchQuery,
      ];
}

class FormSettingsBloc extends Bloc<FormSettingsEvent, FormSettingsState> {
  final FormsRepository _repository;

  FormSettingsBloc(this._repository) : super(const FormSettingsState()) {
    on<FetchAvailableFieldsEvent>(_onFetchAvailableFields);
    on<FetchFormsEvent>(_onFetchForms);
    on<SetFormSearchQueryEvent>((e, emit) => emit(state.copyWith(searchQuery: e.query)));
    on<SaveFormEvent>(_onSaveForm);
    on<LoadCustomerFormDataEvent>(_onLoadCustomerFormData);
    on<SaveTaskFormDataEvent>(_onSaveTaskFormData);
  }

  Future<void> _onFetchAvailableFields(
      FetchAvailableFieldsEvent e, Emitter<FormSettingsState> emit) async {
    final fields = await _repository.getAvailableFields();
    final depts = await _repository.searchDepartments();
    emit(state.copyWith(availableFields: fields, departments: depts));
  }

  Future<void> _onFetchForms(
      FetchFormsEvent e, Emitter<FormSettingsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.fetchForms(name: e.name);
    emit(state.copyWith(isLoading: false, forms: list));
  }

  Future<void> _onSaveForm(
      SaveFormEvent e, Emitter<FormSettingsState> emit) async {
    emit(state.copyWith(isSaving: true));
    await _repository.saveForm(e.payload);
    final list = await _repository.fetchForms();
    emit(state.copyWith(isSaving: false, forms: list));
  }

  Future<void> _onLoadCustomerFormData(
      LoadCustomerFormDataEvent e, Emitter<FormSettingsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final data = await _repository.getFormDataByCustomer(
      customerId: e.customerId,
      taskTypeId: e.taskTypeId,
      taskId: e.taskId,
    );
    emit(state.copyWith(isLoading: false, customerFormData: data));
  }

  Future<void> _onSaveTaskFormData(
      SaveTaskFormDataEvent e, Emitter<FormSettingsState> emit) async {
    emit(state.copyWith(isSaving: true));
    final id = await _repository.saveTaskFormData(e.payload);
    emit(state.copyWith(isSaving: false, lastSavedFormDataId: id));
  }
}

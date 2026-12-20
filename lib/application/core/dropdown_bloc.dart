import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/dropdown_repository.dart';

abstract class DropDownEvent extends Equatable {
  const DropDownEvent();
  @override
  List<Object?> get props => [];
}

class LoadEnquirySourcesEvent extends DropDownEvent {
  final bool fetchUserSpecific;
  const LoadEnquirySourcesEvent({this.fetchUserSpecific = false});
  @override
  List<Object?> get props => [fetchUserSpecific];
}

class LoadEnquiryForEvent extends DropDownEvent {
  final bool fetchUserSpecific;
  const LoadEnquiryForEvent({this.fetchUserSpecific = false});
  @override
  List<Object?> get props => [fetchUserSpecific];
}

class LoadUserDetailsEvent extends DropDownEvent {
  const LoadUserDetailsEvent();
}

class LoadFollowUpStatusEvent extends DropDownEvent {
  final String viewId;
  const LoadFollowUpStatusEvent(this.viewId);
  @override
  List<Object?> get props => [viewId];
}

class LoadAllFollowUpStatusEvent extends DropDownEvent {
  final String viewId;
  const LoadAllFollowUpStatusEvent(this.viewId);
  @override
  List<Object?> get props => [viewId];
}

class LoadFollowUpStatusCustomerEvent extends DropDownEvent {
  const LoadFollowUpStatusCustomerEvent();
}

class LoadTaskTypesEvent extends DropDownEvent {
  final String enquiryForId;
  const LoadTaskTypesEvent({this.enquiryForId = '0'});
  @override
  List<Object?> get props => [enquiryForId];
}

class LoadAmcStatusesEvent extends DropDownEvent {
  const LoadAmcStatusesEvent();
}

class LoadDocumentTypesEvent extends DropDownEvent {
  final String searchQuery;
  const LoadDocumentTypesEvent({this.searchQuery = ''});
  @override
  List<Object?> get props => [searchQuery];
}

class LoadLocationsEvent extends DropDownEvent {
  const LoadLocationsEvent();
}

class LoadDistrictsEvent extends DropDownEvent {
  const LoadDistrictsEvent();
}

class LoadAmcDurationsEvent extends DropDownEvent {
  const LoadAmcDurationsEvent();
}

class LoadAmcIntervalsEvent extends DropDownEvent {
  const LoadAmcIntervalsEvent();
}

class SelectAmcIntervalEvent extends DropDownEvent {
  final int intervalId;
  const SelectAmcIntervalEvent(this.intervalId);
  @override
  List<Object?> get props => [intervalId];
}

class SelectAmcDurationEvent extends DropDownEvent {
  final int durationId;
  const SelectAmcDurationEvent(this.durationId);
  @override
  List<Object?> get props => [durationId];
}

class FilterStaffEvent extends DropDownEvent {
  final String query;
  const FilterStaffEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class FilterStaffByBranchDeptEvent extends DropDownEvent {
  final int? branchId;
  final int? departmentId;
  const FilterStaffByBranchDeptEvent({this.branchId, this.departmentId});
  @override
  List<Object?> get props => [branchId, departmentId];
}

class FilterEnquiryForByCategoryEvent extends DropDownEvent {
  final int sourceCategoryId;
  const FilterEnquiryForByCategoryEvent(this.sourceCategoryId);
  @override
  List<Object?> get props => [sourceCategoryId];
}

class ResetDropDownValuesEvent extends DropDownEvent {
  const ResetDropDownValuesEvent();
}

class SetSelectedUserIdEvent extends DropDownEvent {
  final int? userId;
  const SetSelectedUserIdEvent(this.userId);
  @override
  List<Object?> get props => [userId];
}

class DropDownState extends Equatable {
  final List<EnquirySourceItem> enquiryData;
  final List<EnquiryForItem> enquiryForList;
  final List<EnquiryForItem> filteredEnquiryForData;
  final List<FollowUpStatusItem> followUpStatusList;
  final List<UserDetailItem> searchUserDetails;
  final List<UserDetailItem> filteredStaffData;
  final List<LeadStatusItem> followUpData;
  final List<TaskTypeItem> taskType;
  final List<AmcStatusItem> amcStatus;
  final List<DocumentTypeItem> documentType;
  final List<LocationItem> locationList;
  final List<DistrictItem> districtList;
  final List<DurationItem> amcDuration;
  final List<IntervalItem> amcInterval;

  final int? selectedSourceId;
  final int? selectedEnquirySourceId;
  final int? selectedDistrictId;
  final String selectedDistrictName;
  final int? selectedLocationId;
  final int? amcPeriodIntervalId;
  final int? amcTotalDurationId;
  final int? selectedUserId;
  final int? selectedStatusId;

  const DropDownState({
    this.enquiryData = const [],
    this.enquiryForList = const [],
    this.filteredEnquiryForData = const [],
    this.followUpStatusList = const [],
    this.searchUserDetails = const [],
    this.filteredStaffData = const [],
    this.followUpData = const [],
    this.taskType = const [],
    this.amcStatus = const [],
    this.documentType = const [],
    this.locationList = const [],
    this.districtList = const [],
    this.amcDuration = const [],
    this.amcInterval = const [],
    this.selectedSourceId,
    this.selectedEnquirySourceId,
    this.selectedDistrictId,
    this.selectedDistrictName = '',
    this.selectedLocationId,
    this.amcPeriodIntervalId,
    this.amcTotalDurationId,
    this.selectedUserId,
    this.selectedStatusId,
  });

  String getEnquiryForNameById(int id, String fallback) {
    if (id <= 0) return fallback;
    try {
      final item =
          enquiryForList.firstWhere((element) => element.enquiryForId == id);
      return item.enquiryForName.isNotEmpty ? item.enquiryForName : fallback;
    } catch (_) {
      return fallback;
    }
  }

  String getEnquirySourceNameById(int id, String fallback) {
    if (id <= 0) return fallback;
    try {
      final item =
          enquiryData.firstWhere((element) => element.enquirySourceId == id);
      return item.enquirySourceName.isNotEmpty
          ? item.enquirySourceName
          : fallback;
    } catch (_) {
      return fallback;
    }
  }

  DropDownState copyWith({
    List<EnquirySourceItem>? enquiryData,
    List<EnquiryForItem>? enquiryForList,
    List<EnquiryForItem>? filteredEnquiryForData,
    List<FollowUpStatusItem>? followUpStatusList,
    List<UserDetailItem>? searchUserDetails,
    List<UserDetailItem>? filteredStaffData,
    List<LeadStatusItem>? followUpData,
    List<TaskTypeItem>? taskType,
    List<AmcStatusItem>? amcStatus,
    List<DocumentTypeItem>? documentType,
    List<LocationItem>? locationList,
    List<DistrictItem>? districtList,
    List<DurationItem>? amcDuration,
    List<IntervalItem>? amcInterval,
    int? selectedSourceId,
    int? selectedEnquirySourceId,
    int? selectedDistrictId,
    String? selectedDistrictName,
    int? selectedLocationId,
    int? amcPeriodIntervalId,
    int? amcTotalDurationId,
    int? selectedUserId,
    int? selectedStatusId,
  }) {
    return DropDownState(
      enquiryData: enquiryData ?? this.enquiryData,
      enquiryForList: enquiryForList ?? this.enquiryForList,
      filteredEnquiryForData:
          filteredEnquiryForData ?? this.filteredEnquiryForData,
      followUpStatusList: followUpStatusList ?? this.followUpStatusList,
      searchUserDetails: searchUserDetails ?? this.searchUserDetails,
      filteredStaffData: filteredStaffData ?? this.filteredStaffData,
      followUpData: followUpData ?? this.followUpData,
      taskType: taskType ?? this.taskType,
      amcStatus: amcStatus ?? this.amcStatus,
      documentType: documentType ?? this.documentType,
      locationList: locationList ?? this.locationList,
      districtList: districtList ?? this.districtList,
      amcDuration: amcDuration ?? this.amcDuration,
      amcInterval: amcInterval ?? this.amcInterval,
      selectedSourceId: selectedSourceId ?? this.selectedSourceId,
      selectedEnquirySourceId:
          selectedEnquirySourceId ?? this.selectedEnquirySourceId,
      selectedDistrictId: selectedDistrictId ?? this.selectedDistrictId,
      selectedDistrictName: selectedDistrictName ?? this.selectedDistrictName,
      selectedLocationId: selectedLocationId ?? this.selectedLocationId,
      amcPeriodIntervalId: amcPeriodIntervalId ?? this.amcPeriodIntervalId,
      amcTotalDurationId: amcTotalDurationId ?? this.amcTotalDurationId,
      selectedUserId: selectedUserId ?? this.selectedUserId,
      selectedStatusId: selectedStatusId ?? this.selectedStatusId,
    );
  }

  @override
  List<Object?> get props => [
        enquiryData,
        enquiryForList,
        filteredEnquiryForData,
        followUpStatusList,
        searchUserDetails,
        filteredStaffData,
        followUpData,
        taskType,
        amcStatus,
        documentType,
        locationList,
        districtList,
        amcDuration,
        amcInterval,
        selectedSourceId,
        selectedEnquirySourceId,
        selectedDistrictId,
        selectedDistrictName,
        selectedLocationId,
        amcPeriodIntervalId,
        amcTotalDurationId,
        selectedUserId,
        selectedStatusId,
      ];
}

class DropDownBloc extends Bloc<DropDownEvent, DropDownState> {
  final DropDownRepository _repository;

  DropDownBloc(this._repository) : super(const DropDownState()) {
    on<LoadEnquirySourcesEvent>(_onLoadEnquirySources);
    on<LoadEnquiryForEvent>(_onLoadEnquiryFor);
    on<LoadUserDetailsEvent>(_onLoadUserDetails);
    on<LoadFollowUpStatusEvent>(_onLoadFollowUpStatus);
    on<LoadAllFollowUpStatusEvent>(_onLoadAllFollowUpStatus);
    on<LoadFollowUpStatusCustomerEvent>(_onLoadFollowUpStatusCustomer);
    on<LoadTaskTypesEvent>(_onLoadTaskTypes);
    on<LoadAmcStatusesEvent>(_onLoadAmcStatuses);
    on<LoadDocumentTypesEvent>(_onLoadDocumentTypes);
    on<LoadLocationsEvent>(_onLoadLocations);
    on<LoadDistrictsEvent>(_onLoadDistricts);
    on<LoadAmcDurationsEvent>(_onLoadAmcDurations);
    on<LoadAmcIntervalsEvent>(_onLoadAmcIntervals);
    on<SelectAmcIntervalEvent>((e, emit) =>
        emit(state.copyWith(amcPeriodIntervalId: e.intervalId)));
    on<SelectAmcDurationEvent>((e, emit) =>
        emit(state.copyWith(amcTotalDurationId: e.durationId)));
    on<FilterStaffEvent>(_onFilterStaff);
    on<FilterStaffByBranchDeptEvent>(_onFilterStaffByBranchDept);
    on<FilterEnquiryForByCategoryEvent>(_onFilterEnquiryForByCategory);
    on<ResetDropDownValuesEvent>(_onResetValues);
    on<SetSelectedUserIdEvent>(
        (e, emit) => emit(state.copyWith(selectedUserId: e.userId)));
  }

  Future<void> _onLoadEnquirySources(
    LoadEnquirySourcesEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getEnquirySources(
        fetchUserSpecific: event.fetchUserSpecific,
      );
      emit(state.copyWith(enquiryData: list));
    } catch (_) {}
  }

  Future<void> _onLoadEnquiryFor(
    LoadEnquiryForEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getEnquiryForList(
        fetchUserSpecific: event.fetchUserSpecific,
      );
      emit(state.copyWith(enquiryForList: list, filteredEnquiryForData: list));
    } catch (_) {}
  }

  Future<void> _onLoadUserDetails(
    LoadUserDetailsEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getUserDetails();
      emit(state.copyWith(searchUserDetails: list, filteredStaffData: list));
    } catch (_) {}
  }

  Future<void> _onLoadFollowUpStatus(
    LoadFollowUpStatusEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getFollowUpStatus(event.viewId);
      emit(state.copyWith(followUpData: list));
    } catch (_) {}
  }

  Future<void> _onLoadAllFollowUpStatus(
    LoadAllFollowUpStatusEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getAllFollowUpStatus(event.viewId);
      emit(state.copyWith(followUpStatusList: list));
    } catch (_) {}
  }

  Future<void> _onLoadFollowUpStatusCustomer(
    LoadFollowUpStatusCustomerEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getFollowUpStatusCustomer();
      emit(state.copyWith(followUpStatusList: list));
    } catch (_) {}
  }

  Future<void> _onLoadTaskTypes(
    LoadTaskTypesEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list =
          await _repository.getTaskTypes(enquiryForId: event.enquiryForId);
      emit(state.copyWith(taskType: list));
    } catch (_) {}
  }

  Future<void> _onLoadAmcStatuses(
    LoadAmcStatusesEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getAmcStatuses();
      emit(state.copyWith(amcStatus: list));
    } catch (_) {}
  }

  Future<void> _onLoadDocumentTypes(
    LoadDocumentTypesEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list =
          await _repository.getDocumentTypes(searchQuery: event.searchQuery);
      emit(state.copyWith(documentType: list));
    } catch (_) {}
  }

  Future<void> _onLoadLocations(
    LoadLocationsEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getLocations();
      emit(state.copyWith(locationList: list));
    } catch (_) {}
  }

  Future<void> _onLoadDistricts(
    LoadDistrictsEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getDistricts();
      emit(state.copyWith(districtList: list));
    } catch (_) {}
  }

  Future<void> _onLoadAmcDurations(
    LoadAmcDurationsEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getAmcDurations();
      emit(state.copyWith(amcDuration: list));
    } catch (_) {}
  }

  Future<void> _onLoadAmcIntervals(
    LoadAmcIntervalsEvent event,
    Emitter<DropDownState> emit,
  ) async {
    try {
      final list = await _repository.getAmcIntervals();
      emit(state.copyWith(amcInterval: list));
    } catch (_) {}
  }

  void _onFilterStaff(
    FilterStaffEvent event,
    Emitter<DropDownState> emit,
  ) {
    final q = event.query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? state.searchUserDetails
        : state.searchUserDetails
            .where((u) => u.userDetailsName.toLowerCase().contains(q))
            .toList();
    emit(state.copyWith(filteredStaffData: filtered));
  }

  void _onFilterStaffByBranchDept(
    FilterStaffByBranchDeptEvent event,
    Emitter<DropDownState> emit,
  ) {
    final filtered = state.searchUserDetails.where((u) {
      final branchMatch = event.branchId == null ||
          event.branchId == 0 ||
          u.branchId == event.branchId.toString();
      final deptMatch = event.departmentId == null ||
          event.departmentId == 0 ||
          u.departmentId == event.departmentId.toString();
      return branchMatch && deptMatch;
    }).toList();
    emit(state.copyWith(filteredStaffData: filtered));
  }

  void _onFilterEnquiryForByCategory(
    FilterEnquiryForByCategoryEvent event,
    Emitter<DropDownState> emit,
  ) {
    final filtered = state.enquiryForList
        .where((e) => e.sourceCategoryId == event.sourceCategoryId)
        .toList();
    emit(state.copyWith(filteredEnquiryForData: filtered));
  }

  void _onResetValues(
    ResetDropDownValuesEvent event,
    Emitter<DropDownState> emit,
  ) {
    emit(const DropDownState());
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/leads/leads_state.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

class LeadsBloc extends Bloc<LeadsEvent, LeadsState> {
  final LeadsRepository _repository;
  final StorageService _storageService;

  LeadsBloc(this._repository, this._storageService)
      : super(const LeadsState()) {
    on<SearchLeadsEvent>(_onSearchLeads);
    on<LoadMoreLeadsEvent>(_onLoadMoreLeads);
    on<FetchNextLeadsPageEvent>(_onFetchNextPage);
    on<FetchPreviousLeadsPageEvent>(_onFetchPreviousPage);
    on<SetLeadSearchCriteriaEvent>(_onSetSearchCriteria);
    on<ToggleLeadFilterVisibilityEvent>(_onToggleFilterVisibility);
    on<ClearLeadFiltersEvent>(_onClearFilters);
    on<ToggleLeadStatusFilterEvent>(_onToggleStatusFilter);
    on<ToggleLeadUserFilterEvent>(_onToggleUserFilter);
    on<ToggleLeadEnquirySourceFilterEvent>(_onToggleEnquirySourceFilter);
    on<SetLeadEnquiryForFilterEvent>(_onSetEnquiryForFilter);
    on<SetLeadSortEvent>(_onSetSort);
    on<ToggleLeadSortOrderEvent>(_onToggleSortOrder);
    on<SelectLeadDateFilterOptionEvent>(_onSelectDateFilterOption);
    on<SetLeadDateFilterTitleEvent>(_onSetDateFilterTitle);
    on<SetLeadFromDateEvent>(_onSetFromDate);
    on<SetLeadToDateEvent>(_onSetToDate);
    on<ToggleLeadExpansionEvent>(_onToggleExpansion);
    on<ResetLeadExpansionEvent>(_onResetExpansion);
    on<SetSelectedCustomerIdEvent>(_onSetCustomerId);
    on<SaveLeadEvent>(_onSaveLead);
    on<SaveFollowUpEvent>(_onSaveFollowUp);
    on<DeleteLeadEvent>(_onDeleteLead);
    on<ConvertLeadEvent>(_onConvertLead);
    on<LoadLeadCustomFieldsByStatusEvent>(_onLoadCustomFieldsByStatus);
    on<LoadLeadCustomFieldsByEnquiryForEvent>(_onLoadCustomFieldsByEnquiryFor);
    on<LoadLeadDropdownsEvent>(_onLoadLeadDropdowns);
    on<BulkImportLeadsEvent>(_onBulkImport);
  }

  Future<void> _onSearchLeads(
    SearchLeadsEvent event,
    Emitter<LeadsState> emit,
  ) async {
    final start = event.resetList ? 1 : state.startLimit;
    final end = event.resetList ? state.pageSize : state.endLimit;

    emit(state.copyWith(
      isLoading: true,
      actionStatus:
          (!event.isSilent && !event.isPagination && !event.isWebPagination)
              ? LeadsActionStatus.loading
              : LeadsActionStatus.idle,
      startLimit: start,
      endLimit: end,
      clearError: true,
    ));

    try {
      final loginUserId = int.tryParse(_storageService.userId) ?? 0;
      final isDate =
          (state.fromDateS.isEmpty && state.toDateS.isEmpty) ? '0' : '1';
      final statusStr = (state.status.isEmpty || state.status == 'null')
          ? '0'
          : state.status;
      final enqForStr =
          (state.enquiryForS.isEmpty || state.enquiryForS == 'null')
              ? '0'
              : state.enquiryForS;

      final result = await _repository.searchLeads(
        search: state.search,
        isDate: isDate,
        fromDate: state.fromDateS,
        toDate: state.toDateS,
        toUserId: state.selectedUserIds.join(','),
        loginUserId: loginUserId,
        status: statusStr,
        startLimit: start,
        endLimit: end,
        enquiryFor: enqForStr,
        enquirySourceIds: state.selectedEnquirySourceIds.join(','),
        leadId: state.leadId,
        orderBy: state.selectedSortOption,
        sortOrder: state.sortOrder,
        entryType: state.entryType,
      );

      final updatedList = event.resetList
          ? result.items
          : <SearchLeadModel>[...state.leadData, ...result.items];

      emit(state.copyWith(
        isLoading: false,
        actionStatus: LeadsActionStatus.success,
        leadData: updatedList,
        totalCount: result.totalCount,
        hasMoreData: updatedList.length < result.totalCount,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        actionStatus: LeadsActionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadMoreLeads(
    LoadMoreLeadsEvent event,
    Emitter<LeadsState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMoreData) return;
    final nextStart = state.endLimit + 1;
    final nextEnd = state.endLimit + state.pageSize;
    emit(state.copyWith(
      isLoadingMore: true,
      startLimit: nextStart,
      endLimit: nextEnd,
    ));
    await _onSearchLeads(
      const SearchLeadsEvent(isPagination: true, resetList: false),
      emit,
    );
    emit(state.copyWith(isLoadingMore: false));
  }

  Future<void> _onFetchNextPage(
    FetchNextLeadsPageEvent event,
    Emitter<LeadsState> emit,
  ) async {
    if (state.endLimit >= state.totalCount) return;
    emit(state.copyWith(
      startLimit: state.startLimit + state.pageSize,
      endLimit: state.endLimit + state.pageSize,
    ));
    await _onSearchLeads(
      const SearchLeadsEvent(isWebPagination: true, resetList: false),
      emit,
    );
  }

  Future<void> _onFetchPreviousPage(
    FetchPreviousLeadsPageEvent event,
    Emitter<LeadsState> emit,
  ) async {
    if (state.startLimit <= 1) return;
    final newStart = (state.startLimit - state.pageSize).clamp(1, state.totalCount);
    final newEnd = newStart + state.pageSize - 1;
    emit(state.copyWith(startLimit: newStart, endLimit: newEnd));
    await _onSearchLeads(
      const SearchLeadsEvent(isWebPagination: true, resetList: false),
      emit,
    );
  }

  void _onSetSearchCriteria(
    SetLeadSearchCriteriaEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(
      search: event.search,
      fromDateS: event.fromDate,
      toDateS: event.toDate,
      status: event.status,
      enquiryForS: event.enquiryFor,
      leadId: event.leadId,
      entryType: event.entryType,
    ));
  }

  void _onToggleFilterVisibility(
    ToggleLeadFilterVisibilityEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(isFilter: event.isFilter ?? !state.isFilter));
  }

  void _onClearFilters(
    ClearLeadFiltersEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(
      search: '',
      fromDateS: '',
      toDateS: '',
      status: '0',
      enquiryForS: '0',
      leadId: '',
      entryType: '',
      selectedStatusIds: const [],
      selectedUserIds: const [],
      selectedEnquirySourceIds: const [],
      clearDateFilterIndex: true,
      clearFromDate: true,
      clearToDate: true,
    ));
  }

  void _onToggleStatusFilter(
    ToggleLeadStatusFilterEvent event,
    Emitter<LeadsState> emit,
  ) {
    final list = List<int>.from(state.selectedStatusIds);
    if (list.contains(event.statusId)) {
      list.remove(event.statusId);
    } else {
      list.add(event.statusId);
    }
    emit(state.copyWith(
      selectedStatusIds: list,
      status: list.isEmpty ? '0' : list.join(','),
    ));
  }

  void _onToggleUserFilter(
    ToggleLeadUserFilterEvent event,
    Emitter<LeadsState> emit,
  ) {
    final list = List<int>.from(state.selectedUserIds);
    if (list.contains(event.userId)) {
      list.remove(event.userId);
    } else {
      list.add(event.userId);
    }
    emit(state.copyWith(selectedUserIds: list));
  }

  void _onToggleEnquirySourceFilter(
    ToggleLeadEnquirySourceFilterEvent event,
    Emitter<LeadsState> emit,
  ) {
    final list = List<int>.from(state.selectedEnquirySourceIds);
    if (list.contains(event.sourceId)) {
      list.remove(event.sourceId);
    } else {
      list.add(event.sourceId);
    }
    emit(state.copyWith(selectedEnquirySourceIds: list));
  }

  void _onSetEnquiryForFilter(
    SetLeadEnquiryForFilterEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(enquiryForS: (event.enquiryForId ?? 0).toString()));
  }

  Future<void> _onSetSort(
    SetLeadSortEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(
      selectedSortOption: event.sortOption,
      sortOrder: event.sortOrder ?? state.sortOrder,
    ));
    await _onSearchLeads(const SearchLeadsEvent(), emit);
  }

  Future<void> _onToggleSortOrder(
    ToggleLeadSortOrderEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(
      sortOrder: state.sortOrder == 'ASC' ? 'DESC' : 'ASC',
    ));
    await _onSearchLeads(const SearchLeadsEvent(), emit);
  }

  void _onSelectDateFilterOption(
    SelectLeadDateFilterOptionEvent event,
    Emitter<LeadsState> emit,
  ) {
    if (event.index == null) {
      emit(state.copyWith(
        clearDateFilterIndex: true,
        clearFromDate: true,
        clearToDate: true,
        fromDateS: '',
        toDateS: '',
      ));
    } else {
      emit(state.copyWith(
        selectedDateFilterIndex: event.index,
        fromDateS: state.fromDate != null
            ? DateFormat('yyyy-MM-dd').format(state.fromDate!)
            : '',
        toDateS: state.toDate != null
            ? DateFormat('yyyy-MM-dd').format(state.toDate!)
            : '',
      ));
    }
  }

  void _onSetDateFilterTitle(
    SetLeadDateFilterTitleEvent event,
    Emitter<LeadsState> emit,
  ) {
    final now = DateTime.now();
    DateTime? from;
    DateTime? to;

    switch (event.title) {
      case 'Yesterday':
        from = now.subtract(const Duration(days: 1));
        to = now.subtract(const Duration(days: 1));
        break;
      case 'Today':
        from = now;
        to = now;
        break;
      case 'Tomorrow':
        from = now.add(const Duration(days: 1));
        to = now.add(const Duration(days: 1));
        break;
      case 'This Week':
        from = now.subtract(Duration(days: now.weekday - 1));
        to = now.add(Duration(days: 7 - now.weekday));
        break;
      case 'This Month':
        from = DateTime(now.year, now.month, 1);
        to = DateTime(now.year, now.month + 1, 0);
        break;
    }

    emit(state.copyWith(
      fromDate: from,
      toDate: to,
      clearFromDate: from == null,
      clearToDate: to == null,
      fromDateS: from != null ? DateFormat('yyyy-MM-dd').format(from) : '',
      toDateS: to != null ? DateFormat('yyyy-MM-dd').format(to) : '',
    ));
  }

  void _onSetFromDate(
    SetLeadFromDateEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(
      fromDate: event.date,
      selectedDateFilterIndex: -1,
      fromDateS: DateFormat('yyyy-MM-dd').format(event.date),
    ));
  }

  void _onSetToDate(
    SetLeadToDateEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(
      toDate: event.date,
      selectedDateFilterIndex: -1,
      toDateS: DateFormat('yyyy-MM-dd').format(event.date),
    ));
  }

  void _onToggleExpansion(
    ToggleLeadExpansionEvent event,
    Emitter<LeadsState> emit,
  ) {
    final set = Set<int>.from(state.expandedItems);
    if (set.contains(event.index)) {
      set.remove(event.index);
    } else {
      set.add(event.index);
    }
    emit(state.copyWith(expandedItems: set));
  }

  void _onResetExpansion(
    ResetLeadExpansionEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(expandedItems: const {}));
  }

  void _onSetCustomerId(
    SetSelectedCustomerIdEvent event,
    Emitter<LeadsState> emit,
  ) {
    emit(state.copyWith(customerId: event.customerId));
  }

  Future<void> _onSaveLead(
    SaveLeadEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(actionStatus: LeadsActionStatus.loading, clearError: true));
    try {
      final ok = await _repository.saveLead(event.payload);
      if (ok) {
        emit(state.copyWith(actionStatus: LeadsActionStatus.saved));
        await _onSearchLeads(const SearchLeadsEvent(isSilent: true), emit);
      } else {
        emit(state.copyWith(
          actionStatus: LeadsActionStatus.failure,
          errorMessage: 'Failed to save lead',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        actionStatus: LeadsActionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSaveFollowUp(
    SaveFollowUpEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(actionStatus: LeadsActionStatus.loading, clearError: true));
    try {
      final ok = await _repository.saveFollowUp(event.payload);
      if (ok) {
        emit(state.copyWith(actionStatus: LeadsActionStatus.followUpSaved));
        await _onSearchLeads(const SearchLeadsEvent(isSilent: true), emit);
      } else {
        emit(state.copyWith(
          actionStatus: LeadsActionStatus.failure,
          errorMessage: 'Failed to save follow-up',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        actionStatus: LeadsActionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteLead(
    DeleteLeadEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(actionStatus: LeadsActionStatus.loading, clearError: true));
    try {
      final ok = await _repository.deleteLead(event.custId);
      if (ok) {
        final updated = state.leadData
            .where((l) => l.customerId.toString() != event.custId)
            .toList();
        emit(state.copyWith(
          actionStatus: LeadsActionStatus.deleted,
          leadData: updated,
        ));
      } else {
        emit(state.copyWith(
          actionStatus: LeadsActionStatus.failure,
          errorMessage: 'Failed to delete lead',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        actionStatus: LeadsActionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onConvertLead(
    ConvertLeadEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(actionStatus: LeadsActionStatus.loading, clearError: true));
    try {
      final ok = await _repository.convertLead(event.payload);
      if (ok) {
        final updated = state.leadData
            .where((l) => l.customerId.toString() != event.customerId)
            .toList();
        emit(state.copyWith(
          actionStatus: LeadsActionStatus.converted,
          leadData: updated,
        ));
      } else {
        emit(state.copyWith(
          actionStatus: LeadsActionStatus.failure,
          errorMessage: 'Failed to convert lead',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        actionStatus: LeadsActionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadCustomFieldsByStatus(
    LoadLeadCustomFieldsByStatusEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(isCustomFieldsLoading: true));
    try {
      final fields = await _repository.getCustomFieldsByStatusId(
        statusId: event.statusId,
        leadId: event.leadId,
      );
      emit(state.copyWith(
        isCustomFieldsLoading: false,
        customFieldsByStatus: fields,
      ));
    } catch (_) {
      emit(state.copyWith(isCustomFieldsLoading: false));
    }
  }

  Future<void> _onLoadCustomFieldsByEnquiryFor(
    LoadLeadCustomFieldsByEnquiryForEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(isCustomFieldsLoading: true));
    try {
      final fields = await _repository.getCustomFieldsByEnquiryForId(
        enquiryForId: event.enquiryForId,
        leadId: event.leadId,
      );
      emit(state.copyWith(
        isCustomFieldsLoading: false,
        customFieldsByEnquiryFor: fields,
      ));
    } catch (_) {
      emit(state.copyWith(isCustomFieldsLoading: false));
    }
  }

  Future<void> _onLoadLeadDropdowns(
    LoadLeadDropdownsEvent event,
    Emitter<LeadsState> emit,
  ) async {
    try {
      final dropdowns = await _repository.getLeadDropdowns();
      if (dropdowns != null) {
        emit(state.copyWith(leadDropdowns: dropdowns));
      }
    } catch (_) {}
  }

  Future<void> _onBulkImport(
    BulkImportLeadsEvent event,
    Emitter<LeadsState> emit,
  ) async {
    emit(state.copyWith(actionStatus: LeadsActionStatus.loading, clearError: true));
    try {
      final ok = await _repository.bulkImport(event.payload);
      emit(state.copyWith(
        actionStatus:
            ok ? LeadsActionStatus.bulkImported : LeadsActionStatus.failure,
        errorMessage: ok ? null : 'Bulk import failed',
      ));
    } catch (e) {
      emit(state.copyWith(
        actionStatus: LeadsActionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}

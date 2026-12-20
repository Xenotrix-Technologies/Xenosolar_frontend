import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/mandatory_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

abstract class CustomerEvent extends Equatable {
  const CustomerEvent();
  @override
  List<Object?> get props => [];
}

class SearchCustomersEvent extends CustomerEvent {
  final bool isSilent;
  final bool resetList;
  const SearchCustomersEvent({this.isSilent = false, this.resetList = true});
  @override
  List<Object?> get props => [isSilent, resetList];
  
}

class LoadMoreCustomersEvent extends CustomerEvent {
  const LoadMoreCustomersEvent();
}

class FetchNextCustomersPageEvent extends CustomerEvent {
  const FetchNextCustomersPageEvent();
}

class FetchPreviousCustomersPageEvent extends CustomerEvent {
  const FetchPreviousCustomersPageEvent();
}

class SetCustomerSearchCriteriaEvent extends CustomerEvent {
  final String search;
  final String fromDate;
  final String toDate;
  final String? entryType;
  const SetCustomerSearchCriteriaEvent({
    this.search = '',
    this.fromDate = '',
    this.toDate = '',
    this.entryType,
  });
  @override
  List<Object?> get props => [search, fromDate, toDate, entryType];
}

class ToggleCustomerFilterVisibilityEvent extends CustomerEvent {
  final bool? isFilter;
  const ToggleCustomerFilterVisibilityEvent({this.isFilter});
  @override
  List<Object?> get props => [isFilter];
}

class ClearCustomerFiltersEvent extends CustomerEvent {
  const ClearCustomerFiltersEvent();
}

class ToggleCustomerStatusFilterEvent extends CustomerEvent {
  final int statusId;
  const ToggleCustomerStatusFilterEvent(this.statusId);
  @override
  List<Object?> get props => [statusId];
}

class SetCustomerUserFilterEvent extends CustomerEvent {
  final int? userId;
  const SetCustomerUserFilterEvent(this.userId);
  @override
  List<Object?> get props => [userId];
}

class SetCustomerEnquiryForFilterEvent extends CustomerEvent {
  final int? enquiryForId;
  const SetCustomerEnquiryForFilterEvent(this.enquiryForId);
  @override
  List<Object?> get props => [enquiryForId];
}

class SetCustomerEnquirySourceFilterEvent extends CustomerEvent {
  final int? sourceId;
  const SetCustomerEnquirySourceFilterEvent(this.sourceId);
  @override
  List<Object?> get props => [sourceId];
}

class SetCustomerSortEvent extends CustomerEvent {
  final int sortOption;
  const SetCustomerSortEvent(this.sortOption);
  @override
  List<Object?> get props => [sortOption];
}

class ToggleCustomerSortOrderEvent extends CustomerEvent {
  const ToggleCustomerSortOrderEvent();
}

class SelectCustomerDateFilterOptionEvent extends CustomerEvent {
  final int? index;
  const SelectCustomerDateFilterOptionEvent(this.index);
  @override
  List<Object?> get props => [index];
}

class SetCustomerDateFilterTitleEvent extends CustomerEvent {
  final String title;
  const SetCustomerDateFilterTitleEvent(this.title);
  @override
  List<Object?> get props => [title];
}

class SetCustomerFromDateEvent extends CustomerEvent {
  final DateTime date;
  const SetCustomerFromDateEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class SetCustomerToDateEvent extends CustomerEvent {
  final DateTime date;
  const SetCustomerToDateEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class ToggleCustomerExpansionEvent extends CustomerEvent {
  final int index;
  const ToggleCustomerExpansionEvent(this.index);
  @override
  List<Object?> get props => [index];
}

class ResetCustomerExpansionEvent extends CustomerEvent {
  const ResetCustomerExpansionEvent();
}

class DeleteCustomerEvent extends CustomerEvent {
  final String custId;
  const DeleteCustomerEvent(this.custId);
  @override
  List<Object?> get props => [custId];
}

class CustomerState extends Equatable {
  final bool isLoading;
  final bool isLoadingMore;
  final List<SearchLeadModel> customerData;
  final List<MandatoryStatusModel> statusData;
  final int totalCount;
  final bool hasMoreData;
  final int startLimit;
  final int endLimit;
  final int pageSize;

  final String search;
  final String fromDateS;
  final String toDateS;
  final String status;
  final String entryType;
  final bool isFilter;
  final int selectedSortOption;
  final String sortOrder;

  final List<int> selectedStatusIds;
  final List<int> selectedUserIds;
  final List<int> selectedEnquiryForIds;
  final List<int> selectedEnquirySourceIds;

  int? get selectedUser =>
      selectedUserIds.isNotEmpty && selectedUserIds.first != 0
          ? selectedUserIds.first
          : null;
  int? get selectedEnquiryFor =>
      selectedEnquiryForIds.isNotEmpty && selectedEnquiryForIds.first != 0
          ? selectedEnquiryForIds.first
          : null;
  int? get selectedEnquirySource =>
      selectedEnquirySourceIds.isNotEmpty && selectedEnquirySourceIds.first != 0
          ? selectedEnquirySourceIds.first
          : null;
  final int? selectedDateFilterIndex;
  final DateTime? fromDate;
  final DateTime? toDate;

  final Set<int> expandedItems;
  final String? errorMessage;

  const CustomerState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.customerData = const [],
    this.statusData = const [],
    this.totalCount = 0,
    this.hasMoreData = true,
    this.startLimit = 1,
    this.endLimit = 20,
    this.pageSize = 20,
    this.search = '',
    this.fromDateS = '',
    this.toDateS = '',
    this.status = '0',
    this.entryType = '',
    this.isFilter = false,
    this.selectedSortOption = 0,
    this.sortOrder = 'DESC',
    this.selectedStatusIds = const [],
    this.selectedUserIds = const [0],
    this.selectedEnquiryForIds = const [0],
    this.selectedEnquirySourceIds = const [0],
    this.selectedDateFilterIndex,
    this.fromDate,
    this.toDate,
    this.expandedItems = const {},
    this.errorMessage,
  });

  CustomerState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    List<SearchLeadModel>? customerData,
    List<MandatoryStatusModel>? statusData,
    int? totalCount,
    bool? hasMoreData,
    int? startLimit,
    int? endLimit,
    int? pageSize,
    String? search,
    String? fromDateS,
    String? toDateS,
    String? status,
    String? entryType,
    bool? isFilter,
    int? selectedSortOption,
    String? sortOrder,
    List<int>? selectedStatusIds,
    List<int>? selectedUserIds,
    List<int>? selectedEnquiryForIds,
    List<int>? selectedEnquirySourceIds,
    int? selectedDateFilterIndex,
    bool clearDateFilterIndex = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    Set<int>? expandedItems,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      customerData: customerData ?? this.customerData,
      statusData: statusData ?? this.statusData,
      totalCount: totalCount ?? this.totalCount,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      startLimit: startLimit ?? this.startLimit,
      endLimit: endLimit ?? this.endLimit,
      pageSize: pageSize ?? this.pageSize,
      search: search ?? this.search,
      fromDateS: fromDateS ?? this.fromDateS,
      toDateS: toDateS ?? this.toDateS,
      status: status ?? this.status,
      entryType: entryType ?? this.entryType,
      isFilter: isFilter ?? this.isFilter,
      selectedSortOption: selectedSortOption ?? this.selectedSortOption,
      sortOrder: sortOrder ?? this.sortOrder,
      selectedStatusIds: selectedStatusIds ?? this.selectedStatusIds,
      selectedUserIds: selectedUserIds ?? this.selectedUserIds,
      selectedEnquiryForIds:
          selectedEnquiryForIds ?? this.selectedEnquiryForIds,
      selectedEnquirySourceIds:
          selectedEnquirySourceIds ?? this.selectedEnquirySourceIds,
      selectedDateFilterIndex: clearDateFilterIndex
          ? null
          : (selectedDateFilterIndex ?? this.selectedDateFilterIndex),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      expandedItems: expandedItems ?? this.expandedItems,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingMore,
        customerData,
        statusData,
        totalCount,
        hasMoreData,
        startLimit,
        endLimit,
        pageSize,
        search,
        fromDateS,
        toDateS,
        status,
        entryType,
        isFilter,
        selectedSortOption,
        sortOrder,
        selectedStatusIds,
        selectedUserIds,
        selectedEnquiryForIds,
        selectedEnquirySourceIds,
        selectedDateFilterIndex,
        fromDate,
        toDate,
        expandedItems,
        errorMessage,
      ];
}

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerRepository _repository;
  final StorageService _storageService;

  CustomerBloc(this._repository, this._storageService)
      : super(const CustomerState()) {
    on<SearchCustomersEvent>(_onSearchCustomers);
    on<LoadMoreCustomersEvent>(_onLoadMore);
    on<FetchNextCustomersPageEvent>(_onNextPage);
    on<FetchPreviousCustomersPageEvent>(_onPreviousPage);
    on<SetCustomerSearchCriteriaEvent>(_onSetCriteria);
    on<ToggleCustomerFilterVisibilityEvent>(_onToggleFilter);
    on<ClearCustomerFiltersEvent>(_onClearFilters);
    on<ToggleCustomerStatusFilterEvent>(_onToggleStatusFilter);
    on<SetCustomerUserFilterEvent>(_onSetUserFilter);
    on<SetCustomerEnquiryForFilterEvent>(_onSetEnquiryForFilter);
    on<SetCustomerEnquirySourceFilterEvent>(_onSetEnquirySourceFilter);
    on<SetCustomerSortEvent>(_onSetSort);
    on<ToggleCustomerSortOrderEvent>(_onToggleSortOrder);
    on<SelectCustomerDateFilterOptionEvent>(_onSelectDateFilterOption);
    on<SetCustomerDateFilterTitleEvent>(_onSetDateFilterTitle);
    on<SetCustomerFromDateEvent>(_onSetFromDate);
    on<SetCustomerToDateEvent>(_onSetToDate);
    on<ToggleCustomerExpansionEvent>(_onToggleExpansion);
    on<ResetCustomerExpansionEvent>(_onResetExpansion);
    on<DeleteCustomerEvent>(_onDeleteCustomer);
  }

  Future<void> _onSearchCustomers(
    SearchCustomersEvent event,
    Emitter<CustomerState> emit,
  ) async {
    final start = event.resetList ? 1 : state.startLimit;
    final end = event.resetList ? state.pageSize : state.endLimit;

    if (!event.isSilent) {
      emit(state.copyWith(
        isLoading: true,
        startLimit: start,
        endLimit: end,
        clearError: true,
      ));
    }

    if (state.statusData.isEmpty) {
      try {
        final statuses = await _repository.getCustomerStatuses();
        emit(state.copyWith(statusData: statuses));
      } catch (_) {}
    }

    try {
      final loginUserId = int.tryParse(_storageService.userId) ?? 0;
      final statusStr = state.selectedStatusIds.isEmpty
          ? '0'
          : state.selectedStatusIds.join(',');
      final isDate =
          (state.fromDateS.isNotEmpty || state.toDateS.isNotEmpty) ? '1' : '0';

      final result = await _repository.searchCustomers(
        search: state.search,
        isDate: isDate,
        fromDate: state.fromDateS,
        toDate: state.toDateS,
        toUserId: state.selectedUserIds.join(','),
        loginUserId: loginUserId,
        status: statusStr,
        startLimit: start,
        endLimit: end,
        enquiryFor: state.selectedEnquiryForIds.join(','),
        enquirySource: state.selectedEnquirySourceIds.join(','),
        orderBy: state.selectedSortOption,
        sortOrder: state.sortOrder,
        entryType: state.entryType,
      );

      final updatedList = event.resetList
          ? result.items
          : <SearchLeadModel>[...state.customerData, ...result.items];

      emit(state.copyWith(
        isLoading: false,
        customerData: updatedList,
        totalCount: result.totalCount,
        hasMoreData: updatedList.length < result.totalCount,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadMore(
    LoadMoreCustomersEvent event,
    Emitter<CustomerState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMoreData) return;
    emit(state.copyWith(
      isLoadingMore: true,
      startLimit: state.endLimit + 1,
      endLimit: state.endLimit + state.pageSize,
    ));
    await _onSearchCustomers(
      const SearchCustomersEvent(isSilent: true, resetList: false),
      emit,
    );
    emit(state.copyWith(isLoadingMore: false));
  }

  Future<void> _onNextPage(
    FetchNextCustomersPageEvent event,
    Emitter<CustomerState> emit,
  ) async {
    if (state.endLimit >= state.totalCount) return;
    emit(state.copyWith(
      startLimit: state.startLimit + state.pageSize,
      endLimit: state.endLimit + state.pageSize,
    ));
    await _onSearchCustomers(const SearchCustomersEvent(resetList: false), emit);
  }

  Future<void> _onPreviousPage(
    FetchPreviousCustomersPageEvent event,
    Emitter<CustomerState> emit,
  ) async {
    if (state.startLimit <= 1) return;
    final newStart =
        (state.startLimit - state.pageSize).clamp(1, state.totalCount);
    emit(state.copyWith(
      startLimit: newStart,
      endLimit: newStart + state.pageSize - 1,
    ));
    await _onSearchCustomers(const SearchCustomersEvent(resetList: false), emit);
  }

  void _onSetCriteria(
    SetCustomerSearchCriteriaEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(
      search: event.search,
      fromDateS: event.fromDate,
      toDateS: event.toDate,
      entryType: event.entryType ?? state.entryType,
    ));
  }

  void _onToggleFilter(
    ToggleCustomerFilterVisibilityEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(isFilter: event.isFilter ?? !state.isFilter));
  }

  void _onClearFilters(
    ClearCustomerFiltersEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(
      search: '',
      fromDateS: '',
      toDateS: '',
      status: '0',
      entryType: '',
      selectedStatusIds: const [],
      selectedUserIds: const [0],
      selectedEnquiryForIds: const [0],
      selectedEnquirySourceIds: const [0],
      clearDateFilterIndex: true,
      clearFromDate: true,
      clearToDate: true,
    ));
  }

  void _onToggleStatusFilter(
    ToggleCustomerStatusFilterEvent event,
    Emitter<CustomerState> emit,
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

  void _onSetUserFilter(
    SetCustomerUserFilterEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(selectedUserIds: [event.userId ?? 0]));
  }

  void _onSetEnquiryForFilter(
    SetCustomerEnquiryForFilterEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(selectedEnquiryForIds: [event.enquiryForId ?? 0]));
  }

  void _onSetEnquirySourceFilter(
    SetCustomerEnquirySourceFilterEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(selectedEnquirySourceIds: [event.sourceId ?? 0]));
  }

  Future<void> _onSetSort(
    SetCustomerSortEvent event,
    Emitter<CustomerState> emit,
  ) async {
    emit(state.copyWith(selectedSortOption: event.sortOption));
    await _onSearchCustomers(const SearchCustomersEvent(), emit);
  }

  Future<void> _onToggleSortOrder(
    ToggleCustomerSortOrderEvent event,
    Emitter<CustomerState> emit,
  ) async {
    emit(state.copyWith(sortOrder: state.sortOrder == 'ASC' ? 'DESC' : 'ASC'));
    await _onSearchCustomers(const SearchCustomersEvent(), emit);
  }

  void _onSelectDateFilterOption(
    SelectCustomerDateFilterOptionEvent event,
    Emitter<CustomerState> emit,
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
    SetCustomerDateFilterTitleEvent event,
    Emitter<CustomerState> emit,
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
    SetCustomerFromDateEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(
      fromDate: event.date,
      selectedDateFilterIndex: -1,
      fromDateS: DateFormat('yyyy-MM-dd').format(event.date),
    ));
  }

  void _onSetToDate(
    SetCustomerToDateEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(
      toDate: event.date,
      selectedDateFilterIndex: -1,
      toDateS: DateFormat('yyyy-MM-dd').format(event.date),
    ));
  }

  void _onToggleExpansion(
    ToggleCustomerExpansionEvent event,
    Emitter<CustomerState> emit,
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
    ResetCustomerExpansionEvent event,
    Emitter<CustomerState> emit,
  ) {
    emit(state.copyWith(expandedItems: const {}));
  }

  Future<void> _onDeleteCustomer(
    DeleteCustomerEvent event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      final ok = await _repository.deleteCustomer(event.custId);
      if (ok) {
        final updated = state.customerData
            .where((c) => c.customerId.toString() != event.custId)
            .toList();
        emit(state.copyWith(customerData: updated));
        await _onSearchCustomers(const SearchCustomersEvent(), emit);
      } else {
        emit(state.copyWith(errorMessage: 'Failed to delete customer'));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }
}

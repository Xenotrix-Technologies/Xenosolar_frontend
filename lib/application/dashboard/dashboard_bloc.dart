import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_state.dart';
import 'package:xeno_crm_flutter/domain/dashboard/repositories/dashboard_repository.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository _repository;

  DashboardBloc(this._repository) : super(const DashboardState()) {
    on<ChangeDashboardTabEvent>(_onChangeTab);
    on<LoadDashboardTabEvent>(_onLoadTab);
    on<RefreshDashboardEvent>(_onRefresh);
    on<FetchDashboardTaskDataEvent>(_onFetchDashboardTaskData);
    on<FetchTaskInfoDashboardEvent>(_onFetchTaskInfoDashboard);
    on<FetchNextPageTasksEvent>(_onFetchNextPageTasks);
    on<FetchPreviousPageTasksEvent>(_onFetchPreviousPageTasks);
    on<FetchLeadDataEvent>(_onFetchLeadData);
    on<FetchWorkDataEvent>(_onFetchWorkData);
    on<FetchTaskAllocationSummaryEvent>(_onFetchTaskAllocationSummary);
    on<FetchDashboardCountEvent>(_onFetchDashboardCount);
    on<FetchWorkSummaryEvent>(_onFetchWorkSummary);
    on<FetchLeadDashboardCountEvent>(_onFetchLeadDashboardCount);
    on<FetchCustomerOutstandingSummaryEvent>(
        _onFetchCustomerOutstandingSummary);
    on<SetCommonDateFilterEvent>(_onSetCommonDateFilter);
    on<SelectDateFilterOptionEvent>(_onSelectDateFilterOption);
    on<SetDateFilterTitleEvent>(_onSetDateFilterTitle);
    on<SetFromDateEvent>(_onSetFromDate);
    on<SetToDateEvent>(_onSetToDate);
    on<SetUserFilterStatusEvent>(_onSetUserFilterStatus);
    on<SetHoverEvent>(_onSetHover);
    on<ClearDashboardFlagsEvent>(_onClearFlags);
  }

  DateTime _resolveFilterFromDate(String? filterValue) {
    switch (filterValue) {
      case 'tdy':
        return DateTime.now();
      case 'th_wk':
        return DateTime.now().subtract(const Duration(days: 7));
      case 'th_mnt':
        return DateTime.now().subtract(const Duration(days: 30));
      default:
        return DateTime.now();
    }
  }

  void _onChangeTab(
    ChangeDashboardTabEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(tabIndex: event.tabIndex));
  }

  Future<void> _onLoadTab(
    LoadDashboardTabEvent event,
    Emitter<DashboardState> emit,
  ) async {
    switch (event.activeTab) {
      case 0:
        if (!state.isLeadLoaded) {
          await _fetchLeadDataInternal(emit);
        }
        break;
      case 1:
        if (!state.isWorkLoaded) {
          await _fetchWorkDataInternal(emit);
        }
        break;
      case 2:
        if (!state.isTaskOverviewLoaded) {
          await _fetchDashboardTaskDataInternal(emit);
        }
        break;
      case 3:
        if (!state.isTaskInfoLoaded) {
          await _fetchTaskInfoInternal(emit, isSilent: event.isSilent);
        }
        break;
      case 4:
        emit(state.copyWith(isAmcNotificationLoading: true));
        final amcs = await _repository.getAmcNotifications(
          fromDate: state.formattedFromDate,
          toDate: state.formattedToDate,
          isDateCheck: state.formattedFromDate.isNotEmpty,
          userId: state.selectedUser,
        );
        emit(state.copyWith(
          amcNotificationList: amcs,
          isAmcNotificationLoading: false,
          isAmcLoaded: true,
        ));
        break;
      case 5:
        emit(state.copyWith(isPaymentReminderLoading: true));
        final reminders = await _repository.getPaymentReminders(
          fromDate: state.formattedFromDate,
          toDate: state.formattedToDate,
          isDateCheck: state.formattedFromDate.isNotEmpty,
          userId: state.selectedUser,
        );
        emit(state.copyWith(
          paymentReminderList: reminders,
          isPaymentReminderLoading: false,
          isPaymentLoaded: true,
        ));
        break;
      case 6:
        if (!state.isDashboardCountLoaded) {
          await _fetchLeadDashboardCountInternal(emit);
        }
        break;
      case 7:
        await _fetchCustomerOutstandingSummaryInternal(emit);
        break;
    }
  }

  Future<void> _onRefresh(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(_clearedFlagsState(state));
    await _onLoadTab(
      LoadDashboardTabEvent(state.tabIndex, isSilent: event.isSilent),
      emit,
    );
  }

  DashboardState _clearedFlagsState(DashboardState s) => s.copyWith(
        isLeadLoaded: false,
        isWorkLoaded: false,
        isCustomerLoaded: false,
        isTaskInfoLoaded: false,
        isDashboardCountLoaded: false,
        isWorkDashboardCountLoaded: false,
        isTaskOverviewLoaded: false,
        isAmcLoaded: false,
        isPaymentLoaded: false,
        isCustomerOutstandingSummaryLoaded: false,
      );

  Future<void> _onFetchDashboardTaskData(
    FetchDashboardTaskDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchDashboardTaskDataInternal(emit);
  }

  Future<void> _fetchDashboardTaskDataInternal(
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _repository.fetchDashBoardTaskData();
    emit(state.copyWith(
      isLoading: false,
      departments: result.departments,
      isTaskOverviewLoaded: result.errorMessage == null,
      errorMessage: result.errorMessage,
    ));
  }

  Future<void> _onFetchTaskInfoDashboard(
    FetchTaskInfoDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchTaskInfoInternal(emit, isSilent: event.isSilent);
  }

  Future<void> _fetchTaskInfoInternal(
    Emitter<DashboardState> emit, {
    bool isSilent = false,
  }) async {
    if (!isSilent) {
      emit(state.copyWith(isTaskInfoLoading: true, clearError: true));
    }
    final pageIndex1 = (state.taskCurrentPage * state.taskItemsPerPage) + 1;
    final pageIndex2 = (state.taskCurrentPage + 1) * state.taskItemsPerPage;
    final result = await _repository.getTaskInfoDashBoard(
      pageIndex1: pageIndex1,
      pageIndex2: pageIndex2,
    );
    emit(state.copyWith(
      isTaskInfoLoading: false,
      taskInfoModel: result.items,
      taskTotalCount: result.totalCount,
      isTaskInfoLoaded: result.error == null,
      errorMessage: result.error,
    ));
  }

  Future<void> _onFetchNextPageTasks(
    FetchNextPageTasksEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if ((state.taskCurrentPage + 1) * state.taskItemsPerPage <
        state.taskTotalCount) {
      emit(state.copyWith(taskCurrentPage: state.taskCurrentPage + 1));
      await _fetchTaskInfoInternal(emit);
    }
  }

  Future<void> _onFetchPreviousPageTasks(
    FetchPreviousPageTasksEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.taskCurrentPage > 0) {
      emit(state.copyWith(taskCurrentPage: state.taskCurrentPage - 1));
      await _fetchTaskInfoInternal(emit);
    }
  }

  Future<void> _onFetchLeadData(
    FetchLeadDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (event.filterValue != null) {
      _applyCommonDateFilter(event.filterValue, emit);
    }
    await _fetchLeadDataInternal(emit);
  }

  Future<void> _fetchLeadDataInternal(Emitter<DashboardState> emit) async {
    emit(state.copyWith(
      isDashBoardLoading: true,
      isLeadEnquiryReportLoading: true,
    ));

    final results = await Future.wait([
      _repository.getLeadConversionChartData(
        fromDate: state.formattedFromDate,
        toDate: state.formattedToDate,
        userId: state.selectedUser,
      ),
      _repository.getLeadProgressionReport(
        fromDate: state.formattedFromDate,
        toDate: state.formattedToDate,
        userId: state.selectedUser,
      ),
      _repository.getLeadEnquiryReport(
        fromDate: state.formattedFromDate,
        toDate: state.formattedToDate,
        userId: state.selectedUser,
      ),
    ]);

    final conv = results[0] as ({
      List<dynamic> conversionData,
      List<dynamic> conversionCountData,
    });
    emit(state.copyWith(
      isDashBoardLoading: false,
      isLeadEnquiryReportLoading: false,
      isLeadLoaded: true,
      conversionData: conv.conversionData.cast(),
      conversionCountData: conv.conversionCountData.cast(),
      leadProgressReport: results[1] as dynamic,
      leadEnquiryReport: results[2] as dynamic,
    ));
  }

  Future<void> _onFetchWorkData(
    FetchWorkDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchWorkDataInternal(emit);
  }

  Future<void> _fetchWorkDataInternal(Emitter<DashboardState> emit) async {
    emit(state.copyWith(isDashBoardLoading: true));
    final now = DateTime.now();
    final results = await Future.wait([
      _repository.getTaskAllocationSummary(
        isFilter: false,
        fromDate: now,
        toDate: now,
      ),
      _repository.getDashBoardCount(
        isFilter: false,
        fromDate: now,
        toDate: now,
      ),
      _repository.getWorkSummary(
        isFilter: false,
        fromDate: now,
        toDate: now,
      ),
    ]);

    final taskAlloc = results[0] as dynamic;
    final counts = results[1] as dynamic;
    final workSum = results[2] as dynamic;

    emit(state.copyWith(
      isDashBoardLoading: false,
      isWorkLoaded: true,
      isWorkDashboardCountLoaded: true,
      taskAllocationSummaryData: taskAlloc.summaryData,
      taskAllocationSummaryDataStatus: taskAlloc.statusData,
      taskCount: taskAlloc.taskCount,
      dashBoardCountModel: counts,
      workSummaryReportModel: workSum.reportData,
      customersCount: workSum.customersCount,
    ));
  }

  Future<void> _onFetchTaskAllocationSummary(
    FetchTaskAllocationSummaryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final from = _resolveFilterFromDate(event.filterValue);
    emit(state.copyWith(selectedTaskAllocationValue: event.filterValue));
    final result = await _repository.getTaskAllocationSummary(
      isFilter: event.isFilter,
      fromDate: from,
      toDate: DateTime.now(),
    );
    emit(state.copyWith(
      taskAllocationSummaryData: result.summaryData,
      taskAllocationSummaryDataStatus: result.statusData,
      taskCount: result.taskCount,
    ));
  }

  Future<void> _onFetchDashboardCount(
    FetchDashboardCountEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final from = _resolveFilterFromDate(event.filterValue);
    emit(state.copyWith(selectedDashboardCountValue: event.filterValue));
    final counts = await _repository.getDashBoardCount(
      isFilter: event.isFilter,
      fromDate: from,
      toDate: DateTime.now(),
      keyword: event.keyword,
    );
    emit(state.copyWith(
      dashBoardCountModel: counts,
      isWorkDashboardCountLoaded: true,
    ));
  }

  Future<void> _onFetchWorkSummary(
    FetchWorkSummaryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    final from = _resolveFilterFromDate(event.filterValue);
    emit(state.copyWith(selectedWorkSummaryValue: event.filterValue));
    final result = await _repository.getWorkSummary(
      isFilter: event.isFilter,
      fromDate: from,
      toDate: DateTime.now(),
    );
    emit(state.copyWith(
      workSummaryReportModel: result.reportData,
      customersCount: result.customersCount,
    ));
  }

  Future<void> _onFetchLeadDashboardCount(
    FetchLeadDashboardCountEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchLeadDashboardCountInternal(emit);
  }

  Future<void> _fetchLeadDashboardCountInternal(
    Emitter<DashboardState> emit,
  ) async {
    final result = await _repository.getLeadDashboardCount(
      fromDate: state.formattedFromDate,
      toDate: state.formattedToDate,
      userId: state.selectedUser,
    );
    emit(state.copyWith(
      leadDashboardCountData: result.counts,
      leadCountMap: result.countMap,
      isDashboardCountLoaded: true,
    ));
  }

  Future<void> _onFetchCustomerOutstandingSummary(
    FetchCustomerOutstandingSummaryEvent event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchCustomerOutstandingSummaryInternal(emit);
  }

  Future<void> _fetchCustomerOutstandingSummaryInternal(
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(isCustomerOutstandingSummaryLoaded: false));
    final summary = await _repository.getCustomerOutstandingSummary();
    emit(state.copyWith(
      customerOutstandingSummary: summary,
      isCustomerOutstandingSummaryLoaded: true,
    ));
  }

  void _onSetCommonDateFilter(
    SetCommonDateFilterEvent event,
    Emitter<DashboardState> emit,
  ) {
    _applyCommonDateFilter(event.filterValue, emit);
  }

  void _applyCommonDateFilter(
    String? filterValue,
    Emitter<DashboardState> emit,
  ) {
    if (filterValue == null || filterValue == 'all') {
      emit(state.copyWith(
        clearFromDate: true,
        clearToDate: true,
        formattedFromDate: '',
        formattedToDate: '',
        clearSelectedLeadConversion: true,
        clearSelectedLeadProgress: true,
        clearSelectedLeadEnquiryReport: true,
      ));
    } else {
      final from = _resolveFilterFromDate(filterValue);
      final to = DateTime.now();
      emit(state.copyWith(
        selectedLeadConversionValue: filterValue,
        selectedLeadProgressValue: filterValue,
        selectedLeadEnquiryReportValue: filterValue,
        fromDate: from,
        toDate: to,
        formattedFromDate: DateFormat('yyyy-MM-dd').format(from),
        formattedToDate: DateFormat('yyyy-MM-dd').format(to),
      ));
    }
  }

  void _onSelectDateFilterOption(
    SelectDateFilterOptionEvent event,
    Emitter<DashboardState> emit,
  ) {
    if (event.index == null) {
      emit(_clearedFlagsState(state).copyWith(
        clearDateFilterIndex: true,
        clearFromDate: true,
        clearToDate: true,
        formattedFromDate: '',
        formattedToDate: '',
      ));
    } else {
      emit(_clearedFlagsState(state).copyWith(
        selectedDateFilterIndex: event.index,
        formattedFromDate: state.fromDate != null
            ? DateFormat('yyyy-MM-dd').format(state.fromDate!)
            : '',
        formattedToDate: state.toDate != null
            ? DateFormat('yyyy-MM-dd').format(state.toDate!)
            : '',
      ));
    }
  }

  void _onSetDateFilterTitle(
    SetDateFilterTitleEvent event,
    Emitter<DashboardState> emit,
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
      default:
        from = null;
        to = null;
        break;
    }

    emit(_clearedFlagsState(state).copyWith(
      fromDate: from,
      toDate: to,
      clearFromDate: from == null,
      clearToDate: to == null,
      formattedFromDate:
          from != null ? DateFormat('yyyy-MM-dd').format(from) : '',
      formattedToDate: to != null ? DateFormat('yyyy-MM-dd').format(to) : '',
    ));
  }

  void _onSetFromDate(
    SetFromDateEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(_clearedFlagsState(state).copyWith(
      fromDate: event.date,
      selectedDateFilterIndex: -1,
      formattedFromDate: DateFormat('yyyy-MM-dd').format(event.date),
    ));
  }

  void _onSetToDate(
    SetToDateEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(_clearedFlagsState(state).copyWith(
      toDate: event.date,
      selectedDateFilterIndex: -1,
      formattedToDate: DateFormat('yyyy-MM-dd').format(event.date),
    ));
  }

  void _onSetUserFilterStatus(
    SetUserFilterStatusEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(_clearedFlagsState(state).copyWith(selectedUser: event.userId));
  }

  void _onSetHover(
    SetHoverEvent event,
    Emitter<DashboardState> emit,
  ) {
    final map = Map<int, bool>.from(state.hoverStates);
    map[event.index] = event.isHovered;
    emit(state.copyWith(hoverStates: map));
  }

  void _onClearFlags(
    ClearDashboardFlagsEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(_clearedFlagsState(state));
  }
}

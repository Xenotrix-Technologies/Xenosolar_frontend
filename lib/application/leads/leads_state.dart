import 'package:equatable/equatable.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/custom_field_by_status.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/save_lead_dropdown_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

enum LeadsActionStatus {
  idle,
  loading,
  success,
  failure,
  saved,
  followUpSaved,
  deleted,
  converted,
  bulkImported,
}

class LeadsState extends Equatable {
  final LeadsActionStatus actionStatus;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isCustomFieldsLoading;
  final List<SearchLeadModel> leadData;
  final int totalCount;
  final bool hasMoreData;
  final int startLimit;
  final int endLimit;
  final int pageSize;

  final String search;
  final String fromDateS;
  final String toDateS;
  final String status;
  final String enquiryForS;
  final String leadId;
  final String entryType;
  final bool isFilter;
  final int selectedSortOption;
  final String sortOrder;

  final List<int> selectedStatusIds;
  final List<int> selectedUserIds;
  final List<int> selectedEnquirySourceIds;
  final int? selectedDateFilterIndex;
  final DateTime? fromDate;
  final DateTime? toDate;

  final Set<int> expandedItems;
  final int customerId;
  final List<CustomFieldByStatusId> customFieldsByStatus;
  final List<CustomFieldByStatusId> customFieldsByEnquiryFor;
  final SaveLeadDropdownModel? leadDropdowns;
  final String? errorMessage;

  const LeadsState({
    this.actionStatus = LeadsActionStatus.idle,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isCustomFieldsLoading = false,
    this.leadData = const [],
    this.totalCount = 0,
    this.hasMoreData = true,
    this.startLimit = 1,
    this.endLimit = 20,
    this.pageSize = 20,
    this.search = '',
    this.fromDateS = '',
    this.toDateS = '',
    this.status = '0',
    this.enquiryForS = '0',
    this.leadId = '',
    this.entryType = '',
    this.isFilter = false,
    this.selectedSortOption = 0,
    this.sortOrder = 'DESC',
    this.selectedStatusIds = const [],
    this.selectedUserIds = const [],
    this.selectedEnquirySourceIds = const [],
    this.selectedDateFilterIndex,
    this.fromDate,
    this.toDate,
    this.expandedItems = const {},
    this.customerId = 0,
    this.customFieldsByStatus = const [],
    this.customFieldsByEnquiryFor = const [],
    this.leadDropdowns,
    this.errorMessage,
  });

  LeadsState copyWith({
    LeadsActionStatus? actionStatus,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isCustomFieldsLoading,
    List<SearchLeadModel>? leadData,
    int? totalCount,
    bool? hasMoreData,
    int? startLimit,
    int? endLimit,
    int? pageSize,
    String? search,
    String? fromDateS,
    String? toDateS,
    String? status,
    String? enquiryForS,
    String? leadId,
    String? entryType,
    bool? isFilter,
    int? selectedSortOption,
    String? sortOrder,
    List<int>? selectedStatusIds,
    List<int>? selectedUserIds,
    List<int>? selectedEnquirySourceIds,
    int? selectedDateFilterIndex,
    bool clearDateFilterIndex = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    Set<int>? expandedItems,
    int? customerId,
    List<CustomFieldByStatusId>? customFieldsByStatus,
    List<CustomFieldByStatusId>? customFieldsByEnquiryFor,
    SaveLeadDropdownModel? leadDropdowns,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeadsState(
      actionStatus: actionStatus ?? this.actionStatus,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isCustomFieldsLoading:
          isCustomFieldsLoading ?? this.isCustomFieldsLoading,
      leadData: leadData ?? this.leadData,
      totalCount: totalCount ?? this.totalCount,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      startLimit: startLimit ?? this.startLimit,
      endLimit: endLimit ?? this.endLimit,
      pageSize: pageSize ?? this.pageSize,
      search: search ?? this.search,
      fromDateS: fromDateS ?? this.fromDateS,
      toDateS: toDateS ?? this.toDateS,
      status: status ?? this.status,
      enquiryForS: enquiryForS ?? this.enquiryForS,
      leadId: leadId ?? this.leadId,
      entryType: entryType ?? this.entryType,
      isFilter: isFilter ?? this.isFilter,
      selectedSortOption: selectedSortOption ?? this.selectedSortOption,
      sortOrder: sortOrder ?? this.sortOrder,
      selectedStatusIds: selectedStatusIds ?? this.selectedStatusIds,
      selectedUserIds: selectedUserIds ?? this.selectedUserIds,
      selectedEnquirySourceIds:
          selectedEnquirySourceIds ?? this.selectedEnquirySourceIds,
      selectedDateFilterIndex: clearDateFilterIndex
          ? null
          : (selectedDateFilterIndex ?? this.selectedDateFilterIndex),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      expandedItems: expandedItems ?? this.expandedItems,
      customerId: customerId ?? this.customerId,
      customFieldsByStatus: customFieldsByStatus ?? this.customFieldsByStatus,
      customFieldsByEnquiryFor:
          customFieldsByEnquiryFor ?? this.customFieldsByEnquiryFor,
      leadDropdowns: leadDropdowns ?? this.leadDropdowns,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        actionStatus,
        isLoading,
        isLoadingMore,
        isCustomFieldsLoading,
        leadData,
        totalCount,
        hasMoreData,
        startLimit,
        endLimit,
        pageSize,
        search,
        fromDateS,
        toDateS,
        status,
        enquiryForS,
        leadId,
        entryType,
        isFilter,
        selectedSortOption,
        sortOrder,
        selectedStatusIds,
        selectedUserIds,
        selectedEnquirySourceIds,
        selectedDateFilterIndex,
        fromDate,
        toDate,
        expandedItems,
        customerId,
        customFieldsByStatus,
        customFieldsByEnquiryFor,
        leadDropdowns,
        errorMessage,
      ];
}

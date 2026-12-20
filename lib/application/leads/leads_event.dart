import 'package:equatable/equatable.dart';

abstract class LeadsEvent extends Equatable {
  const LeadsEvent();
  @override
  List<Object?> get props => [];
}

class SearchLeadsEvent extends LeadsEvent {
  final bool isSilent;
  final bool isPagination;
  final bool isWebPagination;
  final bool resetList;

  const SearchLeadsEvent({
    this.isSilent = false,
    this.isPagination = false,
    this.isWebPagination = false,
    this.resetList = true,
  });

  @override
  List<Object?> get props =>
      [isSilent, isPagination, isWebPagination, resetList];
}

class LoadMoreLeadsEvent extends LeadsEvent {
  const LoadMoreLeadsEvent();
}

class FetchNextLeadsPageEvent extends LeadsEvent {
  const FetchNextLeadsPageEvent();
}

class FetchPreviousLeadsPageEvent extends LeadsEvent {
  const FetchPreviousLeadsPageEvent();
}

class SetLeadSearchCriteriaEvent extends LeadsEvent {
  final String search;
  final String fromDate;
  final String toDate;
  final String status;
  final String enquiryFor;
  final String enquirySource;
  final String leadId;
  final String entryType;

  const SetLeadSearchCriteriaEvent({
    this.search = '',
    this.fromDate = '',
    this.toDate = '',
    this.status = '0',
    this.enquiryFor = '0',
    this.enquirySource = '0',
    this.leadId = '',
    this.entryType = '',
  });

  @override
  List<Object?> get props => [
        search,
        fromDate,
        toDate,
        status,
        enquiryFor,
        enquirySource,
        leadId,
        entryType,
      ];
}

class ToggleLeadFilterVisibilityEvent extends LeadsEvent {
  final bool? isFilter;
  const ToggleLeadFilterVisibilityEvent({this.isFilter});
  @override
  List<Object?> get props => [isFilter];
}

class ClearLeadFiltersEvent extends LeadsEvent {
  const ClearLeadFiltersEvent();
}

class ToggleLeadStatusFilterEvent extends LeadsEvent {
  final int statusId;
  const ToggleLeadStatusFilterEvent(this.statusId);
  @override
  List<Object?> get props => [statusId];
}

class ToggleLeadUserFilterEvent extends LeadsEvent {
  final int userId;
  const ToggleLeadUserFilterEvent(this.userId);
  @override
  List<Object?> get props => [userId];
}

class ToggleLeadEnquirySourceFilterEvent extends LeadsEvent {
  final int sourceId;
  const ToggleLeadEnquirySourceFilterEvent(this.sourceId);
  @override
  List<Object?> get props => [sourceId];
}

class SetLeadEnquiryForFilterEvent extends LeadsEvent {
  final int? enquiryForId;
  const SetLeadEnquiryForFilterEvent(this.enquiryForId);
  @override
  List<Object?> get props => [enquiryForId];
}

class SetLeadSortEvent extends LeadsEvent {
  final int sortOption;
  final String? sortOrder;
  const SetLeadSortEvent(this.sortOption, {this.sortOrder});
  @override
  List<Object?> get props => [sortOption, sortOrder];
}

class ToggleLeadSortOrderEvent extends LeadsEvent {
  const ToggleLeadSortOrderEvent();
}

class SelectLeadDateFilterOptionEvent extends LeadsEvent {
  final int? index;
  const SelectLeadDateFilterOptionEvent(this.index);
  @override
  List<Object?> get props => [index];
}

class SetLeadDateFilterTitleEvent extends LeadsEvent {
  final String title;
  const SetLeadDateFilterTitleEvent(this.title);
  @override
  List<Object?> get props => [title];
}

class SetLeadFromDateEvent extends LeadsEvent {
  final DateTime date;
  const SetLeadFromDateEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class SetLeadToDateEvent extends LeadsEvent {
  final DateTime date;
  const SetLeadToDateEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class ToggleLeadExpansionEvent extends LeadsEvent {
  final int index;
  const ToggleLeadExpansionEvent(this.index);
  @override
  List<Object?> get props => [index];
}

class ResetLeadExpansionEvent extends LeadsEvent {
  const ResetLeadExpansionEvent();
}

class SetSelectedCustomerIdEvent extends LeadsEvent {
  final int customerId;
  const SetSelectedCustomerIdEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SaveLeadEvent extends LeadsEvent {
  final Map<String, dynamic> payload;
  const SaveLeadEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class SaveFollowUpEvent extends LeadsEvent {
  final Map<String, dynamic> payload;
  const SaveFollowUpEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteLeadEvent extends LeadsEvent {
  final String custId;
  const DeleteLeadEvent(this.custId);
  @override
  List<Object?> get props => [custId];
}

class ConvertLeadEvent extends LeadsEvent {
  final Map<String, dynamic> payload;
  final String customerId;
  const ConvertLeadEvent(this.payload, this.customerId);
  @override
  List<Object?> get props => [payload, customerId];
}

class LoadLeadCustomFieldsByStatusEvent extends LeadsEvent {
  final int statusId;
  final int leadId;
  const LoadLeadCustomFieldsByStatusEvent({
    required this.statusId,
    required this.leadId,
  });
  @override
  List<Object?> get props => [statusId, leadId];
}

class LoadLeadCustomFieldsByEnquiryForEvent extends LeadsEvent {
  final int enquiryForId;
  final int leadId;
  const LoadLeadCustomFieldsByEnquiryForEvent({
    required this.enquiryForId,
    required this.leadId,
  });
  @override
  List<Object?> get props => [enquiryForId, leadId];
}

class LoadLeadDropdownsEvent extends LeadsEvent {
  const LoadLeadDropdownsEvent();
}

class BulkImportLeadsEvent extends LeadsEvent {
  final Map<String, dynamic> payload;
  const BulkImportLeadsEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

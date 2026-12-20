import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class ChangeDashboardTabEvent extends DashboardEvent {
  final int tabIndex;
  const ChangeDashboardTabEvent(this.tabIndex);
  @override
  List<Object?> get props => [tabIndex];
}

class LoadDashboardTabEvent extends DashboardEvent {
  final int activeTab;
  final bool isSilent;
  const LoadDashboardTabEvent(this.activeTab, {this.isSilent = false});
  @override
  List<Object?> get props => [activeTab, isSilent];
}

class RefreshDashboardEvent extends DashboardEvent {
  final bool isSilent;
  const RefreshDashboardEvent({this.isSilent = false});
  @override
  List<Object?> get props => [isSilent];
}

class FetchDashboardTaskDataEvent extends DashboardEvent {
  const FetchDashboardTaskDataEvent();
}

class FetchTaskInfoDashboardEvent extends DashboardEvent {
  final bool isSilent;
  final bool isPagination;
  const FetchTaskInfoDashboardEvent({
    this.isSilent = false,
    this.isPagination = false,
  });
  @override
  List<Object?> get props => [isSilent, isPagination];
}

class FetchNextPageTasksEvent extends DashboardEvent {
  const FetchNextPageTasksEvent();
}

class FetchPreviousPageTasksEvent extends DashboardEvent {
  const FetchPreviousPageTasksEvent();
}

class FetchLeadDataEvent extends DashboardEvent {
  final String? filterValue;
  const FetchLeadDataEvent({this.filterValue});
  @override
  List<Object?> get props => [filterValue];
}

class FetchWorkDataEvent extends DashboardEvent {
  const FetchWorkDataEvent();
}

class FetchTaskAllocationSummaryEvent extends DashboardEvent {
  final bool isFilter;
  final String? filterValue;
  const FetchTaskAllocationSummaryEvent({
    this.isFilter = false,
    this.filterValue,
  });
  @override
  List<Object?> get props => [isFilter, filterValue];
}

class FetchDashboardCountEvent extends DashboardEvent {
  final bool isFilter;
  final String? filterValue;
  final String? keyword;
  const FetchDashboardCountEvent({
    this.isFilter = false,
    this.filterValue,
    this.keyword,
  });
  @override
  List<Object?> get props => [isFilter, filterValue, keyword];
}

class FetchWorkSummaryEvent extends DashboardEvent {
  final bool isFilter;
  final String? filterValue;
  const FetchWorkSummaryEvent({
    this.isFilter = false,
    this.filterValue,
  });
  @override
  List<Object?> get props => [isFilter, filterValue];
}

class FetchLeadDashboardCountEvent extends DashboardEvent {
  const FetchLeadDashboardCountEvent();
}

class FetchCustomerOutstandingSummaryEvent extends DashboardEvent {
  const FetchCustomerOutstandingSummaryEvent();
}

class SetCommonDateFilterEvent extends DashboardEvent {
  final String? filterValue;
  const SetCommonDateFilterEvent(this.filterValue);
  @override
  List<Object?> get props => [filterValue];
}

class SelectDateFilterOptionEvent extends DashboardEvent {
  final int? index;
  const SelectDateFilterOptionEvent(this.index);
  @override
  List<Object?> get props => [index];
}

class SetDateFilterTitleEvent extends DashboardEvent {
  final String title;
  const SetDateFilterTitleEvent(this.title);
  @override
  List<Object?> get props => [title];
}

class SetFromDateEvent extends DashboardEvent {
  final DateTime date;
  const SetFromDateEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class SetToDateEvent extends DashboardEvent {
  final DateTime date;
  const SetToDateEvent(this.date);
  @override
  List<Object?> get props => [date];
}

class SetUserFilterStatusEvent extends DashboardEvent {
  final int userId;
  const SetUserFilterStatusEvent(this.userId);
  @override
  List<Object?> get props => [userId];
}

class SetHoverEvent extends DashboardEvent {
  final int index;
  final bool isHovered;
  const SetHoverEvent(this.index, this.isHovered);
  @override
  List<Object?> get props => [index, isHovered];
}

class ClearDashboardFlagsEvent extends DashboardEvent {
  const ClearDashboardFlagsEvent();
}

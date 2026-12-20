import 'package:equatable/equatable.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';

class DashboardState extends Equatable {
  final int tabIndex;
  final Map<int, bool> hoverStates;
  final bool isDashBoardLoading;
  final bool isLoading;
  final bool isLeadEnquiryReportLoading;
  final bool isTaskInfoLoading;
  final bool isAmcNotificationLoading;
  final bool isPaymentReminderLoading;

  final bool isLeadLoaded;
  final bool isWorkLoaded;
  final bool isCustomerLoaded;
  final bool isTaskInfoLoaded;
  final bool isDashboardCountLoaded;
  final bool isWorkDashboardCountLoaded;
  final bool isTaskOverviewLoaded;
  final bool isAmcLoaded;
  final bool isPaymentLoaded;
  final bool isCustomerOutstandingSummaryLoaded;

  final String? selectedLeadConversionValue;
  final String? selectedLeadProgressValue;
  final String? selectedTaskAllocationValue;
  final String? selectedDashboardCountValue;
  final String? selectedLeadCountKeyword;
  final String? selectedWorkSummaryValue;
  final String? selectedLeadEnquiryReportValue;

  final List<LeadConversionChart> conversionData;
  final List<CountLeadConversionChart> conversionCountData;
  final List<WorkSummaryReport> workSummaryReportModel;
  final List<LeadProgressReport> leadProgressReport;
  final List<FollowUpSummary> followUpSummaryData;
  final List<TaskAllocationSummary> taskAllocationSummaryData;
  final List<TaskAllocationStatus> taskAllocationSummaryDataStatus;
  final List<DashBoardCount> dashBoardCountModel;
  final List<DashBoardCount> leadDashboardCountData;
  final Map<String, int> leadCountMap;
  final List<dynamic> taskCount;
  final List<dynamic> customersCount;
  final List<TaskInfoDashboard> taskInfoModel;
  final List<DashboardDepartment> departments;
  final List<LeadEnquiryReport> leadEnquiryReport;
  final CustomerOutstandingSummary? customerOutstandingSummary;
  final List<AmcNotification> amcNotificationList;
  final List<PaymentReminder> paymentReminderList;

  final int selectedUser;
  final int taskCurrentPage;
  final int taskItemsPerPage;
  final int taskTotalCount;

  final int? selectedDateFilterIndex;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String formattedFromDate;
  final String formattedToDate;

  final String? errorMessage;

  const DashboardState({
    this.tabIndex = 0,
    this.hoverStates = const {},
    this.isDashBoardLoading = false,
    this.isLoading = false,
    this.isLeadEnquiryReportLoading = false,
    this.isTaskInfoLoading = false,
    this.isAmcNotificationLoading = false,
    this.isPaymentReminderLoading = false,
    this.isLeadLoaded = false,
    this.isWorkLoaded = false,
    this.isCustomerLoaded = false,
    this.isTaskInfoLoaded = false,
    this.isDashboardCountLoaded = false,
    this.isWorkDashboardCountLoaded = false,
    this.isTaskOverviewLoaded = false,
    this.isAmcLoaded = false,
    this.isPaymentLoaded = false,
    this.isCustomerOutstandingSummaryLoaded = false,
    this.selectedLeadConversionValue,
    this.selectedLeadProgressValue,
    this.selectedTaskAllocationValue,
    this.selectedDashboardCountValue,
    this.selectedLeadCountKeyword,
    this.selectedWorkSummaryValue,
    this.selectedLeadEnquiryReportValue,
    this.conversionData = const [],
    this.conversionCountData = const [],
    this.workSummaryReportModel = const [],
    this.leadProgressReport = const [],
    this.followUpSummaryData = const [],
    this.taskAllocationSummaryData = const [],
    this.taskAllocationSummaryDataStatus = const [],
    this.dashBoardCountModel = const [],
    this.leadDashboardCountData = const [],
    this.leadCountMap = const {},
    this.taskCount = const [],
    this.customersCount = const [],
    this.taskInfoModel = const [],
    this.departments = const [],
    this.leadEnquiryReport = const [],
    this.customerOutstandingSummary,
    this.amcNotificationList = const [],
    this.paymentReminderList = const [],
    this.selectedUser = 0,
    this.taskCurrentPage = 0,
    this.taskItemsPerPage = 10,
    this.taskTotalCount = 0,
    this.selectedDateFilterIndex,
    this.fromDate,
    this.toDate,
    this.formattedFromDate = '',
    this.formattedToDate = '',
    this.errorMessage,
  });

  int get taskStartLimit {
    if (taskInfoModel.isEmpty) return 0;
    return (taskCurrentPage * taskItemsPerPage) + 1;
  }

  int get taskEndLimit {
    final end = (taskCurrentPage + 1) * taskItemsPerPage;
    return end > taskTotalCount ? taskTotalCount : end;
  }

  bool isHovered(int index) => hoverStates[index] ?? false;

  DashboardState copyWith({
    int? tabIndex,
    Map<int, bool>? hoverStates,
    bool? isDashBoardLoading,
    bool? isLoading,
    bool? isLeadEnquiryReportLoading,
    bool? isTaskInfoLoading,
    bool? isAmcNotificationLoading,
    bool? isPaymentReminderLoading,
    bool? isLeadLoaded,
    bool? isWorkLoaded,
    bool? isCustomerLoaded,
    bool? isTaskInfoLoaded,
    bool? isDashboardCountLoaded,
    bool? isWorkDashboardCountLoaded,
    bool? isTaskOverviewLoaded,
    bool? isAmcLoaded,
    bool? isPaymentLoaded,
    bool? isCustomerOutstandingSummaryLoaded,
    String? selectedLeadConversionValue,
    bool clearSelectedLeadConversion = false,
    String? selectedLeadProgressValue,
    bool clearSelectedLeadProgress = false,
    String? selectedTaskAllocationValue,
    String? selectedDashboardCountValue,
    String? selectedLeadCountKeyword,
    String? selectedWorkSummaryValue,
    String? selectedLeadEnquiryReportValue,
    bool clearSelectedLeadEnquiryReport = false,
    List<LeadConversionChart>? conversionData,
    List<CountLeadConversionChart>? conversionCountData,
    List<WorkSummaryReport>? workSummaryReportModel,
    List<LeadProgressReport>? leadProgressReport,
    List<FollowUpSummary>? followUpSummaryData,
    List<TaskAllocationSummary>? taskAllocationSummaryData,
    List<TaskAllocationStatus>? taskAllocationSummaryDataStatus,
    List<DashBoardCount>? dashBoardCountModel,
    List<DashBoardCount>? leadDashboardCountData,
    Map<String, int>? leadCountMap,
    List<dynamic>? taskCount,
    List<dynamic>? customersCount,
    List<TaskInfoDashboard>? taskInfoModel,
    List<DashboardDepartment>? departments,
    List<LeadEnquiryReport>? leadEnquiryReport,
    CustomerOutstandingSummary? customerOutstandingSummary,
    List<AmcNotification>? amcNotificationList,
    List<PaymentReminder>? paymentReminderList,
    int? selectedUser,
    int? taskCurrentPage,
    int? taskItemsPerPage,
    int? taskTotalCount,
    int? selectedDateFilterIndex,
    bool clearDateFilterIndex = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    String? formattedFromDate,
    String? formattedToDate,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      tabIndex: tabIndex ?? this.tabIndex,
      hoverStates: hoverStates ?? this.hoverStates,
      isDashBoardLoading: isDashBoardLoading ?? this.isDashBoardLoading,
      isLoading: isLoading ?? this.isLoading,
      isLeadEnquiryReportLoading:
          isLeadEnquiryReportLoading ?? this.isLeadEnquiryReportLoading,
      isTaskInfoLoading: isTaskInfoLoading ?? this.isTaskInfoLoading,
      isAmcNotificationLoading:
          isAmcNotificationLoading ?? this.isAmcNotificationLoading,
      isPaymentReminderLoading:
          isPaymentReminderLoading ?? this.isPaymentReminderLoading,
      isLeadLoaded: isLeadLoaded ?? this.isLeadLoaded,
      isWorkLoaded: isWorkLoaded ?? this.isWorkLoaded,
      isCustomerLoaded: isCustomerLoaded ?? this.isCustomerLoaded,
      isTaskInfoLoaded: isTaskInfoLoaded ?? this.isTaskInfoLoaded,
      isDashboardCountLoaded:
          isDashboardCountLoaded ?? this.isDashboardCountLoaded,
      isWorkDashboardCountLoaded:
          isWorkDashboardCountLoaded ?? this.isWorkDashboardCountLoaded,
      isTaskOverviewLoaded: isTaskOverviewLoaded ?? this.isTaskOverviewLoaded,
      isAmcLoaded: isAmcLoaded ?? this.isAmcLoaded,
      isPaymentLoaded: isPaymentLoaded ?? this.isPaymentLoaded,
      isCustomerOutstandingSummaryLoaded: isCustomerOutstandingSummaryLoaded ??
          this.isCustomerOutstandingSummaryLoaded,
      selectedLeadConversionValue: clearSelectedLeadConversion
          ? null
          : (selectedLeadConversionValue ?? this.selectedLeadConversionValue),
      selectedLeadProgressValue: clearSelectedLeadProgress
          ? null
          : (selectedLeadProgressValue ?? this.selectedLeadProgressValue),
      selectedTaskAllocationValue:
          selectedTaskAllocationValue ?? this.selectedTaskAllocationValue,
      selectedDashboardCountValue:
          selectedDashboardCountValue ?? this.selectedDashboardCountValue,
      selectedLeadCountKeyword:
          selectedLeadCountKeyword ?? this.selectedLeadCountKeyword,
      selectedWorkSummaryValue:
          selectedWorkSummaryValue ?? this.selectedWorkSummaryValue,
      selectedLeadEnquiryReportValue: clearSelectedLeadEnquiryReport
          ? null
          : (selectedLeadEnquiryReportValue ??
              this.selectedLeadEnquiryReportValue),
      conversionData: conversionData ?? this.conversionData,
      conversionCountData: conversionCountData ?? this.conversionCountData,
      workSummaryReportModel:
          workSummaryReportModel ?? this.workSummaryReportModel,
      leadProgressReport: leadProgressReport ?? this.leadProgressReport,
      followUpSummaryData: followUpSummaryData ?? this.followUpSummaryData,
      taskAllocationSummaryData:
          taskAllocationSummaryData ?? this.taskAllocationSummaryData,
      taskAllocationSummaryDataStatus: taskAllocationSummaryDataStatus ??
          this.taskAllocationSummaryDataStatus,
      dashBoardCountModel: dashBoardCountModel ?? this.dashBoardCountModel,
      leadDashboardCountData:
          leadDashboardCountData ?? this.leadDashboardCountData,
      leadCountMap: leadCountMap ?? this.leadCountMap,
      taskCount: taskCount ?? this.taskCount,
      customersCount: customersCount ?? this.customersCount,
      taskInfoModel: taskInfoModel ?? this.taskInfoModel,
      departments: departments ?? this.departments,
      leadEnquiryReport: leadEnquiryReport ?? this.leadEnquiryReport,
      customerOutstandingSummary:
          customerOutstandingSummary ?? this.customerOutstandingSummary,
      amcNotificationList: amcNotificationList ?? this.amcNotificationList,
      paymentReminderList: paymentReminderList ?? this.paymentReminderList,
      selectedUser: selectedUser ?? this.selectedUser,
      taskCurrentPage: taskCurrentPage ?? this.taskCurrentPage,
      taskItemsPerPage: taskItemsPerPage ?? this.taskItemsPerPage,
      taskTotalCount: taskTotalCount ?? this.taskTotalCount,
      selectedDateFilterIndex: clearDateFilterIndex
          ? null
          : (selectedDateFilterIndex ?? this.selectedDateFilterIndex),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      formattedFromDate: formattedFromDate ?? this.formattedFromDate,
      formattedToDate: formattedToDate ?? this.formattedToDate,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        tabIndex,
        hoverStates,
        isDashBoardLoading,
        isLoading,
        isLeadEnquiryReportLoading,
        isTaskInfoLoading,
        isAmcNotificationLoading,
        isPaymentReminderLoading,
        isLeadLoaded,
        isWorkLoaded,
        isCustomerLoaded,
        isTaskInfoLoaded,
        isDashboardCountLoaded,
        isWorkDashboardCountLoaded,
        isTaskOverviewLoaded,
        isAmcLoaded,
        isPaymentLoaded,
        isCustomerOutstandingSummaryLoaded,
        selectedLeadConversionValue,
        selectedLeadProgressValue,
        selectedTaskAllocationValue,
        selectedDashboardCountValue,
        selectedLeadCountKeyword,
        selectedWorkSummaryValue,
        selectedLeadEnquiryReportValue,
        conversionData,
        conversionCountData,
        workSummaryReportModel,
        leadProgressReport,
        followUpSummaryData,
        taskAllocationSummaryData,
        taskAllocationSummaryDataStatus,
        dashBoardCountModel,
        leadDashboardCountData,
        leadCountMap,
        taskCount,
        customersCount,
        taskInfoModel,
        departments,
        leadEnquiryReport,
        customerOutstandingSummary,
        amcNotificationList,
        paymentReminderList,
        selectedUser,
        taskCurrentPage,
        taskItemsPerPage,
        taskTotalCount,
        selectedDateFilterIndex,
        fromDate,
        toDate,
        formattedFromDate,
        formattedToDate,
        errorMessage,
      ];
}

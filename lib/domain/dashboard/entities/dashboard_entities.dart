class DashBoardCount {
  final int tp;
  final String title;
  final int dataCount;

  const DashBoardCount({
    required this.tp,
    required this.title,
    required this.dataCount,
  });
}

class TaskInfoDashboard {
  final int? customerId;
  final String? customerName;
  final List<DashboardTaskListItem> taskList;

  const TaskInfoDashboard({
    this.customerId,
    this.customerName,
    this.taskList = const [],
  });
}

class DashboardTaskListItem {
  final int? duration;
  final dynamic followup;
  final dynamic statusName;
  final int? taskTypeId;
  final String? taskTypeName;
  final int? taskTypeOrder;

  const DashboardTaskListItem({
    this.duration,
    this.followup,
    this.statusName,
    this.taskTypeId,
    this.taskTypeName,
    this.taskTypeOrder,
  });
}

class DashboardDepartment {
  final int? departmentId;
  final String? departmentName;
  final int? taskCount;
  final List<DashboardTask> tasks;

  const DashboardDepartment({
    this.departmentId,
    this.departmentName,
    this.taskCount,
    this.tasks = const [],
  });
}

class DashboardTask {
  final int? taskTypeId;
  final int? subTaskCount;
  final String? taskTypeName;

  const DashboardTask({
    this.taskTypeId,
    this.subTaskCount,
    this.taskTypeName,
  });
}

class FollowUpSummary {
  final String? toUserName;
  final int total;
  final String completed;
  final String pending;
  final String performanceRate;
  final int? toUserId;

  const FollowUpSummary({
    required this.toUserName,
    required this.total,
    required this.completed,
    required this.pending,
    required this.performanceRate,
    required this.toUserId,
  });
}

class LeadConversionChart {
  final String? enquirySource;
  final int? enquirySourceId;
  final int? leadCount;
  final String? convertedCount;
  final int? totalLeadCount;
  final String? totalConvertedCount;

  const LeadConversionChart({
    this.enquirySource,
    this.enquirySourceId,
    this.leadCount,
    this.convertedCount,
    this.totalLeadCount,
    this.totalConvertedCount,
  });
}

class CountLeadConversionChart {
  final int? totalLeadCount;
  final String? totalConvertedCount;

  const CountLeadConversionChart({
    this.totalLeadCount,
    this.totalConvertedCount,
  });
}

class LeadProgressReport {
  final String? statusName;
  final String? colorCode;
  final String percentage;
  final int count;
  final int statusId;

  const LeadProgressReport({
    required this.statusName,
    required this.colorCode,
    required this.percentage,
    required this.count,
    required this.statusId,
  });
}

class TaskAllocationSummary {
  final int toUserId;
  final String userDetailsName;
  final String totalTasks;
  final TaskStatusBreakdown statusBreakdown;

  const TaskAllocationSummary({
    required this.toUserId,
    required this.userDetailsName,
    required this.totalTasks,
    required this.statusBreakdown,
  });
}

class TaskStatusBreakdown {
  final int? completed;
  final int? inProgress;
  final int notStarted;

  const TaskStatusBreakdown({
    this.completed,
    this.inProgress,
    required this.notStarted,
  });
}

class TaskAllocationStatus {
  final String taskStatusName;
  final int count;

  const TaskAllocationStatus({
    required this.taskStatusName,
    required this.count,
  });
}

class WorkSummaryReport {
  final String? taskStatusName;
  final String? percentage;
  final int? customerCount;

  const WorkSummaryReport({
    this.taskStatusName,
    this.percentage,
    this.customerCount,
  });
}

class LeadEnquiryReport {
  final int enquiryForId;
  final String enquiryForName;
  final String colorCode;
  final int count;
  final String percentage;

  const LeadEnquiryReport({
    required this.enquiryForId,
    required this.enquiryForName,
    required this.colorCode,
    required this.count,
    required this.percentage,
  });
}

class CustomerOutstandingSummary {
  final int totalCustomers;
  final String totalProjectCost;
  final String totalReceived;
  final String totalBalance;

  const CustomerOutstandingSummary({
    required this.totalCustomers,
    required this.totalProjectCost,
    required this.totalReceived,
    required this.totalBalance,
  });
}

class AmcIntervalDetail {
  final String intervalDate;
  final int completedStatus;

  const AmcIntervalDetail({
    required this.intervalDate,
    required this.completedStatus,
  });
}

class AmcNotification {
  final String customerName;
  final String amcProductName;
  final String serviceName;
  final String serviceDate;
  final String staffName;
  final List<AmcIntervalDetail> intervalDetails;

  const AmcNotification({
    required this.customerName,
    required this.amcProductName,
    required this.serviceName,
    required this.serviceDate,
    required this.staffName,
    this.intervalDetails = const [],
  });
}

class PaymentReminder {
  final int customerId;
  final String customerName;
  final String reminderDate;
  final String balanceAmount;
  final String totalProjectCost;
  final String receiptAmount;
  final String paidPercentage;

  const PaymentReminder({
    this.customerId = 0,
    this.customerName = '',
    this.reminderDate = '',
    this.balanceAmount = '0',
    this.totalProjectCost = '0',
    this.receiptAmount = '0',
    this.paidPercentage = '0',
  });
}

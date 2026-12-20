import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';

class DashBoardCountDto {
  final int tp;
  final String title;
  final int dataCount;

  DashBoardCountDto({
    required this.tp,
    required this.title,
    required this.dataCount,
  });

  factory DashBoardCountDto.fromJson(Map<String, dynamic> json) =>
      DashBoardCountDto(
        tp: json["tp"],
        title: json["title"],
        dataCount: json["Data_Count"],
      );

  DashBoardCount toEntity() => DashBoardCount(
        tp: tp,
        title: title,
        dataCount: dataCount,
      );
}

class TaskInfoDashboardDto {
  final int? customerId;
  final String? customerName;
  final List<DashboardTaskListItemDto> taskList;

  TaskInfoDashboardDto({
    this.customerId,
    this.customerName,
    this.taskList = const [],
  });

  factory TaskInfoDashboardDto.fromJson(Map<String, dynamic> json) =>
      TaskInfoDashboardDto(
        customerId: json["Customer_Id"] ?? json["customerId"],
        customerName: json["Customer_Name"],
        taskList: json["taskList"] == null
            ? []
            : List<DashboardTaskListItemDto>.from(
                json["taskList"]!.map((x) => DashboardTaskListItemDto.fromJson(x)),
              ),
      );

  TaskInfoDashboard toEntity() => TaskInfoDashboard(
        customerId: customerId,
        customerName: customerName,
        taskList: taskList.map((e) => e.toEntity()).toList(),
      );
}

class DashboardTaskListItemDto {
  final int? duration;
  final dynamic followup;
  final dynamic statusName;
  final int? taskTypeId;
  final String? taskTypeName;
  final int? taskTypeOrder;

  DashboardTaskListItemDto({
    this.duration,
    this.followup,
    this.statusName,
    this.taskTypeId,
    this.taskTypeName,
    this.taskTypeOrder,
  });

  factory DashboardTaskListItemDto.fromJson(Map<String, dynamic> json) =>
      DashboardTaskListItemDto(
        duration: json["Duration"],
        followup: json["Followup"],
        statusName: json["Status_Name"],
        taskTypeId: json["Task_Type_Id"],
        taskTypeName: json["Task_Type_Name"],
        taskTypeOrder: json["Task_Type_Order"],
      );

  DashboardTaskListItem toEntity() => DashboardTaskListItem(
        duration: duration,
        followup: followup,
        statusName: statusName,
        taskTypeId: taskTypeId,
        taskTypeName: taskTypeName,
        taskTypeOrder: taskTypeOrder,
      );
}

class DashBoardTaskDto {
  final bool? success;
  final String? message;
  final dynamic data;

  DashBoardTaskDto({
    this.success,
    this.message,
    this.data,
  });

  factory DashBoardTaskDto.fromJson(Map<String, dynamic> json) =>
      DashBoardTaskDto(
        success: json["success"],
        message: json["message"],
        data: json["data"],
      );

  List<DashboardDepartment> getDepartments() {
    if (data == null) return [];
    try {
      if (data is List && data.isNotEmpty && data[0] is List) {
        final List<dynamic> departmentsList = data[0];
        return departmentsList
            .map((dept) => DashboardDepartmentDto.fromJson(dept).toEntity())
            .toList();
      } else if (data is List &&
          data.isNotEmpty &&
          data[0] is Map<String, dynamic>) {
        final List<dynamic> allItems = data;
        return allItems
            .where((item) =>
                item is Map<String, dynamic> &&
                item.containsKey("Department_Id"))
            .map((dept) => DashboardDepartmentDto.fromJson(dept).toEntity())
            .toList();
      }
    } catch (_) {}
    return [];
  }
}

class DashboardDepartmentDto {
  final int? departmentId;
  final String? departmentName;
  final int? taskCount;
  final List<DashboardTaskDto> tasks;

  DashboardDepartmentDto({
    this.departmentId,
    this.departmentName,
    this.taskCount,
    this.tasks = const [],
  });

  factory DashboardDepartmentDto.fromJson(Map<String, dynamic> json) =>
      DashboardDepartmentDto(
        departmentId: json["Department_Id"],
        departmentName: json["Department_Name"],
        taskCount: json["Task_Count"],
        tasks: json["Tasks"] == null
            ? []
            : List<DashboardTaskDto>.from(
                json["Tasks"].map((x) => DashboardTaskDto.fromJson(x)),
              ),
      );

  DashboardDepartment toEntity() => DashboardDepartment(
        departmentId: departmentId,
        departmentName: departmentName,
        taskCount: taskCount,
        tasks: tasks.map((e) => e.toEntity()).toList(),
      );
}

class DashboardTaskDto {
  final int? taskTypeId;
  final int? subTaskCount;
  final String? taskTypeName;

  DashboardTaskDto({
    this.taskTypeId,
    this.subTaskCount,
    this.taskTypeName,
  });

  factory DashboardTaskDto.fromJson(Map<String, dynamic> json) =>
      DashboardTaskDto(
        taskTypeId: json["Task_Type_Id"],
        subTaskCount: json["SubTask_Count"],
        taskTypeName: json["Task_Type_Name"],
      );

  DashboardTask toEntity() => DashboardTask(
        taskTypeId: taskTypeId,
        subTaskCount: subTaskCount,
        taskTypeName: taskTypeName,
      );
}

class FollowUpSummaryDto {
  final String? toUserName;
  final int total;
  final String completed;
  final String pending;
  final String performanceRate;
  final int? toUserId;

  FollowUpSummaryDto({
    required this.toUserName,
    required this.total,
    required this.completed,
    required this.pending,
    required this.performanceRate,
    required this.toUserId,
  });

  factory FollowUpSummaryDto.fromJson(Map<String, dynamic> json) =>
      FollowUpSummaryDto(
        toUserName: json["To_User_Name"],
        total: json["Total"],
        completed: json["Completed"],
        pending: json["Pending"],
        performanceRate: json["Performance_Rate"],
        toUserId: json["To_User_Id"],
      );

  FollowUpSummary toEntity() => FollowUpSummary(
        toUserName: toUserName,
        total: total,
        completed: completed,
        pending: pending,
        performanceRate: performanceRate,
        toUserId: toUserId,
      );
}

class LeadConversionChartDto {
  final String? enquirySource;
  final int? enquirySourceId;
  final int? leadCount;
  final String? convertedCount;

  LeadConversionChartDto({
    this.enquirySource,
    this.enquirySourceId,
    this.leadCount,
    this.convertedCount,
  });

  factory LeadConversionChartDto.fromJson(Map<String, dynamic> json) {
    int? parseId(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    return LeadConversionChartDto(
      enquirySource: json["Enquiry_Source"],
      enquirySourceId:
          parseId(json["Enquiry_Source_Id"]) ?? parseId(json["enquirySourceId"]),
      leadCount: parseId(json["leadCount"]) ?? parseId(json["LeadCount"]),
      convertedCount: json["convertedCount"]?.toString(),
    );
  }

  LeadConversionChart toEntity() => LeadConversionChart(
        enquirySource: enquirySource,
        enquirySourceId: enquirySourceId,
        leadCount: leadCount,
        convertedCount: convertedCount,
      );
}

class CountLeadConversionChartDto {
  final int? totalLeadCount;
  final String? totalConvertedCount;

  CountLeadConversionChartDto({
    this.totalLeadCount,
    this.totalConvertedCount,
  });

  factory CountLeadConversionChartDto.fromJson(Map<String, dynamic> json) =>
      CountLeadConversionChartDto(
        totalLeadCount: json['totalLeadCount'],
        totalConvertedCount: json['totalConvertedCount'],
      );

  CountLeadConversionChart toEntity() => CountLeadConversionChart(
        totalLeadCount: totalLeadCount,
        totalConvertedCount: totalConvertedCount,
      );
}

class LeadProgressReportDto {
  final String? statusName;
  final String? colorCode;
  final String percentage;
  final int count;
  final int statusId;

  LeadProgressReportDto({
    required this.statusName,
    required this.colorCode,
    required this.percentage,
    required this.count,
    required this.statusId,
  });

  factory LeadProgressReportDto.fromJson(Map<String, dynamic> json) =>
      LeadProgressReportDto(
        statusName: json["Status_Name"],
        colorCode: json["Color_Code"],
        percentage: json["Percentage"],
        count: int.tryParse(json["Count"]?.toString() ?? "0") ?? 0,
        statusId: int.tryParse(json["Status_Id"]?.toString() ?? "0") ?? 0,
      );

  LeadProgressReport toEntity() => LeadProgressReport(
        statusName: statusName,
        colorCode: colorCode,
        percentage: percentage,
        count: count,
        statusId: statusId,
      );
}

class TaskAllocationSummaryDto {
  final int toUserId;
  final String userDetailsName;
  final String totalTasks;
  final TaskStatusBreakdownDto statusBreakdown;

  TaskAllocationSummaryDto({
    required this.toUserId,
    required this.userDetailsName,
    required this.totalTasks,
    required this.statusBreakdown,
  });

  factory TaskAllocationSummaryDto.fromJson(Map<String, dynamic> json) =>
      TaskAllocationSummaryDto(
        toUserId: json["To_User_Id"],
        userDetailsName: json["User_Details_Name"],
        totalTasks: json["Total_Tasks"],
        statusBreakdown:
            TaskStatusBreakdownDto.fromJson(json["Status_Breakdown"]),
      );

  TaskAllocationSummary toEntity() => TaskAllocationSummary(
        toUserId: toUserId,
        userDetailsName: userDetailsName,
        totalTasks: totalTasks,
        statusBreakdown: statusBreakdown.toEntity(),
      );
}

class TaskStatusBreakdownDto {
  final int? completed;
  final int? inProgress;
  final int notStarted;

  TaskStatusBreakdownDto({
    this.completed,
    this.inProgress,
    required this.notStarted,
  });

  factory TaskStatusBreakdownDto.fromJson(Map<String, dynamic> json) =>
      TaskStatusBreakdownDto(
        completed: json["Completed"] ?? 0,
        inProgress: json["In Progress"] ?? 0,
        notStarted: json["Not Started"] ?? 0,
      );

  TaskStatusBreakdown toEntity() => TaskStatusBreakdown(
        completed: completed,
        inProgress: inProgress,
        notStarted: notStarted,
      );
}

class TaskAllocationStatusDto {
  final String taskStatusName;
  final int count;

  TaskAllocationStatusDto({
    required this.taskStatusName,
    required this.count,
  });

  factory TaskAllocationStatusDto.fromJson(Map<String, dynamic> json) =>
      TaskAllocationStatusDto(
        taskStatusName: json["Task_Status_Name"],
        count: json["Count"],
      );

  TaskAllocationStatus toEntity() => TaskAllocationStatus(
        taskStatusName: taskStatusName,
        count: count,
      );
}

class WorkSummaryReportDto {
  final String? taskStatusName;
  final String? percentage;
  final int? customerCount;

  WorkSummaryReportDto({
    this.taskStatusName,
    this.percentage,
    this.customerCount,
  });

  factory WorkSummaryReportDto.fromJson(Map<String, dynamic> json) =>
      WorkSummaryReportDto(
        taskStatusName: json["Task_Status_Name"],
        percentage: json["Percentage"],
        customerCount: json["Customer_Count"],
      );

  WorkSummaryReport toEntity() => WorkSummaryReport(
        taskStatusName: taskStatusName,
        percentage: percentage,
        customerCount: customerCount,
      );
}

class LeadEnquiryReportDto {
  final int enquiryForId;
  final String enquiryForName;
  final String colorCode;
  final int count;
  final String percentage;

  LeadEnquiryReportDto({
    required this.enquiryForId,
    required this.enquiryForName,
    required this.colorCode,
    required this.count,
    required this.percentage,
  });

  factory LeadEnquiryReportDto.fromJson(Map<String, dynamic> json) =>
      LeadEnquiryReportDto(
        enquiryForId:
            int.tryParse(json["Enquiry_For_Id"]?.toString() ?? "0") ?? 0,
        enquiryForName: json["Enquiry_For_Name"]?.toString() ?? "",
        colorCode: json["Color_Code"]?.toString() ?? "",
        count: int.tryParse(json["Count"]?.toString() ?? "0") ?? 0,
        percentage: json["Percentage"]?.toString() ?? "0",
      );

  LeadEnquiryReport toEntity() => LeadEnquiryReport(
        enquiryForId: enquiryForId,
        enquiryForName: enquiryForName,
        colorCode: colorCode,
        count: count,
        percentage: percentage,
      );
}

class CustomerOutstandingSummaryDto {
  final int totalCustomers;
  final String totalProjectCost;
  final String totalReceived;
  final String totalBalance;

  CustomerOutstandingSummaryDto({
    required this.totalCustomers,
    required this.totalProjectCost,
    required this.totalReceived,
    required this.totalBalance,
  });

  factory CustomerOutstandingSummaryDto.fromJson(Map<String, dynamic> json) =>
      CustomerOutstandingSummaryDto(
        totalCustomers:
            int.tryParse(json['Total_Customers']?.toString() ?? '0') ?? 0,
        totalProjectCost: json['Total_Project_Cost']?.toString() ?? '0.00',
        totalReceived: json['Total_Received']?.toString() ?? '0.00',
        totalBalance: json['Total_Balance']?.toString() ?? '0.00',
      );

  CustomerOutstandingSummary toEntity() => CustomerOutstandingSummary(
        totalCustomers: totalCustomers,
        totalProjectCost: totalProjectCost,
        totalReceived: totalReceived,
        totalBalance: totalBalance,
      );
}

class AmcNotificationDto {
  final String customerName;
  final String amcProductName;
  final String serviceName;
  final String serviceDate;
  final String staffName;
  final List<AmcIntervalDetailDto> intervalDetails;

  AmcNotificationDto({
    required this.customerName,
    required this.amcProductName,
    required this.serviceName,
    required this.serviceDate,
    required this.staffName,
    this.intervalDetails = const [],
  });

  factory AmcNotificationDto.fromJson(Map<String, dynamic> json) =>
      AmcNotificationDto(
        customerName: json['Customer_Name'] ?? '',
        amcProductName: json['AMC_Product_Name'] ?? '',
        serviceName: json['Service_Name'] ?? '',
        serviceDate: json['Service_Date'] ?? '',
        staffName: json['Staff_Name'] ?? '',
        intervalDetails: json['Interval_Details'] != null
            ? (json['Interval_Details'] as List)
                .map((v) => AmcIntervalDetailDto.fromJson(v))
                .toList()
            : [],
      );

  AmcNotification toEntity() => AmcNotification(
        customerName: customerName,
        amcProductName: amcProductName,
        serviceName: serviceName,
        serviceDate: serviceDate,
        staffName: staffName,
        intervalDetails: intervalDetails.map((e) => e.toEntity()).toList(),
      );
}

class AmcIntervalDetailDto {
  final String intervalDate;
  final int completedStatus;

  AmcIntervalDetailDto({
    required this.intervalDate,
    required this.completedStatus,
  });

  factory AmcIntervalDetailDto.fromJson(Map<String, dynamic> json) =>
      AmcIntervalDetailDto(
        intervalDate: json['Interval_Date'] ?? '',
        completedStatus: json['Completed_Status'] ?? 0,
      );

  AmcIntervalDetail toEntity() => AmcIntervalDetail(
        intervalDate: intervalDate,
        completedStatus: completedStatus,
      );
}

class PaymentReminderDto {
  final int customerId;
  final String customerName;
  final String reminderDate;
  final String balanceAmount;
  final String totalProjectCost;
  final String receiptAmount;
  final String paidPercentage;

  PaymentReminderDto({
    required this.customerId,
    required this.customerName,
    required this.reminderDate,
    required this.balanceAmount,
    required this.totalProjectCost,
    required this.receiptAmount,
    required this.paidPercentage,
  });

  factory PaymentReminderDto.fromJson(Map<String, dynamic> json) =>
      PaymentReminderDto(
        customerId: json['Customer_Id'] ?? 0,
        customerName: json['Customer_Name'] ?? '',
        reminderDate: json['Reminder_Date'] ?? '',
        balanceAmount: json['Balance_Amount'] ?? '0',
        totalProjectCost: json['Total_Project_Cost'] ?? '0',
        receiptAmount: json['Receipt_Amount'] ?? '0',
        paidPercentage: json['Paid_Percentage'] ?? '0',
      );

  PaymentReminder toEntity() => PaymentReminder(
        customerId: customerId,
        customerName: customerName,
        reminderDate: reminderDate,
        balanceAmount: balanceAmount,
        totalProjectCost: totalProjectCost,
        receiptAmount: receiptAmount,
        paidPercentage: paidPercentage,
      );
}

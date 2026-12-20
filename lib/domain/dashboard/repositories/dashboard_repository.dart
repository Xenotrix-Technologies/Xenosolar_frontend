import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';

abstract class DashboardRepository {
  Future<({List<DashboardDepartment> departments, String? errorMessage})>
      fetchDashBoardTaskData();

  Future<({List<TaskInfoDashboard> items, int totalCount, String? error})>
      getTaskInfoDashBoard({
    required int pageIndex1,
    required int pageIndex2,
  });

  Future<
      ({
        List<LeadConversionChart> conversionData,
        List<CountLeadConversionChart> conversionCountData,
      })> getLeadConversionChartData({
    required String fromDate,
    required String toDate,
    required int userId,
  });

  Future<List<LeadProgressReport>> getLeadProgressionReport({
    required String fromDate,
    required String toDate,
    required int userId,
  });

  Future<List<LeadEnquiryReport>> getLeadEnquiryReport({
    required String fromDate,
    required String toDate,
    required int userId,
  });

  Future<List<FollowUpSummary>> getFollowUpSummary();

  Future<
      ({
        List<TaskAllocationSummary> summaryData,
        List<TaskAllocationStatus> statusData,
        List<dynamic> taskCount,
      })> getTaskAllocationSummary({
    required bool isFilter,
    required DateTime fromDate,
    required DateTime toDate,
  });

  Future<List<DashBoardCount>> getDashBoardCount({
    required bool isFilter,
    required DateTime fromDate,
    required DateTime toDate,
    String? keyword,
  });

  Future<
      ({
        List<WorkSummaryReport> reportData,
        List<dynamic> customersCount,
      })> getWorkSummary({
    required bool isFilter,
    required DateTime fromDate,
    required DateTime toDate,
  });

  Future<({List<DashBoardCount> counts, Map<String, int> countMap})>
      getLeadDashboardCount({
    required String fromDate,
    required String toDate,
    required int userId,
  });

  Future<CustomerOutstandingSummary?> getCustomerOutstandingSummary();

  Future<List<AmcNotification>> getAmcNotifications({
    required String fromDate,
    required String toDate,
    required bool isDateCheck,
    required int userId,
  });

  Future<List<PaymentReminder>> getPaymentReminders({
    required String fromDate,
    required String toDate,
    required bool isDateCheck,
    required int userId,
  });
}

import 'package:flutter/foundation.dart';
import 'package:xeno_crm_flutter/domain/dashboard/entities/dashboard_entities.dart';
import 'package:xeno_crm_flutter/domain/dashboard/repositories/dashboard_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/dashboard/datasources/dashboard_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/dashboard/models/dashboard_dtos.dart';

List<TaskInfoDashboard> _parseTaskInfo(List<dynamic> data) =>
    data.map((item) => TaskInfoDashboardDto.fromJson(item).toEntity()).toList();

DashBoardTaskDto _parseDashBoardTask(Map<String, dynamic> data) =>
    DashBoardTaskDto.fromJson(data);

List<DashBoardCount> _parseDashBoardCount(List<dynamic> data) =>
    data.map((item) => DashBoardCountDto.fromJson(item).toEntity()).toList();

List<LeadConversionChart> _parseLeadConversion(List<dynamic> data) =>
    data
        .map((item) => LeadConversionChartDto.fromJson(item).toEntity())
        .toList();

List<CountLeadConversionChart> _parseLeadConversionCount(List<dynamic> data) =>
    data
        .map((item) => CountLeadConversionChartDto.fromJson(item).toEntity())
        .toList();

List<LeadProgressReport> _parseLeadProgress(List<dynamic> data) =>
    data
        .map((item) => LeadProgressReportDto.fromJson(item).toEntity())
        .toList();

List<LeadEnquiryReport> _parseLeadEnquiry(List<dynamic> data) =>
    data.map((item) => LeadEnquiryReportDto.fromJson(item).toEntity()).toList();

List<FollowUpSummary> _parseFollowUpSummary(List<dynamic> data) =>
    data.map((item) => FollowUpSummaryDto.fromJson(item).toEntity()).toList();

List<TaskAllocationSummary> _parseTaskAllocationSummary(List<dynamic> data) =>
    data
        .map((item) => TaskAllocationSummaryDto.fromJson(item).toEntity())
        .toList();

List<TaskAllocationStatus> _parseTaskAllocationStatus(List<dynamic> data) =>
    data
        .map((item) => TaskAllocationStatusDto.fromJson(item).toEntity())
        .toList();

List<WorkSummaryReport> _parseWorkSummary(List<dynamic> data) =>
    data.map((item) => WorkSummaryReportDto.fromJson(item).toEntity()).toList();

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepositoryImpl(this._remoteDataSource);

  @override
  Future<({List<DashboardDepartment> departments, String? errorMessage})>
      fetchDashBoardTaskData() async {
    try {
      final response = await _remoteDataSource.fetchDashBoardTaskData();
      if (response.statusCode == 200) {
        final dto = await compute(
          _parseDashBoardTask,
          response.data as Map<String, dynamic>,
        );
        if (dto.success == true) {
          return (departments: dto.getDepartments(), errorMessage: null);
        }
        return (
          departments: <DashboardDepartment>[],
          errorMessage: dto.message ?? 'Unknown error occurred',
        );
      }
      return (
        departments: <DashboardDepartment>[],
        errorMessage: 'Failed to load dashboard data: ${response.statusCode}',
      );
    } catch (error) {
      return (
        departments: <DashboardDepartment>[],
        errorMessage: 'Exception occurred: $error',
      );
    }
  }

  @override
  Future<({List<TaskInfoDashboard> items, int totalCount, String? error})>
      getTaskInfoDashBoard({
    required int pageIndex1,
    required int pageIndex2,
  }) async {
    try {
      final response = await _remoteDataSource.getTaskInfoDashBoard(
        pageIndex1: pageIndex1,
        pageIndex2: pageIndex2,
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null) {
          final dataitem = data['data'] as List<dynamic>;
          final tempData = await compute(_parseTaskInfo, dataitem);
          int totalCount = 0;
          if (tempData.isNotEmpty) {
            final lastRaw = dataitem.last;
            if (lastRaw is Map && lastRaw['tp'] == 2) {
              totalCount = lastRaw['Customer_Id'] ?? 0;
            }
            tempData.removeLast();
          }
          return (items: tempData, totalCount: totalCount, error: null);
        }
        return (items: <TaskInfoDashboard>[], totalCount: 0, error: null);
      }
      return (
        items: <TaskInfoDashboard>[],
        totalCount: 0,
        error: 'Server Error',
      );
    } catch (_) {
      return (
        items: <TaskInfoDashboard>[],
        totalCount: 0,
        error: 'An error occurred',
      );
    }
  }

  @override
  Future<
      ({
        List<LeadConversionChart> conversionData,
        List<CountLeadConversionChart> conversionCountData,
      })> getLeadConversionChartData({
    required String fromDate,
    required String toDate,
    required int userId,
  }) async {
    try {
      final response = await _remoteDataSource.getLeadConversionChartData(
        fromDate: fromDate,
        toDate: toDate,
        userId: userId,
      );
      if (response.statusCode == 200) {
        final List<dynamic> chartData = response.data[0];
        final List<dynamic> countData = response.data[1];
        return (
          conversionData: await compute(_parseLeadConversion, chartData),
          conversionCountData:
              await compute(_parseLeadConversionCount, countData),
        );
      }
    } catch (_) {}
    return (
      conversionData: <LeadConversionChart>[],
      conversionCountData: <CountLeadConversionChart>[],
    );
  }

  @override
  Future<List<LeadProgressReport>> getLeadProgressionReport({
    required String fromDate,
    required String toDate,
    required int userId,
  }) async {
    try {
      final response = await _remoteDataSource.getLeadProgressionReport(
        fromDate: fromDate,
        toDate: toDate,
        userId: userId,
      );
      if (response.statusCode == 200) {
        return await compute(
            _parseLeadProgress, response.data as List<dynamic>);
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<List<LeadEnquiryReport>> getLeadEnquiryReport({
    required String fromDate,
    required String toDate,
    required int userId,
  }) async {
    try {
      final response = await _remoteDataSource.getLeadEnquiryReport(
        fromDate: fromDate,
        toDate: toDate,
        userId: userId,
      );
      if (response.statusCode == 200) {
        return await compute(_parseLeadEnquiry, response.data as List<dynamic>);
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<List<FollowUpSummary>> getFollowUpSummary() async {
    try {
      final response = await _remoteDataSource.getFollowUpSummary();
      if (response.statusCode == 200) {
        return await compute(
            _parseFollowUpSummary, response.data as List<dynamic>);
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<
      ({
        List<TaskAllocationSummary> summaryData,
        List<TaskAllocationStatus> statusData,
        List<dynamic> taskCount,
      })> getTaskAllocationSummary({
    required bool isFilter,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final response = await _remoteDataSource.getTaskAllocationSummary(
        fromDate: fromDate,
        toDate: toDate,
        isFilter: isFilter,
      );
      if (response.statusCode == 200) {
        final List<dynamic> summary = response.data[0];
        final List<dynamic> status = response.data[1];
        final List<dynamic> taskCount = response.data[2];
        return (
          summaryData: await compute(_parseTaskAllocationSummary, summary),
          statusData: await compute(_parseTaskAllocationStatus, status),
          taskCount: taskCount,
        );
      }
    } catch (_) {}
    return (
      summaryData: <TaskAllocationSummary>[],
      statusData: <TaskAllocationStatus>[],
      taskCount: <dynamic>[],
    );
  }

  @override
  Future<List<DashBoardCount>> getDashBoardCount({
    required bool isFilter,
    required DateTime fromDate,
    required DateTime toDate,
    String? keyword,
  }) async {
    try {
      final response = await _remoteDataSource.getDashBoardCount(
        fromDate: fromDate,
        toDate: toDate,
        isFilter: isFilter,
        keyword: keyword,
      );
      if (response.statusCode == 200) {
        return await compute(
            _parseDashBoardCount, response.data as List<dynamic>);
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<
      ({
        List<WorkSummaryReport> reportData,
        List<dynamic> customersCount,
      })> getWorkSummary({
    required bool isFilter,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    try {
      final response = await _remoteDataSource.getWorkSummary(
        fromDate: fromDate,
        toDate: toDate,
        isFilter: isFilter,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data[0];
        final List<dynamic> customersCount = response.data[1];
        return (
          reportData: await compute(_parseWorkSummary, data),
          customersCount: customersCount,
        );
      }
    } catch (_) {}
    return (
      reportData: <WorkSummaryReport>[],
      customersCount: <dynamic>[],
    );
  }

  @override
  Future<({List<DashBoardCount> counts, Map<String, int> countMap})>
      getLeadDashboardCount({
    required String fromDate,
    required String toDate,
    required int userId,
  }) async {
    try {
      final response = await _remoteDataSource.getLeadDashboardCount(
        fromDate: fromDate,
        toDate: toDate,
        userId: userId,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final Map<String, int> map = {};
        final List<DashBoardCount> counts = [];
        if (data.isNotEmpty && data.first is Map) {
          final Map<String, dynamic> raw = data.first;
          raw.forEach((key, value) {
            final intValue = int.tryParse(value.toString()) ?? 0;
            map[key] = intValue;
            counts.add(DashBoardCount(
              tp: 1,
              title: key,
              dataCount: intValue,
            ));
          });
        }
        return (counts: counts, countMap: map);
      }
    } catch (_) {}
    return (counts: <DashBoardCount>[], countMap: <String, int>{});
  }

  @override
  Future<CustomerOutstandingSummary?> getCustomerOutstandingSummary() async {
    try {
      final response =
          await _remoteDataSource.getCustomerOutstandingSummary();
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data['data'] is List) {
          final list = data['data'] as List;
          if (list.isNotEmpty) {
            return CustomerOutstandingSummaryDto.fromJson(list.first)
                .toEntity();
          }
        } else if (data is List && data.isNotEmpty) {
          return CustomerOutstandingSummaryDto.fromJson(data.first).toEntity();
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<List<AmcNotification>> getAmcNotifications({
    required String fromDate,
    required String toDate,
    required bool isDateCheck,
    required int userId,
  }) async {
    try {
      final response = await _remoteDataSource.getAmcNotifications(
        fromDate: fromDate,
        toDate: toDate,
        isDateCheck: isDateCheck,
        userId: userId,
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data
              .map((item) => AmcNotificationDto.fromJson(item).toEntity())
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<List<PaymentReminder>> getPaymentReminders({
    required String fromDate,
    required String toDate,
    required bool isDateCheck,
    required int userId,
  }) async {
    try {
      final response = await _remoteDataSource.getPaymentReminders(
        fromDate: fromDate,
        toDate: toDate,
        isDateCheck: isDateCheck,
        userId: userId,
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data
              .map((item) => PaymentReminderDto.fromJson(item).toEntity())
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }
}

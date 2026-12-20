import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/domain/reports/repositories/reports_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/amc_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/serive_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/datasources/reports_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/attendance_record_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/balance_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/conversion_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/customer_outstanding_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/employee_summary_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/enquiry_for_summary_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/enquiry_source_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/follow_up_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/followup_amount_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/invoice_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/lead_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/lead_status_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/outstanding_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/payment_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/quotation_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/receipt_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/sales_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/stock_use_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/sub_contract_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/time_track_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/total_outstanding_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/upcoming_payment_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/warrenty_model.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/work_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_report_model.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsRemoteDataSource _ds;

  ReportsRepositoryImpl(this._ds);

  Future<List<T>> _fetch<T>(
    String endPoint,
    Map<String, dynamic> query,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final res = await _ds.fetchReport(endPoint, queryParameters: query);
    if (res.statusCode == 200 && res.data != null) {
      final data = res.data;
      final List<dynamic> list = data is List
          ? data
          : (data is Map && data['data'] is List ? data['data'] as List : []);
      return list.map((e) => fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  @override
  Future<List<AmcReportModeld>> searchAmcReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchAmcReport, query, AmcReportModeld.fromJson);

  @override
  Future<List<AttendanceRecord>> getAttendanceReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.getAttendanceByDate, query,
          AttendanceRecord.fromJson);

  @override
  Future<List<BalanceReportModel>> getBalanceReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.balanceReport, query, BalanceReportModel.fromJson);

  @override
  Future<List<ConversionModel>> searchConversionReport(
          Map<String, dynamic> query) =>
      _fetch(
          ApiEndpoints.searchConversionReport, query, ConversionModel.fromJson);

  @override
  Future<List<CustomerOutstandingReportModel>> getCustomerOutstandingReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.customerOutstandingReport, query,
          CustomerOutstandingReportModel.fromJson);

  @override
  Future<List<EmployeeSummaryModel>> getEmployeeSummaryReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.employeeSummaryReport, query,
          EmployeeSummaryModel.fromJson);

  @override
  Future<List<EnquiryForSummaryModel>> getEnquiryForSummaryReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.enquiryForSummaryReport, query,
          EnquiryForSummaryModel.fromJson);

  @override
  Future<List<EnquirySourceReportModel>> getEnquirySourceReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.getLeadReportByEnquirySource, query,
          EnquirySourceReportModel.fromJson);

  @override
  Future<List<ExpenseModel>> getExpenseReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.getExpenseReport, query, ExpenseModel.fromJson);

  @override
  Future<List<FollowupAmountReportModel>> getFollowupAmountReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.followupAmountReport, query,
          FollowupAmountReportModel.fromJson);

  @override
  Future<List<FollowUpReportModel>> searchFollowupReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchFollowupReports, query,
          FollowUpReportModel.fromJson);

  @override
  Future<List<InvoiceReportModel>> searchInvoiceReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchInvoiceReport, query,
          InvoiceReportModel.fromJson);

  @override
  Future<List<LeadReportModel>> searchLeadReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.leadReport, query, LeadReportModel.fromJson);

  @override
  Future<List<LeadStatusReportModel>> getLeadStatusReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.getLeadStatusReport, query,
          LeadStatusReportModel.fromJson);

  @override
  Future<List<PaymentReportModel>> getPaymentReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.getPaymentReport, query, PaymentReportModel.fromJson);

  @override
  Future<List<OutstandingReportModel>> getOutstandingReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.outstandingReport, query,
          OutstandingReportModel.fromJson);

  @override
  Future<List<TotalOutstandingReportModel>> getTotalOutstandingReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.totalOutstandingReport, query,
          TotalOutstandingReportModel.fromJson);

  @override
  Future<List<UpcomingPaymentReportModel>> getUpcomingPaymentReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.upcomingPaymentReport, query,
          UpcomingPaymentReportModel.fromJson);

  @override
  Future<List<QuotationReportModel>> searchQuotationReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchQuotationReports, query,
          QuotationReportModel.fromJson);

  @override
  Future<List<ReceiptReportModel>> searchReceiptReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchReceiptReport, query,
          ReceiptReportModel.fromJson);

  @override
  Future<List<SalesReportModel>> getSalesReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.getSalesReport, query, SalesReportModel.fromJson);

  @override
  Future<List<ServiceReportModel>> searchServiceReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchServiceReport, query,
          ServiceReportModel.fromJson);

  @override
  Future<List<StockUseReportModel>> searchStockUseReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchStockUseReport, query,
          StockUseReportModel.fromJson);

  @override
  Future<List<StockUseReportModel>> searchStockReturnReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchStockReturnReport, query,
          StockUseReportModel.fromJson);

  @override
  Future<List<SubContractReportModel>> getSubContractsReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.subContractsReport, query,
          SubContractReportModel.fromJson);

  @override
  Future<List<TaskReportModel>> searchTaskReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchTaskReport, query, TaskReportModel.fromJson);

  @override
  Future<List<TimeTrackModel>> getTimeTrackReport(
          Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.timeTrack, query, TimeTrackModel.fromJson);

  @override
  Future<List<WarrentyModel>> getWarrantyReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.warrentyReport, query, WarrentyModel.fromJson);

  @override
  Future<List<WorkReportModel>> searchWorkReport(Map<String, dynamic> query) =>
      _fetch(ApiEndpoints.searchWorkReport, query, WorkReportModel.fromJson);

  @override
  Future<List<dynamic>> searchWorkSummary(Map<String, dynamic> query) async {
    final res = await _ds.fetchReport(ApiEndpoints.searchWorkSummary,
        queryParameters: query);
    return (res.statusCode == 200 && res.data is List)
        ? res.data as List<dynamic>
        : [];
  }

  @override
  Future<List<dynamic>> getFeedbackReport(Map<String, dynamic> query) async {
    final res = await _ds.fetchReport(ApiEndpoints.feedbackReport,
        queryParameters: query);
    return (res.statusCode == 200 && res.data is List)
        ? res.data as List<dynamic>
        : [];
  }
}

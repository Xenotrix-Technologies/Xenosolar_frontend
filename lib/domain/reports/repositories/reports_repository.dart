import 'package:xeno_crm_flutter/infrastructure/customers/models/amc_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/serive_report_model.dart';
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

abstract class ReportsRepository {
  Future<List<AmcReportModeld>> searchAmcReport(Map<String, dynamic> query);
  Future<List<AttendanceRecord>> getAttendanceReport(Map<String, dynamic> query);
  Future<List<BalanceReportModel>> getBalanceReport(Map<String, dynamic> query);
  Future<List<ConversionModel>> searchConversionReport(Map<String, dynamic> query);
  Future<List<CustomerOutstandingReportModel>> getCustomerOutstandingReport(
      Map<String, dynamic> query);
  Future<List<EmployeeSummaryModel>> getEmployeeSummaryReport(
      Map<String, dynamic> query);
  Future<List<EnquiryForSummaryModel>> getEnquiryForSummaryReport(
      Map<String, dynamic> query);
  Future<List<EnquirySourceReportModel>> getEnquirySourceReport(
      Map<String, dynamic> query);
  Future<List<ExpenseModel>> getExpenseReport(Map<String, dynamic> query);
  Future<List<FollowupAmountReportModel>> getFollowupAmountReport(
      Map<String, dynamic> query);
  Future<List<FollowUpReportModel>> searchFollowupReport(
      Map<String, dynamic> query);
  Future<List<InvoiceReportModel>> searchInvoiceReport(
      Map<String, dynamic> query);
  Future<List<LeadReportModel>> searchLeadReport(Map<String, dynamic> query);
  Future<List<LeadStatusReportModel>> getLeadStatusReport(
      Map<String, dynamic> query);
  Future<List<PaymentReportModel>> getPaymentReport(Map<String, dynamic> query);
  Future<List<OutstandingReportModel>> getOutstandingReport(
      Map<String, dynamic> query);
  Future<List<TotalOutstandingReportModel>> getTotalOutstandingReport(
      Map<String, dynamic> query);
  Future<List<UpcomingPaymentReportModel>> getUpcomingPaymentReport(
      Map<String, dynamic> query);
  Future<List<QuotationReportModel>> searchQuotationReport(
      Map<String, dynamic> query);
  Future<List<ReceiptReportModel>> searchReceiptReport(
      Map<String, dynamic> query);
  Future<List<SalesReportModel>> getSalesReport(Map<String, dynamic> query);
  Future<List<ServiceReportModel>> searchServiceReport(
      Map<String, dynamic> query);
  Future<List<StockUseReportModel>> searchStockUseReport(
      Map<String, dynamic> query);
  Future<List<StockUseReportModel>> searchStockReturnReport(
      Map<String, dynamic> query);
  Future<List<SubContractReportModel>> getSubContractsReport(
      Map<String, dynamic> query);
  Future<List<TaskReportModel>> searchTaskReport(Map<String, dynamic> query);
  Future<List<TimeTrackModel>> getTimeTrackReport(Map<String, dynamic> query);
  Future<List<WarrentyModel>> getWarrantyReport(Map<String, dynamic> query);
  Future<List<WorkReportModel>> searchWorkReport(Map<String, dynamic> query);
  Future<List<dynamic>> searchWorkSummary(Map<String, dynamic> query);
  Future<List<dynamic>> getFeedbackReport(Map<String, dynamic> query);
}

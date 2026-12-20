import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/presentation/reports/pages/generic_report_page.dart';

class ReportCatalog {
  static Widget expenseReports() => GenericReportPage(
        title: 'Expense Reports',
        eventBuilder: (q) => LoadExpenseReportEvent(q),
        itemsSelector: (s) => s.expenseReports,
      );

  static Widget taskReports() => GenericReportPage(
        title: 'Task Reports',
        eventBuilder: (q) => LoadTaskReportEvent(q),
        itemsSelector: (s) => s.taskReports,
      );

  static Widget taskSummaryReports() => GenericReportPage(
        title: 'Task Summary Reports',
        eventBuilder: (q) => LoadTaskReportEvent(q),
        itemsSelector: (s) => s.taskReports,
      );

  static Widget customerTaskMonthReport() => GenericReportPage(
        title: 'Customer Task Month Report',
        eventBuilder: (q) => LoadTaskReportEvent(q),
        itemsSelector: (s) => s.taskReports,
      );

  static Widget complaintReports() => GenericReportPage(
        title: 'Complaint Reports',
        eventBuilder: (q) => LoadServiceReportEvent(q),
        itemsSelector: (s) => s.serviceReports,
      );

  static Widget periodicServiceReports() => GenericReportPage(
        title: 'Periodic Service Reports',
        eventBuilder: (q) => LoadAmcReportEvent(q),
        itemsSelector: (s) => s.amcReports,
      );

  static Widget outOfWarrantyReports() => GenericReportPage(
        title: 'Out Of Warranty Reports',
        eventBuilder: (q) => LoadWarrantyReportEvent(q),
        itemsSelector: (s) => s.warrantyReports,
      );

  static Widget upcomingWarrantyReports() => GenericReportPage(
        title: 'Upcoming Warranty Reports',
        eventBuilder: (q) => LoadWarrantyReportEvent(q),
        itemsSelector: (s) => s.warrantyReports,
      );

  static Widget conversionReports() => GenericReportPage(
        title: 'Conversion Reports',
        eventBuilder: (q) => LoadConversionReportEvent(q),
        itemsSelector: (s) => s.conversionReports,
      );

  static Widget invoiceReports() => GenericReportPage(
        title: 'Invoice Reports',
        eventBuilder: (q) => LoadInvoiceReportEvent(q),
        itemsSelector: (s) => s.invoiceReports,
      );

  static Widget workReports() => GenericReportPage(
        title: 'Work Reports',
        eventBuilder: (q) => LoadWorkReportEvent(q),
        itemsSelector: (s) => s.workReports,
      );

  static Widget stockReports() => GenericReportPage(
        title: 'Stock Reports',
        eventBuilder: (q) => LoadStockUseReportEvent(q),
        itemsSelector: (s) => s.stockUseReports,
      );

  static Widget stockUseReports() => GenericReportPage(
        title: 'Stock Use Reports',
        eventBuilder: (q) => LoadStockUseReportEvent(q),
        itemsSelector: (s) => s.stockUseReports,
      );

  static Widget stockReturnReports() => GenericReportPage(
        title: 'Stock Return Reports',
        eventBuilder: (q) => LoadStockReturnReportEvent(q),
        itemsSelector: (s) => s.stockReturnReports,
      );

  static Widget timeTrackReports() => GenericReportPage(
        title: 'Time Track Reports',
        eventBuilder: (q) => LoadTimeTrackReportEvent(q),
        itemsSelector: (s) => s.timeTrackReports,
      );

  static Widget enquirySourceReports() => GenericReportPage(
        title: 'Enquiry Source Reports',
        eventBuilder: (q) => LoadEnquirySourceReportEvent(q),
        itemsSelector: (s) => s.enquirySourceReports,
      );

  static Widget employeeSummaryReports() => GenericReportPage(
        title: 'Employee Summary Reports',
        eventBuilder: (q) => LoadEmployeeSummaryReportEvent(q),
        itemsSelector: (s) => s.employeeSummaryReports,
      );

  static Widget enquiryForSummaryReports() => GenericReportPage(
        title: 'Enquiry For Summary Reports',
        eventBuilder: (q) => LoadEnquiryForSummaryReportEvent(q),
        itemsSelector: (s) => s.enquiryForSummaryReports,
      );

  static Widget attendanceReports() => GenericReportPage(
        title: 'Attendance Reports',
        eventBuilder: (q) => LoadAttendanceReportEvent(q),
        itemsSelector: (s) => s.attendanceReports,
      );

  static Widget checkInReports() => GenericReportPage(
        title: 'Check-in Reports',
        eventBuilder: (q) => LoadAttendanceReportEvent(q),
        itemsSelector: (s) => s.attendanceReports,
      );

  static Widget followupReports() => GenericReportPage(
        title: 'Followup Reports',
        eventBuilder: (q) => LoadFollowupReportEvent(q),
        itemsSelector: (s) => s.followupReports,
      );

  static Widget followupAmountReport() => GenericReportPage(
        title: 'Followup Amount Report',
        eventBuilder: (q) => LoadFollowupAmountReportEvent(q),
        itemsSelector: (s) => s.followupAmountReports,
      );

  static Widget quotationReports() => GenericReportPage(
        title: 'Quotation Reports',
        eventBuilder: (q) => LoadQuotationReportEvent(q),
        itemsSelector: (s) => s.quotationReports,
      );

  static Widget leadReports() => GenericReportPage(
        title: 'Lead Reports',
        eventBuilder: (q) => LoadLeadReportEvent(q),
        itemsSelector: (s) => s.leadReports,
      );

  static Widget commissionReports() => GenericReportPage(
        title: 'Commission Reports',
        eventBuilder: (q) => LoadLeadReportEvent(q),
        itemsSelector: (s) => s.leadReports,
      );

  static Widget subContractReports() => GenericReportPage(
        title: 'Sub Contract Reports',
        eventBuilder: (q) => LoadSubContractReportEvent(q),
        itemsSelector: (s) => s.subContractReports,
      );

  static Widget solarLeadReports() => GenericReportPage(
        title: 'Solar Lead Reports',
        eventBuilder: (q) => LoadLeadReportEvent(q),
        itemsSelector: (s) => s.leadReports,
      );

  static Widget salesPipeline() => GenericReportPage(
        title: 'Sales Pipeline',
        eventBuilder: (q) => LoadLeadStatusReportEvent(q),
        itemsSelector: (s) => s.leadStatusReports,
      );

  static Widget balanceReports() => GenericReportPage(
        title: 'Balance Reports',
        eventBuilder: (q) => LoadBalanceReportEvent(q),
        itemsSelector: (s) => s.balanceReports,
      );

  static Widget paymentReports() => GenericReportPage(
        title: 'Payment Reports',
        eventBuilder: (q) => LoadPaymentReportEvent(q),
        itemsSelector: (s) => s.paymentReports,
      );

  static Widget receiptReports() => GenericReportPage(
        title: 'Receipt Reports',
        eventBuilder: (q) => LoadReceiptReportEvent(q),
        itemsSelector: (s) => s.receiptReports,
      );

  static Widget upcomingPaymentReports() => GenericReportPage(
        title: 'Upcoming Payment Reports',
        eventBuilder: (q) => LoadUpcomingPaymentReportEvent(q),
        itemsSelector: (s) => s.upcomingPaymentReports,
      );

  static Widget totalOutstandingReports() => GenericReportPage(
        title: 'Total Outstanding Reports',
        eventBuilder: (q) => LoadTotalOutstandingReportEvent(q),
        itemsSelector: (s) => s.totalOutstandingReports,
      );

  static Widget outstandingReports() => GenericReportPage(
        title: 'Outstanding Reports',
        eventBuilder: (q) => LoadOutstandingReportEvent(q),
        itemsSelector: (s) => s.outstandingReports,
      );

  static Widget customerOutstandingReports() => GenericReportPage(
        title: 'Customer Outstanding Reports',
        eventBuilder: (q) => LoadCustomerOutstandingReportEvent(q),
        itemsSelector: (s) => s.customerOutstandingReports,
      );

  static Widget salesReports() => GenericReportPage(
        title: 'Sales Reports',
        eventBuilder: (q) => LoadSalesReportEvent(q),
        itemsSelector: (s) => s.salesReports,
      );
}

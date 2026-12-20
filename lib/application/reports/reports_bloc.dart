import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/reports/repositories/reports_repository.dart';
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

abstract class ReportsEvent extends Equatable {
  const ReportsEvent();
  @override
  List<Object?> get props => [];
}

class LoadAmcReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadAmcReportEvent(this.query);
}

class LoadAttendanceReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadAttendanceReportEvent(this.query);
}

class LoadBalanceReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadBalanceReportEvent(this.query);
}

class LoadConversionReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadConversionReportEvent(this.query);
}

class LoadCustomerOutstandingReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadCustomerOutstandingReportEvent(this.query);
}

class LoadEmployeeSummaryReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadEmployeeSummaryReportEvent(this.query);
}

class LoadEnquiryForSummaryReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadEnquiryForSummaryReportEvent(this.query);
}

class LoadEnquirySourceReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadEnquirySourceReportEvent(this.query);
}

class LoadExpenseReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadExpenseReportEvent(this.query);
}

class LoadFollowupAmountReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadFollowupAmountReportEvent(this.query);
}

class LoadFollowupReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadFollowupReportEvent(this.query);
}

class LoadInvoiceReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadInvoiceReportEvent(this.query);
}

class LoadLeadReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadLeadReportEvent(this.query);
}

class LoadLeadStatusReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadLeadStatusReportEvent(this.query);
}

class LoadPaymentReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadPaymentReportEvent(this.query);
}

class LoadOutstandingReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadOutstandingReportEvent(this.query);
}

class LoadTotalOutstandingReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadTotalOutstandingReportEvent(this.query);
}

class LoadUpcomingPaymentReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadUpcomingPaymentReportEvent(this.query);
}

class LoadQuotationReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadQuotationReportEvent(this.query);
}

class LoadReceiptReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadReceiptReportEvent(this.query);
}

class LoadSalesReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadSalesReportEvent(this.query);
}

class LoadServiceReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadServiceReportEvent(this.query);
}

class LoadStockUseReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadStockUseReportEvent(this.query);
}

class LoadStockReturnReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadStockReturnReportEvent(this.query);
}

class LoadSubContractReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadSubContractReportEvent(this.query);
}

class LoadTaskReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadTaskReportEvent(this.query);
}

class LoadTimeTrackReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadTimeTrackReportEvent(this.query);
}

class LoadWarrantyReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadWarrantyReportEvent(this.query);
}

class LoadWorkReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadWorkReportEvent(this.query);
}

class LoadWorkSummaryReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadWorkSummaryReportEvent(this.query);
}

class LoadFeedbackReportEvent extends ReportsEvent {
  final Map<String, dynamic> query;
  const LoadFeedbackReportEvent(this.query);
}

class ReportsState extends Equatable {
  final bool isLoading;
  final List<AmcReportModeld> amcReports;
  final List<AttendanceRecord> attendanceReports;
  final List<BalanceReportModel> balanceReports;
  final List<ConversionModel> conversionReports;
  final List<CustomerOutstandingReportModel> customerOutstandingReports;
  final List<EmployeeSummaryModel> employeeSummaryReports;
  final List<EnquiryForSummaryModel> enquiryForSummaryReports;
  final List<EnquirySourceReportModel> enquirySourceReports;
  final List<ExpenseModel> expenseReports;
  final List<FollowupAmountReportModel> followupAmountReports;
  final List<FollowUpReportModel> followupReports;
  final List<InvoiceReportModel> invoiceReports;
  final List<LeadReportModel> leadReports;
  final List<LeadStatusReportModel> leadStatusReports;
  final List<PaymentReportModel> paymentReports;
  final List<OutstandingReportModel> outstandingReports;
  final List<TotalOutstandingReportModel> totalOutstandingReports;
  final List<UpcomingPaymentReportModel> upcomingPaymentReports;
  final List<QuotationReportModel> quotationReports;
  final List<ReceiptReportModel> receiptReports;
  final List<SalesReportModel> salesReports;
  final List<ServiceReportModel> serviceReports;
  final List<StockUseReportModel> stockUseReports;
  final List<StockUseReportModel> stockReturnReports;
  final List<SubContractReportModel> subContractReports;
  final List<TaskReportModel> taskReports;
  final List<TimeTrackModel> timeTrackReports;
  final List<WarrentyModel> warrantyReports;
  final List<WorkReportModel> workReports;
  final List<dynamic> workSummaryReports;
  final List<dynamic> feedbackReports;

  const ReportsState({
    this.isLoading = false,
    this.amcReports = const [],
    this.attendanceReports = const [],
    this.balanceReports = const [],
    this.conversionReports = const [],
    this.customerOutstandingReports = const [],
    this.employeeSummaryReports = const [],
    this.enquiryForSummaryReports = const [],
    this.enquirySourceReports = const [],
    this.expenseReports = const [],
    this.followupAmountReports = const [],
    this.followupReports = const [],
    this.invoiceReports = const [],
    this.leadReports = const [],
    this.leadStatusReports = const [],
    this.paymentReports = const [],
    this.outstandingReports = const [],
    this.totalOutstandingReports = const [],
    this.upcomingPaymentReports = const [],
    this.quotationReports = const [],
    this.receiptReports = const [],
    this.salesReports = const [],
    this.serviceReports = const [],
    this.stockUseReports = const [],
    this.stockReturnReports = const [],
    this.subContractReports = const [],
    this.taskReports = const [],
    this.timeTrackReports = const [],
    this.warrantyReports = const [],
    this.workReports = const [],
    this.workSummaryReports = const [],
    this.feedbackReports = const [],
  });

  ReportsState copyWith({
    bool? isLoading,
    List<AmcReportModeld>? amcReports,
    List<AttendanceRecord>? attendanceReports,
    List<BalanceReportModel>? balanceReports,
    List<ConversionModel>? conversionReports,
    List<CustomerOutstandingReportModel>? customerOutstandingReports,
    List<EmployeeSummaryModel>? employeeSummaryReports,
    List<EnquiryForSummaryModel>? enquiryForSummaryReports,
    List<EnquirySourceReportModel>? enquirySourceReports,
    List<ExpenseModel>? expenseReports,
    List<FollowupAmountReportModel>? followupAmountReports,
    List<FollowUpReportModel>? followupReports,
    List<InvoiceReportModel>? invoiceReports,
    List<LeadReportModel>? leadReports,
    List<LeadStatusReportModel>? leadStatusReports,
    List<PaymentReportModel>? paymentReports,
    List<OutstandingReportModel>? outstandingReports,
    List<TotalOutstandingReportModel>? totalOutstandingReports,
    List<UpcomingPaymentReportModel>? upcomingPaymentReports,
    List<QuotationReportModel>? quotationReports,
    List<ReceiptReportModel>? receiptReports,
    List<SalesReportModel>? salesReports,
    List<ServiceReportModel>? serviceReports,
    List<StockUseReportModel>? stockUseReports,
    List<StockUseReportModel>? stockReturnReports,
    List<SubContractReportModel>? subContractReports,
    List<TaskReportModel>? taskReports,
    List<TimeTrackModel>? timeTrackReports,
    List<WarrentyModel>? warrantyReports,
    List<WorkReportModel>? workReports,
    List<dynamic>? workSummaryReports,
    List<dynamic>? feedbackReports,
  }) {
    return ReportsState(
      isLoading: isLoading ?? this.isLoading,
      amcReports: amcReports ?? this.amcReports,
      attendanceReports: attendanceReports ?? this.attendanceReports,
      balanceReports: balanceReports ?? this.balanceReports,
      conversionReports: conversionReports ?? this.conversionReports,
      customerOutstandingReports:
          customerOutstandingReports ?? this.customerOutstandingReports,
      employeeSummaryReports:
          employeeSummaryReports ?? this.employeeSummaryReports,
      enquiryForSummaryReports:
          enquiryForSummaryReports ?? this.enquiryForSummaryReports,
      enquirySourceReports: enquirySourceReports ?? this.enquirySourceReports,
      expenseReports: expenseReports ?? this.expenseReports,
      followupAmountReports:
          followupAmountReports ?? this.followupAmountReports,
      followupReports: followupReports ?? this.followupReports,
      invoiceReports: invoiceReports ?? this.invoiceReports,
      leadReports: leadReports ?? this.leadReports,
      leadStatusReports: leadStatusReports ?? this.leadStatusReports,
      paymentReports: paymentReports ?? this.paymentReports,
      outstandingReports: outstandingReports ?? this.outstandingReports,
      totalOutstandingReports:
          totalOutstandingReports ?? this.totalOutstandingReports,
      upcomingPaymentReports:
          upcomingPaymentReports ?? this.upcomingPaymentReports,
      quotationReports: quotationReports ?? this.quotationReports,
      receiptReports: receiptReports ?? this.receiptReports,
      salesReports: salesReports ?? this.salesReports,
      serviceReports: serviceReports ?? this.serviceReports,
      stockUseReports: stockUseReports ?? this.stockUseReports,
      stockReturnReports: stockReturnReports ?? this.stockReturnReports,
      subContractReports: subContractReports ?? this.subContractReports,
      taskReports: taskReports ?? this.taskReports,
      timeTrackReports: timeTrackReports ?? this.timeTrackReports,
      warrantyReports: warrantyReports ?? this.warrantyReports,
      workReports: workReports ?? this.workReports,
      workSummaryReports: workSummaryReports ?? this.workSummaryReports,
      feedbackReports: feedbackReports ?? this.feedbackReports,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        amcReports,
        attendanceReports,
        balanceReports,
        conversionReports,
        customerOutstandingReports,
        employeeSummaryReports,
        enquiryForSummaryReports,
        enquirySourceReports,
        expenseReports,
        followupAmountReports,
        followupReports,
        invoiceReports,
        leadReports,
        leadStatusReports,
        paymentReports,
        outstandingReports,
        totalOutstandingReports,
        upcomingPaymentReports,
        quotationReports,
        receiptReports,
        salesReports,
        serviceReports,
        stockUseReports,
        stockReturnReports,
        subContractReports,
        taskReports,
        timeTrackReports,
        warrantyReports,
        workReports,
        workSummaryReports,
        feedbackReports,
      ];
}

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final ReportsRepository _repository;

  ReportsBloc(this._repository) : super(const ReportsState()) {
    on<LoadAmcReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchAmcReport(e.query);
      emit(state.copyWith(isLoading: false, amcReports: list));
    });
    on<LoadAttendanceReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getAttendanceReport(e.query);
      emit(state.copyWith(isLoading: false, attendanceReports: list));
    });
    on<LoadBalanceReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getBalanceReport(e.query);
      emit(state.copyWith(isLoading: false, balanceReports: list));
    });
    on<LoadConversionReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchConversionReport(e.query);
      emit(state.copyWith(isLoading: false, conversionReports: list));
    });
    on<LoadCustomerOutstandingReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getCustomerOutstandingReport(e.query);
      emit(state.copyWith(isLoading: false, customerOutstandingReports: list));
    });
    on<LoadEmployeeSummaryReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getEmployeeSummaryReport(e.query);
      emit(state.copyWith(isLoading: false, employeeSummaryReports: list));
    });
    on<LoadEnquiryForSummaryReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getEnquiryForSummaryReport(e.query);
      emit(state.copyWith(isLoading: false, enquiryForSummaryReports: list));
    });
    on<LoadEnquirySourceReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getEnquirySourceReport(e.query);
      emit(state.copyWith(isLoading: false, enquirySourceReports: list));
    });
    on<LoadExpenseReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getExpenseReport(e.query);
      emit(state.copyWith(isLoading: false, expenseReports: list));
    });
    on<LoadFollowupAmountReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getFollowupAmountReport(e.query);
      emit(state.copyWith(isLoading: false, followupAmountReports: list));
    });
    on<LoadFollowupReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchFollowupReport(e.query);
      emit(state.copyWith(isLoading: false, followupReports: list));
    });
    on<LoadInvoiceReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchInvoiceReport(e.query);
      emit(state.copyWith(isLoading: false, invoiceReports: list));
    });
    on<LoadLeadReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchLeadReport(e.query);
      emit(state.copyWith(isLoading: false, leadReports: list));
    });
    on<LoadLeadStatusReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getLeadStatusReport(e.query);
      emit(state.copyWith(isLoading: false, leadStatusReports: list));
    });
    on<LoadPaymentReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getPaymentReport(e.query);
      emit(state.copyWith(isLoading: false, paymentReports: list));
    });
    on<LoadOutstandingReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getOutstandingReport(e.query);
      emit(state.copyWith(isLoading: false, outstandingReports: list));
    });
    on<LoadTotalOutstandingReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getTotalOutstandingReport(e.query);
      emit(state.copyWith(isLoading: false, totalOutstandingReports: list));
    });
    on<LoadUpcomingPaymentReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getUpcomingPaymentReport(e.query);
      emit(state.copyWith(isLoading: false, upcomingPaymentReports: list));
    });
    on<LoadQuotationReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchQuotationReport(e.query);
      emit(state.copyWith(isLoading: false, quotationReports: list));
    });
    on<LoadReceiptReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchReceiptReport(e.query);
      emit(state.copyWith(isLoading: false, receiptReports: list));
    });
    on<LoadSalesReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getSalesReport(e.query);
      emit(state.copyWith(isLoading: false, salesReports: list));
    });
    on<LoadServiceReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchServiceReport(e.query);
      emit(state.copyWith(isLoading: false, serviceReports: list));
    });
    on<LoadStockUseReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchStockUseReport(e.query);
      emit(state.copyWith(isLoading: false, stockUseReports: list));
    });
    on<LoadStockReturnReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchStockReturnReport(e.query);
      emit(state.copyWith(isLoading: false, stockReturnReports: list));
    });
    on<LoadSubContractReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getSubContractsReport(e.query);
      emit(state.copyWith(isLoading: false, subContractReports: list));
    });
    on<LoadTaskReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchTaskReport(e.query);
      emit(state.copyWith(isLoading: false, taskReports: list));
    });
    on<LoadTimeTrackReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getTimeTrackReport(e.query);
      emit(state.copyWith(isLoading: false, timeTrackReports: list));
    });
    on<LoadWarrantyReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getWarrantyReport(e.query);
      emit(state.copyWith(isLoading: false, warrantyReports: list));
    });
    on<LoadWorkReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchWorkReport(e.query);
      emit(state.copyWith(isLoading: false, workReports: list));
    });
    on<LoadWorkSummaryReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.searchWorkSummary(e.query);
      emit(state.copyWith(isLoading: false, workSummaryReports: list));
    });
    on<LoadFeedbackReportEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getFeedbackReport(e.query);
      emit(state.copyWith(isLoading: false, feedbackReports: list));
    });
  }
}

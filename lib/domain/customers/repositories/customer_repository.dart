import 'dart:typed_data';
import 'package:xeno_crm_flutter/infrastructure/customers/models/amc_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/customer_invoice_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/document_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/get_quotation_master_id_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/get_refund_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/hsn_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/invoice_print_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/invoice_tab_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/mandatory_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_schedule_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/quotaion_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/quotation_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/reciept_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/serive_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/service_detail_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_customer_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_document_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_history_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_user_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/user_location_model.dart';
import 'package:xeno_crm_flutter/infrastructure/dashboard/models/dashboard_dtos.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/custom_field_by_status.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

abstract class CustomerRepository {
  // Customer list
  Future<({List<SearchLeadModel> items, int totalCount})> searchCustomers({
    required String search,
    required String isDate,
    required String fromDate,
    required String toDate,
    required String toUserId,
    required int loginUserId,
    required String status,
    required int startLimit,
    required int endLimit,
    required String enquiryFor,
    required String enquirySource,
    required int orderBy,
    required String sortOrder,
    required String entryType,
  });

  Future<List<MandatoryStatusModel>> getCustomerStatuses();
  Future<bool> deleteCustomer(String custId);
  Future<bool> removeRegistration(String customerId);

  // Tasks
  Future<List<TaskCustomerModel>> getTaskList(String customerId);
  Future<List<TaskDetails>> getTaskDetails(String taskId);
  Future<bool> saveTask(Map<String, dynamic> payload);
  Future<bool> deleteTask(String taskId);
  Future<List<DashboardDepartmentDto>> getCustomerTaskOverview(String customerId);
  Future<List<TaskHistoryModel>> fetchTaskHistory(String taskId);
  Future<List<TaskUserListModel>> getTaskUsers(int taskMasterId);
  Future<List<TaskDocumentList>> getTaskDocuments(String customerId);

  // Services / Complaints
  Future<List<ServiceReportModel>> getServiceList(String customerId);
  Future<List<ServiceDetailsModel>> getServiceDetails(String serviceId);
  Future<bool> saveService(Map<String, dynamic> payload);
  Future<bool> deleteService(String serviceId);

  // AMC
  Future<List<AmcReportModeld>> getAmcList(String customerId);
  Future<bool> saveAmc(Map<String, dynamic> payload);
  Future<bool> deleteAmc(String amcId);

  // Quotations
  Future<List<QuatationListModel>> getQuotationList(String customerId);
  Future<List<GetQuotationbyMasterIdmodel>> getQuotationByMasterId(String masterId);
  Future<dynamic> saveQuotation(Map<String, dynamic> payload);
  Future<bool> deleteQuotation(String quotationId);
  Future<List<QuotationTypeModel>> getQuotationTypes();
  Future<List<CustomFieldByStatusId>> getCustomFieldsByQuotationId();
  Future<dynamic> loadQuotationFromCustomFields(Map<String, dynamic> payload);
  Future<Uint8List?> getQuotationMasterPdfBytes(String masterId);
  Future<bool> saveStructureMaterials(Map<String, dynamic> payload);
  Future<List<dynamic>> getProfitList(String customerId);

  // Payments, Receipts, Refunds, Expenses
  Future<List<PaymentModel>> getPaymentList(String customerId);
  Future<bool> savePayment(Map<String, dynamic> payload);
  Future<bool> deletePayment(String paymentId);
  Future<List<ReceiptListModel>> getReceiptList(String customerId);
  Future<bool> saveReceipt(Map<String, dynamic> payload);
  Future<bool> deleteReceipt(String receiptId);
  Future<List<RefundData>> getRefundDetails(String customerId);
  Future<bool> saveRefund(Map<String, dynamic> payload);
  Future<List<ExpenseModel>> getExpenseList(String customerId);
  Future<List<ExpenseTypeModel>> getExpenseTypes();
  Future<bool> saveExpense(Map<String, dynamic> payload);
  Future<bool> deleteExpense(String expenseId);
  Future<List<CustomerInvoice>> getInvoiceList(String customerId);
  Future<bool> saveInvoice(Map<String, dynamic> payload);
  Future<dynamic> getInvoiceReceiptTotal(String customerId);

  // Documents & Location & PDFs
  Future<List<DocumentListModel>> getDocuments(String customerId);
  Future<bool> deleteImage(String imageId);
  Future<List<UserLocationModel>> getUserLocationDetails(String customerId);
  Future<Uint8List?> getAnnexurePdfBytes(String endpoint);

  // Invoice Tab
  Future<({bool success, String message})> saveInvoiceTab(Map<String, dynamic> data);
  Future<List<InvoiceTabModel>> getInvoiceByCustomer(String customerId);
  Future<List<InvoiceTabModel>> getInvoiceDetails(String invoiceMasterId);
  Future<bool> deleteInvoiceTab(String invoiceId);
  Future<List<HSNModel>> getHSNDetails(String invoiceMasterId);
  Future<List<InvoicePrintItemModel>> getInvoicePrintItems(String invoiceMasterId);
  Future<List<ItemListModel>> searchItemListPurchase();
  Future<List<Item>> getItemsFromQuotation(String quotationId);

  // Payment Schedule
  Future<List<PaymentScheduleModel>> getPaymentScheduleList(String customerId);
  Future<bool> savePaymentSchedule(Map<String, dynamic> payload);
  Future<bool> deletePaymentSchedule(String scheduleId);
}

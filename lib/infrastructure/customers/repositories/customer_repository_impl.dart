import 'dart:typed_data';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/datasources/customer_remote_datasource.dart';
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

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource _remoteDataSource;

  CustomerRepositoryImpl(this._remoteDataSource);

  @override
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
  }) async {
    final response = await _remoteDataSource.searchCustomers(
      search: search,
      isDate: isDate,
      fromDate: fromDate,
      toDate: toDate,
      toUserId: toUserId,
      loginUserId: loginUserId,
      status: status,
      startLimit: startLimit,
      endLimit: endLimit,
      enquiryFor: enquiryFor,
      enquirySource: enquirySource,
      orderBy: orderBy,
      sortOrder: sortOrder,
      entryType: entryType,
    );

    if (response.statusCode == 200 && response.data is List) {
      final allItems = (response.data as List<dynamic>)
          .map((item) => SearchLeadModel.fromJson(item))
          .toList();
      final items = allItems.where((item) => item.tp == 1).toList();
      int totalCount = 0;
      final metadataIndex = allItems.indexWhere((item) => item.tp == 2);
      if (metadataIndex != -1) {
        totalCount = allItems[metadataIndex].customerId;
      }
      return (items: items, totalCount: totalCount);
    }
    throw Exception('Server Error');
  }

  @override
  Future<List<MandatoryStatusModel>> getCustomerStatuses() async {
    final response = await _remoteDataSource.getCustomerStatuses();
    if (response.statusCode == 200 && response.data is List) {
      return (response.data as List<dynamic>)
          .map((item) => MandatoryStatusModel.fromJson(item))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> deleteCustomer(String custId) async {
    final response = await _remoteDataSource.deleteCustomer(custId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> removeRegistration(String customerId) async {
    final response = await _remoteDataSource.removeRegistration(customerId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<TaskCustomerModel>> getTaskList(String customerId) async {
    final response = await _remoteDataSource.getTaskList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => TaskCustomerModel.fromJson(item))
          .toList();
    }
    return [];
  }

  @override
  Future<List<TaskDetails>> getTaskDetails(String taskId) async {
    final response = await _remoteDataSource.getTaskDetails(taskId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => TaskDetails.fromJson(item))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveTask(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveTask(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deleteTask(String taskId) async {
    final response = await _remoteDataSource.deleteTask(taskId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<DashboardDepartmentDto>> getCustomerTaskOverview(
      String customerId) async {
    final response = await _remoteDataSource.getCustomerTaskOverview(customerId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        return (data['data'] as List<dynamic>)
            .map((e) => DashboardDepartmentDto.fromJson(e))
            .toList();
      } else if (data is List) {
        return data
            .map((e) => DashboardDepartmentDto.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<List<TaskHistoryModel>> fetchTaskHistory(String taskId) async {
    final response = await _remoteDataSource.fetchTaskHistory(taskId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => TaskHistoryModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<TaskUserListModel>> getTaskUsers(int taskMasterId) async {
    final response = await _remoteDataSource.getTaskUsers(taskMasterId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => TaskUserListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<TaskDocumentList>> getTaskDocuments(String customerId) async {
    final response = await _remoteDataSource.getTaskDocuments(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => TaskDocumentList.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ServiceReportModel>> getServiceList(String customerId) async {
    final response = await _remoteDataSource.getServiceList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => ServiceReportModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ServiceDetailsModel>> getServiceDetails(String serviceId) async {
    final response = await _remoteDataSource.getServiceDetails(serviceId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => ServiceDetailsModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveService(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveService(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deleteService(String serviceId) async {
    final response = await _remoteDataSource.deleteService(serviceId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<AmcReportModeld>> getAmcList(String customerId) async {
    final response = await _remoteDataSource.getAmcList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => AmcReportModeld.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveAmc(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveAmc(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deleteAmc(String amcId) async {
    final response = await _remoteDataSource.deleteAmc(amcId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<QuatationListModel>> getQuotationList(String customerId) async {
    final response = await _remoteDataSource.getQuotationList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => QuatationListModel.fromMap(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<GetQuotationbyMasterIdmodel>> getQuotationByMasterId(
      String masterId) async {
    final response = await _remoteDataSource.getQuotationByMasterId(masterId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => GetQuotationbyMasterIdmodel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<dynamic> saveQuotation(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveQuotation(payload);
    if (response != null && response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<bool> deleteQuotation(String quotationId) async {
    final response = await _remoteDataSource.deleteQuotation(quotationId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<QuotationTypeModel>> getQuotationTypes() async {
    final response = await _remoteDataSource.getQuotationTypes();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => QuotationTypeModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<CustomFieldByStatusId>> getCustomFieldsByQuotationId() async {
    final response = await _remoteDataSource.getCustomFieldsByQuotationId();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => CustomFieldByStatusId.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<dynamic> loadQuotationFromCustomFields(
      Map<String, dynamic> payload) async {
    final response =
        await _remoteDataSource.loadQuotationFromCustomFields(payload);
    if (response != null && response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<Uint8List?> getQuotationMasterPdfBytes(String masterId) async {
    final response =
        await _remoteDataSource.getQuotationMasterPdfBytes(masterId);
    if (response.statusCode == 200 && response.data is Uint8List) {
      return response.data as Uint8List;
    } else if (response.statusCode == 200 && response.data is List<int>) {
      return Uint8List.fromList(response.data as List<int>);
    }
    return null;
  }

  @override
  Future<bool> saveStructureMaterials(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveStructureMaterials(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<dynamic>> getProfitList(String customerId) async {
    final response = await _remoteDataSource.getProfitList(customerId);
    if (response.statusCode == 200 && response.data is List) {
      return response.data as List<dynamic>;
    }
    return [];
  }

  @override
  Future<List<PaymentModel>> getPaymentList(String customerId) async {
    final response = await _remoteDataSource.getPaymentList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => PaymentModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> savePayment(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.savePayment(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deletePayment(String paymentId) async {
    final response = await _remoteDataSource.deletePayment(paymentId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<ReceiptListModel>> getReceiptList(String customerId) async {
    final response = await _remoteDataSource.getReceiptList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => ReceiptListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveReceipt(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveReceipt(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deleteReceipt(String receiptId) async {
    final response = await _remoteDataSource.deleteReceipt(receiptId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<RefundData>> getRefundDetails(String customerId) async {
    final response = await _remoteDataSource.getRefundDetails(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => RefundData.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveRefund(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveRefund(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<ExpenseModel>> getExpenseList(String customerId) async {
    final response = await _remoteDataSource.getExpenseList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => ExpenseModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ExpenseTypeModel>> getExpenseTypes() async {
    final response = await _remoteDataSource.getExpenseTypes();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => ExpenseTypeModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<bool> saveExpense(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveExpense(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deleteExpense(String expenseId) async {
    final response = await _remoteDataSource.deleteExpense(expenseId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<CustomerInvoice>> getInvoiceList(String customerId) async {
    final response = await _remoteDataSource.getInvoiceList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => CustomerInvoice.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveInvoice(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveInvoice(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<dynamic> getInvoiceReceiptTotal(String customerId) async {
    final response = await _remoteDataSource.getInvoiceReceiptTotal(customerId);
    if (response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<List<DocumentListModel>> getDocuments(String customerId) async {
    final response = await _remoteDataSource.getDocuments(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => DocumentListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> deleteImage(String imageId) async {
    final response = await _remoteDataSource.deleteImage(imageId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<UserLocationModel>> getUserLocationDetails(
      String customerId) async {
    final response = await _remoteDataSource.getUserLocationDetails(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => UserLocationModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<Uint8List?> getAnnexurePdfBytes(String endpoint) async {
    final response = await _remoteDataSource.getAnnexurePdfBytes(endpoint);
    if (response.statusCode == 200 && response.data is Uint8List) {
      return response.data as Uint8List;
    } else if (response.statusCode == 200 && response.data is List<int>) {
      return Uint8List.fromList(response.data as List<int>);
    }
    return null;
  }

  @override
  Future<({bool success, String message})> saveInvoiceTab(
      Map<String, dynamic> data) async {
    final response = await _remoteDataSource.saveInvoiceTab(data);
    if (response != null && response.statusCode == 200) {
      final resData = response.data;
      if (resData != null) {
        final message = resData['message']?.toString() ?? '';
        final error = resData['error']?.toString() ?? '';
        if (error == 'true') {
          return (success: false, message: message);
        }
        return (success: true, message: message);
      }
      return (success: true, message: '');
    }
    return (success: false, message: 'Server Error');
  }

  @override
  Future<List<InvoiceTabModel>> getInvoiceByCustomer(String customerId) async {
    final response = await _remoteDataSource.getInvoiceByCustomer(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => InvoiceTabModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<InvoiceTabModel>> getInvoiceDetails(
      String invoiceMasterId) async {
    final response = await _remoteDataSource.getInvoiceDetails(invoiceMasterId);
    if (response.statusCode == 200 && response.data != null) {
      final newData = response.data[0] as List<dynamic>;
      return newData.map((e) => InvoiceTabModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<bool> deleteInvoiceTab(String invoiceId) async {
    final response = await _remoteDataSource.deleteInvoiceTab(invoiceId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<HSNModel>> getHSNDetails(String invoiceMasterId) async {
    final response = await _remoteDataSource.getHSNDetails(invoiceMasterId);
    if (response.statusCode == 200 && response.data != null) {
      final newData = response.data[0] as List<dynamic>;
      return newData.map((e) => HSNModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<InvoicePrintItemModel>> getInvoicePrintItems(
      String invoiceMasterId) async {
    final response =
        await _remoteDataSource.getInvoicePrintItems(invoiceMasterId);
    if (response.statusCode == 200 && response.data != null) {
      final newData = response.data[0] as List<dynamic>;
      return newData.map((e) => InvoicePrintItemModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<ItemListModel>> searchItemListPurchase() async {
    final response = await _remoteDataSource.searchItemListPurchase();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => ItemListModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<Item>> getItemsFromQuotation(String quotationId) async {
    final response = await _remoteDataSource.getItemsFromQuotation(quotationId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => Item.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<PaymentScheduleModel>> getPaymentScheduleList(
      String customerId) async {
    final response = await _remoteDataSource.getPaymentScheduleList(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((e) => PaymentScheduleModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> savePaymentSchedule(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.savePaymentSchedule(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deletePaymentSchedule(String scheduleId) async {
    final response = await _remoteDataSource.deletePaymentSchedule(scheduleId);
    return response != null && response.statusCode == 200;
  }
}

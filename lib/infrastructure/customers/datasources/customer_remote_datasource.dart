import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class CustomerRemoteDataSource {
  final ApiClient _apiClient;

  CustomerRemoteDataSource(this._apiClient);

  Future<Response> searchCustomers({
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
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.searchCustomer}?Customer_Name_=$search&Is_Date_=$isDate&Fromdate_=$fromDate&Todate_=$toDate&To_User_Id_=$toUserId&Login_User_Id_=$loginUserId&Status_Id_=$status&Page_Index1_=$startLimit&Page_Index2_=$endLimit&Enquiry_For_Id_=$enquiryFor&Enquiry_Source_Id_=$enquirySource&User_Details_Id_=$loginUserId&Order_By_=$orderBy&Order_Type_=$sortOrder&Entry_Type_=$entryType',
      );

  Future<Response> getCustomerStatuses() => _apiClient.get(
      endPoint:
          '${ApiEndpoints.searchStatus}?status_Name=&Page_Index=1&PageSize=1000&ViewIn_Id=2');

  Future<Response?> deleteCustomer(String custId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteCustomer}/$custId');

  Future<Response?> removeRegistration(String customerId) => _apiClient.post(
        endPoint: '${ApiEndpoints.unregisterCustomer}/$customerId',
      );

  Future<Response> getTaskList(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getTaskByCustomer}?Customer_Id=$customerId');

  Future<Response> getTaskDetails(String taskId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getTaskDetails}?Task_Id=$taskId');

  Future<Response?> saveTask(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveTask, data: payload);

  Future<Response?> deleteTask(String taskId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteTask}/$taskId');

  Future<Response> getCustomerTaskOverview(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getTaskOverview}?Customer_Id=$customerId');

  Future<Response> fetchTaskHistory(String taskId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getTaskHistory}?Task_Id=$taskId');

  Future<Response> getTaskUsers(int taskMasterId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getTaskUsers}/$taskMasterId');

  Future<Response> getTaskDocuments(String customerId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getTaskDocumetsByCustomer}?Customer_Id=$customerId');

  Future<Response> getServiceList(String customerId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getServiceByCustomer}?Customer_Id=$customerId');

  Future<Response> getServiceDetails(String serviceId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getServiceDetails}?Service_Id=$serviceId');

  Future<Response?> saveService(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveService, data: payload);

  Future<Response?> deleteService(String serviceId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteService}/$serviceId');

  Future<Response> getAmcList(String customerId) =>
      _apiClient.get(endPoint: '${ApiEndpoints.getAmc}?Customer_Id=$customerId');

  Future<Response?> saveAmc(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveAmcDetails, data: payload);

  Future<Response?> deleteAmc(String amcId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteAMC}/$amcId');

  Future<Response> getQuotationList(String customerId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getQuatationByCustomer}?Customer_Id=$customerId');

  Future<Response> getQuotationByMasterId(String masterId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getQuotationByMasterId}?Quotation_Master_Id=$masterId');

  Future<Response?> saveQuotation(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveQuotationMaster, data: payload);

  Future<Response?> deleteQuotation(String quotationId) => _apiClient.delete(
      endPoint: '${ApiEndpoints.deleteQuotation}/$quotationId');

  Future<Response> getQuotationTypes() =>
      _apiClient.get(endPoint: ApiEndpoints.getQuotationTypes);

  Future<Response> getCustomFieldsByQuotationId() =>
      _apiClient.get(endPoint: ApiEndpoints.getCustomFieldQuotation);

  Future<Response?> loadQuotationFromCustomFields(
          Map<String, dynamic> payload) =>
      _apiClient.post(
          endPoint: ApiEndpoints.loadQuotationFromCustomFields, data: payload);

  Future<Response> getQuotationMasterPdfBytes(String masterId) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.getQuotationMasterPdf}?Quotation_Master_Id=$masterId',
        returnBytes: true,
      );

  Future<Response?> saveStructureMaterials(Map<String, dynamic> payload) =>
      _apiClient.post(
          endPoint: ApiEndpoints.saveStructureMaterials, data: payload);

  Future<Response> getProfitList(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getProfit}?Customer_Id=$customerId');

  Future<Response> getPaymentList(String customerId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getPaymentByCustomer}?Customer_Id=$customerId');

  Future<Response?> savePayment(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.savePayment, data: payload);

  Future<Response?> deletePayment(String paymentId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deletePayment}/$paymentId');

  Future<Response> getReceiptList(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getRecieptList}?Customer_Id=$customerId');

  Future<Response?> saveReceipt(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveRecieptUrl, data: payload);

  Future<Response?> deleteReceipt(String receiptId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteReciept}/$receiptId');

  Future<Response> getRefundDetails(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getRefundDetails}?Customer_Id=$customerId');

  Future<Response?> saveRefund(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveRefund, data: payload);

  Future<Response> getExpenseList(String customerId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getExpenseByCustomer}?Customer_Id=$customerId');

  Future<Response> getExpenseTypes() =>
      _apiClient.get(endPoint: ApiEndpoints.getExpenseTypes);

  Future<Response?> saveExpense(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveExpense, data: payload);

  Future<Response?> deleteExpense(String expenseId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteExpense}/$expenseId');

  Future<Response> getInvoiceList(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getInvoiceList}?Customer_Id=$customerId');

  Future<Response?> saveInvoice(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveInvoiceUrl, data: payload);

  Future<Response> getInvoiceReceiptTotal(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.invoiceRecieptTotal}?Customer_Id=$customerId');

  Future<Response> getDocuments(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getDocumentList}?Customer_Id=$customerId');

  Future<Response?> deleteImage(String imageId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteImage}/$imageId');

  Future<Response> getUserLocationDetails(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getUserLocationDetails}?Customer_Id=$customerId');

  Future<Response> getAnnexurePdfBytes(String endpoint) =>
      _apiClient.get(endPoint: endpoint, returnBytes: true);

  Future<Response?> saveInvoiceTab(Map<String, dynamic> data) =>
      _apiClient.post(endPoint: ApiEndpoints.saveInvoiceTab, data: data);

  Future<Response> getInvoiceByCustomer(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getInvoiceByCustomer}?Customer_Id=$customerId');

  Future<Response> getInvoiceDetails(String invoiceMasterId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getInvoiceDetails}?invoice_master_id=$invoiceMasterId');

  Future<Response?> deleteInvoiceTab(String invoiceId) => _apiClient.delete(
      endPoint: '${ApiEndpoints.deleteInvoiceTab}/$invoiceId');

  Future<Response> getHSNDetails(String invoiceMasterId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getHSNDetails}?invoice_master_id=$invoiceMasterId');

  Future<Response> getInvoicePrintItems(String invoiceMasterId) =>
      _apiClient.get(
          endPoint:
              '${ApiEndpoints.getInvoicePrintItems}?invoice_master_id=$invoiceMasterId');

  Future<Response> searchItemListPurchase() =>
      _apiClient.get(endPoint: ApiEndpoints.getAllItemsInvoice);

  Future<Response> getItemsFromQuotation(String quotationId) => _apiClient.get(
      endPoint:
          '${ApiEndpoints.getQuotationItems}?Quotation_Master_Id=$quotationId');

  Future<Response> getPaymentScheduleList(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.getPaymentSchedule}?Customer_Id=$customerId');

  Future<Response?> savePaymentSchedule(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.savePaymentSchedule, data: payload);

  Future<Response?> deletePaymentSchedule(String scheduleId) => _apiClient.get(
      endPoint: '${ApiEndpoints.deletePaymentSchedule}/$scheduleId');
}

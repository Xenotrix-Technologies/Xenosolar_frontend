import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class LeadsRemoteDataSource {
  final ApiClient _apiClient;

  LeadsRemoteDataSource(this._apiClient);

  Future<Response> searchLeads({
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
    required String enquirySourceIds,
    required String leadId,
    required int orderBy,
    required String sortOrder,
    required String entryType,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.searchLead}?Customer_Name_=$search&Is_Date_=$isDate&Fromdate_=$fromDate&Todate_=$toDate&To_User_Id_=$toUserId&Login_User_Id_=$loginUserId&Status_Id_=$status&Page_Index1_=$startLimit&Page_Index2_=$endLimit&Enquiry_For_Id_=$enquiryFor&Enquiry_Source_Id_=$enquirySourceIds&User_Details_Id_=$loginUserId&Lead_Id_=$leadId&Order_By_=$orderBy&Order_Type_=$sortOrder&Entry_Type_=$entryType',
      );

  Future<Response?> saveLead(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveLead, data: payload);

  Future<Response?> saveFollowUp(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveFollowUp, data: payload);

  Future<Response?> deleteLead(String custId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteLead}/$custId');

  Future<Response?> convertLead(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.convertLead, data: payload);

  Future<Response> getCustomFieldsByStatusId({
    required int statusId,
    required int leadId,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.getCustomFieldByStatusId}?status_id=$statusId&lead_id=$leadId',
      );

  Future<Response> getCustomFieldsByEnquiryForId({
    required int enquiryForId,
    required int leadId,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.getCustomFieldByEnquiryForId}?enquiry_for_id=$enquiryForId&lead_id=$leadId',
      );

  Future<Response> getLeadDropdowns() =>
      _apiClient.get(endPoint: ApiEndpoints.getLeadDropdowns);

  Future<Response> checkLeadContactExists({
    required String mobileNumber,
    required int customerId,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.checkLeadContactExists}?Phone_Number=$mobileNumber&Customer_Id=$customerId',
      );

  Future<Response?> bulkImport(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.bulkImport, data: payload);

  Future<Response> fetchLeadDetails(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.leadDetails}?Customer_Id=$customerId');

  Future<Response> fetchFollowUpHistory(String customerId) => _apiClient.get(
      endPoint: '${ApiEndpoints.followUpHistory}?Customer_Id=$customerId');

  Future<Response> fetchLeadCheckInReports({
    String? fromDate,
    String? toDate,
    required String userId,
  }) =>
      _apiClient.get(
        endPoint:
            '${ApiEndpoints.getCheckinReport}?From_Date=${fromDate ?? ""}&To_Date=${toDate ?? ""}&User_Id=$userId',
      );

  Future<Response?> saveLeadCheckIn(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.checkin, data: payload);

  Future<Response> searchLeadByContact(String contactNo) => _apiClient.get(
      endPoint: '${ApiEndpoints.searchLeadByContact}?Contact_No=$contactNo');
}

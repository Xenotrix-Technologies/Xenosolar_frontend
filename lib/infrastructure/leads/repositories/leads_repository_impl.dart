import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/datasources/leads_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/custom_field_by_status.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/follow_up_history.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/lead_check_in_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/lead_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/save_lead_dropdown_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_lead_by_contact_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

class LeadsRepositoryImpl implements LeadsRepository {
  final LeadsRemoteDataSource _remoteDataSource;

  LeadsRepositoryImpl(this._remoteDataSource);

  @override
  Future<({List<SearchLeadModel> items, int totalCount, bool hasMore})>
      searchLeads({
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
  }) async {
    final response = await _remoteDataSource.searchLeads(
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
      enquirySourceIds: enquirySourceIds,
      leadId: leadId,
      orderBy: orderBy,
      sortOrder: sortOrder,
      entryType: entryType,
    );

    if (response.statusCode == 200 && response.data != null) {
      final allItems = (response.data as List<dynamic>)
          .map((item) => SearchLeadModel.fromJson(item))
          .toList();

      final newItems = allItems.where((item) => item.tp == 1).toList();
      int totalCount = 0;
      final metadataIndex = allItems.indexWhere((item) => item.tp == 2);
      if (metadataIndex != -1) {
        totalCount = allItems[metadataIndex].customerId;
      }

      return (
        items: newItems,
        totalCount: totalCount,
        hasMore: newItems.isNotEmpty,
      );
    }

    throw Exception('Server Error');
  }

  @override
  Future<bool> saveLead(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveLead(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> saveFollowUp(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveFollowUp(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> deleteLead(String custId) async {
    final response = await _remoteDataSource.deleteLead(custId);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<bool> convertLead(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.convertLead(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<CustomFieldByStatusId>> getCustomFieldsByStatusId({
    required int statusId,
    required int leadId,
  }) async {
    final response = await _remoteDataSource.getCustomFieldsByStatusId(
      statusId: statusId,
      leadId: leadId,
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => CustomFieldByStatusId.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<CustomFieldByStatusId>> getCustomFieldsByEnquiryForId({
    required int enquiryForId,
    required int leadId,
  }) async {
    final response = await _remoteDataSource.getCustomFieldsByEnquiryForId(
      enquiryForId: enquiryForId,
      leadId: leadId,
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => CustomFieldByStatusId.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<SaveLeadDropdownModel?> getLeadDropdowns() async {
    final response = await _remoteDataSource.getLeadDropdowns();
    if (response.statusCode == 200 && response.data != null) {
      return SaveLeadDropdownModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<bool> checkLeadContactExists({
    required String mobileNumber,
    required int customerId,
  }) async {
    try {
      final response = await _remoteDataSource.checkLeadContactExists(
        mobileNumber: mobileNumber,
        customerId: customerId,
      );
      if (response.statusCode == 200) {
        final data = response.data;
        return data['Exists_Status'] == 1;
      }
    } catch (_) {}
    return false;
  }

  @override
  Future<bool> bulkImport(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.bulkImport(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<LeadDetails?> fetchLeadDetails(String customerId) async {
    final response = await _remoteDataSource.fetchLeadDetails(customerId);
    if (response.statusCode == 200 && response.data != null) {
      final list = (response.data as List<dynamic>)
          .map((item) => LeadDetails.fromJson(item))
          .toList();
      if (list.isNotEmpty) return list.first;
    }
    return null;
  }

  @override
  Future<List<FollowUpHistory>> fetchFollowUpHistory(String customerId) async {
    final response = await _remoteDataSource.fetchFollowUpHistory(customerId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => FollowUpHistory.fromJson(item))
          .toList();
    }
    return [];
  }

  @override
  Future<List<LeadCheckIn>> fetchLeadCheckInReports({
    String? fromDate,
    String? toDate,
    required String userId,
  }) async {
    final response = await _remoteDataSource.fetchLeadCheckInReports(
      fromDate: fromDate,
      toDate: toDate,
      userId: userId,
    );
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => LeadCheckIn.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<bool> saveLeadCheckIn(Map<String, dynamic> payload) async {
    final response = await _remoteDataSource.saveLeadCheckIn(payload);
    return response != null && response.statusCode == 200;
  }

  @override
  Future<List<SearchLeadByContactModel>> searchLeadByContact(
      String contactNo) async {
    final response = await _remoteDataSource.searchLeadByContact(contactNo);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> list =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return list.map((e) => SearchLeadByContactModel.fromJson(e)).toList();
    }
    return [];
  }
}

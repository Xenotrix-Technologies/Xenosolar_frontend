import 'package:xeno_crm_flutter/infrastructure/leads/models/custom_field_by_status.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/follow_up_history.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/lead_check_in_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/lead_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/save_lead_dropdown_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_lead_by_contact_model.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

abstract class LeadsRepository {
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
  });

  Future<bool> saveLead(Map<String, dynamic> payload);

  Future<bool> saveFollowUp(Map<String, dynamic> payload);

  Future<bool> deleteLead(String custId);

  Future<bool> convertLead(Map<String, dynamic> payload);

  Future<List<CustomFieldByStatusId>> getCustomFieldsByStatusId({
    required int statusId,
    required int leadId,
  });

  Future<List<CustomFieldByStatusId>> getCustomFieldsByEnquiryForId({
    required int enquiryForId,
    required int leadId,
  });

  Future<SaveLeadDropdownModel?> getLeadDropdowns();

  Future<bool> checkLeadContactExists({
    required String mobileNumber,
    required int customerId,
  });

  Future<bool> bulkImport(Map<String, dynamic> payload);

  Future<LeadDetails?> fetchLeadDetails(String customerId);

  Future<List<FollowUpHistory>> fetchFollowUpHistory(String customerId);

  Future<List<LeadCheckIn>> fetchLeadCheckInReports({
    String? fromDate,
    String? toDate,
    required String userId,
  });

  Future<bool> saveLeadCheckIn(Map<String, dynamic> payload);

  Future<List<SearchLeadByContactModel>> searchLeadByContact(String contactNo);
}

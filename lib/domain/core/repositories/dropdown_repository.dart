import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';

abstract class DropDownRepository {
  Future<List<EnquirySourceItem>> getEnquirySources({
    bool fetchUserSpecific = false,
  });

  Future<List<EnquiryForItem>> getEnquiryForList({
    bool fetchUserSpecific = false,
  });

  Future<List<UserDetailItem>> getUserDetails();

  Future<List<LeadStatusItem>> getFollowUpStatus(String viewId);

  Future<List<FollowUpStatusItem>> getAllFollowUpStatus(String viewId);

  Future<List<FollowUpStatusItem>> getFollowUpStatusCustomer();

  Future<List<TaskTypeItem>> getTaskTypes({String enquiryForId = '0'});

  Future<List<TaskTypeStatusItem>> getStatusByTaskTypeId(
    String taskTypeId,
    String viewInId,
  );

  Future<List<AmcStatusItem>> getAmcStatuses();

  Future<List<DocumentTypeItem>> getDocumentTypes({String searchQuery = ''});

  Future<List<LocationItem>> getLocations();

  Future<List<DistrictItem>> getDistricts();

  Future<List<DurationItem>> getAmcDurations();

  Future<List<IntervalItem>> getAmcIntervals();
}

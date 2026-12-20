import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/dropdown_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/datasources/dropdown_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/core/models/dropdown_dtos.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';

class DropDownRepositoryImpl implements DropDownRepository {
  final DropDownRemoteDataSource _remoteDataSource;
  final StorageService _storageService;

  DropDownRepositoryImpl(this._remoteDataSource, this._storageService);

  @override
  Future<List<EnquirySourceItem>> getEnquirySources({
    bool fetchUserSpecific = false,
  }) async {
    final userId = _storageService.userId;
    final response = await _remoteDataSource.getEnquirySources();
    if (response.statusCode == 200 && response.data != null) {
      var allSources = (response.data as List<dynamic>)
          .map((item) => EnquirySourceDto.fromJson(item).toEntity())
          .toList();

      if (fetchUserSpecific && userId.isNotEmpty) {
        try {
          final userRes = await _remoteDataSource.getUserEnquirySource(userId);
          if (userRes.statusCode == 200 &&
              userRes.data != null &&
              userRes.data['data'] != null) {
            final dataList = userRes.data['data'] as List<dynamic>;
            final allowedIds = dataList
                .where((u) => (u['isview'] ?? 0) == 1)
                .map((u) => u['enquiry_source_id'])
                .toSet();
            allSources = allSources
                .where((s) => allowedIds.contains(s.enquirySourceId))
                .toList();
          } else {
            allSources = [];
          }
        } catch (_) {
          allSources = [];
        }
      }
      return allSources;
    }
    return [];
  }

  @override
  Future<List<EnquiryForItem>> getEnquiryForList({
    bool fetchUserSpecific = false,
  }) async {
    final userId = _storageService.userId;
    final response = await _remoteDataSource.getEnquiryFor();
    if (response.statusCode == 200 && response.data != null) {
      var allEnquiryFor = (response.data as List<dynamic>)
          .map((item) => EnquiryForDto.fromJson(item).toEntity())
          .toList();

      if (fetchUserSpecific && userId.isNotEmpty) {
        try {
          final userRes = await _remoteDataSource.getUserEnquiryFor(userId);
          if (userRes.statusCode == 200 &&
              userRes.data != null &&
              userRes.data['data'] != null) {
            final responseData = userRes.data['data'];
            final List<dynamic> dataList;
            if (responseData is Map &&
                responseData['enquiry_for_list'] != null) {
              dataList = responseData['enquiry_for_list'] as List<dynamic>;
            } else if (responseData is List) {
              dataList = responseData;
            } else {
              dataList = [];
            }
            final allowedIds = dataList
                .where((u) => (u['isview'] ?? 0) == 1)
                .map((u) => u['enquiry_for_id'])
                .toSet();
            allEnquiryFor = allEnquiryFor
                .where((e) => allowedIds.contains(e.enquiryForId))
                .toList();
          } else {
            allEnquiryFor = [];
          }
        } catch (_) {
          allEnquiryFor = [];
        }
      }
      return allEnquiryFor;
    }
    return [];
  }

  @override
  Future<List<UserDetailItem>> getUserDetails() async {
    final response = await _remoteDataSource.getUserDetails();
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => UserDetailDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<LeadStatusItem>> getFollowUpStatus(String viewId) async {
    final response = await _remoteDataSource.getStatus(viewId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> rawList =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return rawList
          .map((item) => LeadStatusDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<FollowUpStatusItem>> getAllFollowUpStatus(String viewId) async {
    final response = await _remoteDataSource.getStatus(viewId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> rawList =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return rawList
          .map((item) => FollowUpStatusDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<FollowUpStatusItem>> getFollowUpStatusCustomer() async {
    final response = await _remoteDataSource.getFollowUpStatusCustomer();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> rawList =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return rawList
          .map((item) => FollowUpStatusDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<TaskTypeItem>> getTaskTypes({String enquiryForId = '0'}) async {
    final response =
        await _remoteDataSource.getTaskTypes(enquiryForId: enquiryForId);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => TaskTypeDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<TaskTypeStatusItem>> getStatusByTaskTypeId(
    String taskTypeId,
    String viewInId,
  ) async {
    final response =
        await _remoteDataSource.getStatusByTaskTypeId(taskTypeId, viewInId);
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> rawList =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return rawList
          .map((item) => TaskTypeStatusDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<AmcStatusItem>> getAmcStatuses() async {
    final response = await _remoteDataSource.getAmcStatuses();
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => AmcStatusDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<DocumentTypeItem>> getDocumentTypes({
    String searchQuery = '',
  }) async {
    final response =
        await _remoteDataSource.getDocumentTypes(searchQuery: searchQuery);
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => DocumentTypeDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<LocationItem>> getLocations() async {
    final response = await _remoteDataSource.getLocations();
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => LocationDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<DistrictItem>> getDistricts() async {
    final response = await _remoteDataSource.getDistricts();
    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final List<dynamic> rawList =
          data is Map ? (data['data'] ?? []) : (data as List<dynamic>);
      return rawList
          .map((item) => DistrictDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<DurationItem>> getAmcDurations() async {
    final response = await _remoteDataSource.getAmcDurations();
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => DurationDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }

  @override
  Future<List<IntervalItem>> getAmcIntervals() async {
    final response = await _remoteDataSource.getAmcIntervals();
    if (response.statusCode == 200 && response.data != null) {
      return (response.data as List<dynamic>)
          .map((item) => IntervalDto.fromJson(item).toEntity())
          .toList();
    }
    return [];
  }
}

import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/domain/core/entities/menu_permission.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/permission_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/infrastructure/core/models/menu_permission_dto.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';

class PermissionRepositoryImpl implements PermissionRepository {
  final ApiClient _apiClient;
  final StorageService _storageService;

  PermissionRepositoryImpl(this._apiClient, this._storageService);

  @override
  String get currentUserId => _storageService.userId;

  @override
  Future<List<MenuPermission>> getMenuPermissions(String userId) async {
    final response = await _apiClient.get(
      endPoint: '${ApiEndpoints.getMenuPermission}/$userId',
    );

    if (response.statusCode == 200 && response.data != null) {
      final rawData = response.data as List<dynamic>;
      final filteredData =
          rawData.where((item) => (item['Menu_Status'] ?? 1) != 0).toList();

      final list = filteredData
          .map((item) => MenuPermissionDto.fromJson(item))
          .toList()
        ..removeWhere((item) => item.menuId == 82 || item.menuId == 83);

      bool has55 = false;
      bool has32 = false;
      for (var i = 0; i < list.length; i++) {
        if (list[i].menuId == 55) {
          list[i].menuName = 'Print Quotation 2';
          has55 = true;
        }
        if (list[i].menuId == 32) {
          list[i].menuName = 'Print Quotation 1';
          has32 = true;
        }
      }

      if (!has32) {
        list.add(MenuPermissionDto(
          menuId: 32,
          menuName: 'Print Quotation 1',
          isView: 0,
          isSave: 0,
          isEdit: 0,
          isDelete: 0,
        ));
      }

      if (!has55) {
        list.add(MenuPermissionDto(
          menuId: 55,
          menuName: 'Print Quotation 2',
          isView: 0,
          isSave: 0,
          isEdit: 0,
          isDelete: 0,
        ));
      }

      if (!list.any((element) => element.menuId == 67)) {
        list.add(MenuPermissionDto(
          menuId: 67,
          menuName: 'Voice Recording',
          isView: 0,
          isSave: 0,
          isEdit: 0,
          isDelete: 0,
        ));
      }

      const Map<int, String> customPermissions = {
        49: 'Leads Overview',
        50: 'Work Overview',
        51: 'Task Overview',
        52: 'Task Summary',
        65: 'Balance Reports',
        72: 'Payment Reports',
        73: 'Upcoming Payment Reports',
        74: 'Total Outstanding Reports',
        75: 'Outstanding Reports',
        76: 'AMC Notification',
        77: 'Payment Reminders',
        84: 'Dashboard count',
        120: 'Lead Search',
      };

      for (final entry in customPermissions.entries) {
        for (var i = 0; i < list.length; i++) {
          if (list[i].menuId == entry.key) {
            list[i].menuName = entry.value;
            break;
          }
        }
      }

      return list.map((e) => e.toEntity()).toList();
    }

    return [];
  }
}

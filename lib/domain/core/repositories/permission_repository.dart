import 'package:xeno_crm_flutter/domain/core/entities/menu_permission.dart';

abstract class PermissionRepository {
  Future<List<MenuPermission>> getMenuPermissions(String userId);
  String get currentUserId;
}

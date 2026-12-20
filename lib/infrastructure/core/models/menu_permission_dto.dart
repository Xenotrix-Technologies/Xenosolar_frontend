import 'package:xeno_crm_flutter/domain/core/entities/menu_permission.dart';

class MenuPermissionDto {
  int menuId;
  String menuName;
  int isView;
  int isSave;
  int isEdit;
  int isDelete;

  MenuPermissionDto({
    required this.menuId,
    required this.menuName,
    required this.isView,
    required this.isSave,
    required this.isEdit,
    required this.isDelete,
  });

  factory MenuPermissionDto.fromJson(Map<String, dynamic> json) =>
      MenuPermissionDto(
        menuId: json["Menu_Id"],
        menuName: json["Menu_Name"],
        isView: json["IsView"],
        isSave: json["IsSave"],
        isEdit: json["IsEdit"],
        isDelete: json["IsDelete"],
      );

  Map<String, dynamic> toJson() => {
        "Menu_Id": menuId,
        "Menu_Name": menuName,
        "IsView": isView,
        "IsSave": isSave,
        "IsEdit": isEdit,
        "IsDelete": isDelete,
      };

  MenuPermission toEntity() => MenuPermission(
        menuId: menuId,
        menuName: menuName,
        isView: isView,
        isSave: isSave,
        isEdit: isEdit,
        isDelete: isDelete,
      );
}

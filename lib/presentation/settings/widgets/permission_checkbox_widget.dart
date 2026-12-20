import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/domain/core/entities/menu_permission.dart';

Widget buildPermissionCheckbox({
  required MenuPermission item,
  required String permissionType,
  required Function(bool?) onChanged,
}) {
  return SizedBox(
    width: 100,
    child: Center(
      child: Checkbox(
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        activeColor: AppColors.secondaryBlue,
        value: switch (permissionType) {
          'view' => item.isView == 1,
          'edit' => item.isEdit == 1,
          'save' => item.isSave == 1,
          'delete' => item.isDelete == 1,
          _ => false,
        },
        onChanged: onChanged,
      ),
    ),
  );
}

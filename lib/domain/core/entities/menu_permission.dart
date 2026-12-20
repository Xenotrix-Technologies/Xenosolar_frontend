class MenuPermission {
  final int menuId;
  final String menuName;
  final int isView;
  final int isSave;
  final int isEdit;
  final int isDelete;

  const MenuPermission({
    required this.menuId,
    required this.menuName,
    required this.isView,
    required this.isSave,
    required this.isEdit,
    required this.isDelete,
  });

  MenuPermission copyWith({
    int? menuId,
    String? menuName,
    int? isView,
    int? isSave,
    int? isEdit,
    int? isDelete,
  }) {
    return MenuPermission(
      menuId: menuId ?? this.menuId,
      menuName: menuName ?? this.menuName,
      isView: isView ?? this.isView,
      isSave: isSave ?? this.isSave,
      isEdit: isEdit ?? this.isEdit,
      isDelete: isDelete ?? this.isDelete,
    );
  }
}

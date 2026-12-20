import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/core/entities/menu_permission.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/permission_repository.dart';

abstract class PermissionEvent extends Equatable {
  const PermissionEvent();
  @override
  List<Object?> get props => [];
}

class LoadMenuPermissionsEvent extends PermissionEvent {
  final String userId;
  const LoadMenuPermissionsEvent(this.userId);
  @override
  List<Object?> get props => [userId];
}

class PermissionState extends Equatable {
  final bool isLoading;
  final List<MenuPermission> permissions;
  final Map<int, int> menuIsViewMap;
  final Map<int, int> menuIsEditMap;
  final Map<int, int> menuIsDeleteMap;
  final Map<int, int> menuIsSaveMap;

  const PermissionState({
    this.isLoading = false,
    this.permissions = const [],
    this.menuIsViewMap = const {},
    this.menuIsEditMap = const {},
    this.menuIsDeleteMap = const {},
    this.menuIsSaveMap = const {},
  });

  PermissionState copyWith({
    bool? isLoading,
    List<MenuPermission>? permissions,
    Map<int, int>? menuIsViewMap,
    Map<int, int>? menuIsEditMap,
    Map<int, int>? menuIsDeleteMap,
    Map<int, int>? menuIsSaveMap,
  }) {
    return PermissionState(
      isLoading: isLoading ?? this.isLoading,
      permissions: permissions ?? this.permissions,
      menuIsViewMap: menuIsViewMap ?? this.menuIsViewMap,
      menuIsEditMap: menuIsEditMap ?? this.menuIsEditMap,
      menuIsDeleteMap: menuIsDeleteMap ?? this.menuIsDeleteMap,
      menuIsSaveMap: menuIsSaveMap ?? this.menuIsSaveMap,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        permissions,
        menuIsViewMap,
        menuIsEditMap,
        menuIsDeleteMap,
        menuIsSaveMap,
      ];
}

class PermissionBloc extends Bloc<PermissionEvent, PermissionState> {
  final PermissionRepository _permissionRepository;

  PermissionBloc(this._permissionRepository) : super(const PermissionState()) {
    on<LoadMenuPermissionsEvent>(_onLoadMenuPermissions);
  }

  Future<void> _onLoadMenuPermissions(
    LoadMenuPermissionsEvent event,
    Emitter<PermissionState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final list = await _permissionRepository.getMenuPermissions(event.userId);
      final loginUserId = _permissionRepository.currentUserId;

      if (loginUserId == event.userId) {
        final viewMap = <int, int>{};
        final editMap = <int, int>{};
        final deleteMap = <int, int>{};
        final saveMap = <int, int>{};

        for (final p in list) {
          viewMap[p.menuId] = p.isView;
          editMap[p.menuId] = p.isEdit;
          deleteMap[p.menuId] = p.isDelete;
          saveMap[p.menuId] = p.isSave;
        }

        emit(state.copyWith(
          isLoading: false,
          permissions: list,
          menuIsViewMap: viewMap,
          menuIsEditMap: editMap,
          menuIsDeleteMap: deleteMap,
          menuIsSaveMap: saveMap,
        ));
      } else {
        emit(state.copyWith(isLoading: false, permissions: list));
      }
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }
}

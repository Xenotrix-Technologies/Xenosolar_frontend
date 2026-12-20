import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/navigation_context_service.dart';

class SidebarState {
  final int selectedIndex;
  final int selectedIndexMobile;
  final int menuId;
  final int subMenuId;
  final bool replaceLead;
  final bool replaceCustomer;
  final String customerId;
  final String name;
  final String selectedName;
  final Widget? reportPage;
  final bool isSearching;
  final String searchQuery;

  const SidebarState({
    this.selectedIndex = 0,
    this.selectedIndexMobile = 0,
    this.menuId = 12,
    this.subMenuId = 0,
    this.replaceLead = true,
    this.replaceCustomer = true,
    this.customerId = '',
    this.name = '/',
    this.selectedName = 'DashBoard',
    this.reportPage,
    this.isSearching = false,
    this.searchQuery = '',
  });

  SidebarState copyWith({
    int? selectedIndex,
    int? selectedIndexMobile,
    int? menuId,
    int? subMenuId,
    bool? replaceLead,
    bool? replaceCustomer,
    String? customerId,
    String? name,
    String? selectedName,
    Widget? reportPage,
    bool clearReportPage = false,
    bool? isSearching,
    String? searchQuery,
  }) {
    return SidebarState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      selectedIndexMobile: selectedIndexMobile ?? this.selectedIndexMobile,
      menuId: menuId ?? this.menuId,
      subMenuId: subMenuId ?? this.subMenuId,
      replaceLead: replaceLead ?? this.replaceLead,
      replaceCustomer: replaceCustomer ?? this.replaceCustomer,
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      selectedName: selectedName ?? this.selectedName,
      reportPage: clearReportPage ? null : (reportPage ?? this.reportPage),
      isSearching: isSearching ?? this.isSearching,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class SidebarNotifier extends StateNotifier<SidebarState> {
  final NavigationContextService _navContext;

  SidebarNotifier(this._navContext) : super(const SidebarState());

  void setSelectedIndex(int index) {
    state = state.copyWith(selectedIndex: index);
  }

  void setSelectedIndexMobile(int index) {
    state = state.copyWith(
      selectedIndexMobile: index,
      clearReportPage: true,
    );
  }

  void setReportPage(Widget? page) {
    if (page == null) {
      state = state.copyWith(clearReportPage: true);
    } else {
      state = state.copyWith(reportPage: page);
    }
  }

  void setName(String value) {
    state = state.copyWith(name: value);
  }

  void setMenuId(int index, int menuId, {int? defaultSettingsSubMenuId}) {
    final subId =
        (menuId == 2 && defaultSettingsSubMenuId != null)
            ? defaultSettingsSubMenuId
            : state.subMenuId;
    _navContext.setMenuIds(menuId, subId);
    state = state.copyWith(menuId: menuId, subMenuId: subId);
  }

  void setSubMenuId(int subMenuId) {
    _navContext.setMenuIds(state.menuId, subMenuId);
    state = state.copyWith(subMenuId: subMenuId);
  }

  void updateSelectedName(String name) {
    state = state.copyWith(selectedName: name);
  }

  void replaceWidget(bool value, String customerId) {
    state = state.copyWith(
      customerId: customerId,
      replaceLead: value,
      name: 'Lead /',
    );
  }

  void replaceWidgetCustomer(bool value, String customerId) {
    state = state.copyWith(
      customerId: customerId,
      replaceCustomer: value,
      name: 'Customer /',
    );
  }

  void startSearch() {
    state = state.copyWith(isSearching: true);
  }

  void stopSearch() {
    state = state.copyWith(isSearching: false, searchQuery: '');
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final sidebarProvider = StateNotifierProvider<SidebarNotifier, SidebarState>(
  (ref) => SidebarNotifier(sl<NavigationContextService>()),
);

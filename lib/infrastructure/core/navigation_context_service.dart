import 'package:flutter/material.dart';

class NavigationContextService {
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  int menuId = 12;
  int subMenuId = 0;

  void setMenuIds(int menuId, int subMenuId) {
    this.menuId = menuId;
    this.subMenuId = subMenuId;
  }
}

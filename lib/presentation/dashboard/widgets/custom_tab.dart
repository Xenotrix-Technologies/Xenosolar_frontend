import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';

class CustomTab extends StatelessWidget {
  const CustomTab({super.key});

  @override
  Widget build(BuildContext context) {
    final menuIsViewMap =
        context.watch<PermissionBloc>().state.menuIsViewMap;
    final dashboardState = context.watch<DashboardBloc>().state;

    final tabOptions = [
      if (menuIsViewMap[84].toString() != '0') 'Dashboard count',
      if (menuIsViewMap[49].toString() != '0') 'Leads Overview',
      if (menuIsViewMap[50].toString() != '0') 'Work Overview',
      if (menuIsViewMap[76].toString() != '0') 'Amc Notification',
      if (menuIsViewMap[77].toString() != '0') 'Payment Reminders',
      if (menuIsViewMap[51].toString() != '0') 'Task Overview',
      if (menuIsViewMap[52].toString() != '0') 'Task Summary',
      if (menuIsViewMap[152].toString() != '0')
        'Customer Outstanding Summary',
    ];

    if (tabOptions.isEmpty) {
      return Container();
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(tabOptions.length, (index) {
                final isSelected = dashboardState.tabIndex == index;
                return GestureDetector(
                  onTap: () {
                    final bloc = context.read<DashboardBloc>();
                    bloc.add(ChangeDashboardTabEvent(index));
                    final allowedTabIds = [
                      if (menuIsViewMap[84].toString() != '0') 6,
                      if (menuIsViewMap[49].toString() != '0') 0,
                      if (menuIsViewMap[50].toString() != '0') 1,
                      if (menuIsViewMap[76].toString() != '0') 4,
                      if (menuIsViewMap[77].toString() != '0') 5,
                      if (menuIsViewMap[51].toString() != '0') 2,
                      if (menuIsViewMap[52].toString() != '0') 3,
                      if (menuIsViewMap[152].toString() != '0') 7,
                    ];

                    if (index >= 0 && index < allowedTabIds.length) {
                      bloc.add(LoadDashboardTabEvent(allowedTabIds[index]));
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: isSelected
                        ? const EdgeInsets.symmetric(vertical: 4, horizontal: 2)
                        : const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: isSelected ? AppColors.surfaceLight : AppColors.transparent,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.ink.withValues(alpha: 0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      _getShortTabName(tabOptions[index]),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.secondaryBlue
                            : AppColors.navy,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  String _getShortTabName(String fullName) {
    switch (fullName) {
      case 'Dashboard count':
        return 'Dashboard';
      case 'Leads Overview':
        return 'Leads';
      case 'Work Overview':
        return 'Work';
      case 'Amc Notification':
        return 'Amc';
      case 'Payment Reminders':
        return 'Payment';
      case 'Task Overview':
        return 'Tasks';
      case 'Task Summary':
        return 'Summary';
      case 'Customer Outstanding Summary':
        return 'Outstanding';
      default:
        return fullName;
    }
  }
}

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/socket_service.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_page_phone.dart';
import 'package:xeno_crm_flutter/presentation/dashboard/pages/dashboard_page.dart';
import 'package:xeno_crm_flutter/presentation/leads/pages/lead_page_phone.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/side_drawer_mobile.dart';
import 'package:xeno_crm_flutter/presentation/tasks/pages/task_page.dart';

class HomePageMobile extends ConsumerStatefulWidget {
  const HomePageMobile({super.key});

  @override
  ConsumerState<HomePageMobile> createState() => _HomePageMobileState();
}

class _HomePageMobileState extends ConsumerState<HomePageMobile> {
  Future<String> getUserName() async {
    final name = sl<StorageService>().userName;
    return name.isNotEmpty ? name : "Admin";
  }

  PackageInfo? packageInfo;
  String logo = '';

  @override
  void initState() {
    super.initState();
    initDevicePlugin();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await sl<SocketService>().initSocket();

      final storage = sl<StorageService>();
      final String userId = storage.userId.isNotEmpty ? storage.userId : "0";
      if (!kIsWeb && userId.isNotEmpty) {
        try {
          final String? topicnameLocal =
              storage.getString('cached_company_notification_topic');
          String topicName = topicnameLocal ?? '';
          topicName = '$topicName-$userId';
          await FirebaseMessaging.instance.subscribeToTopic(topicName);
        } catch (e) {
          if (kDebugMode) print(e);
        }
      }
      if (!mounted) return;
      context.read<PermissionBloc>().add(LoadMenuPermissionsEvent(userId));
      context.read<SettingsFormBloc>().getMenuPermissionData(userId, context);
      context.read<AuthBloc>().add(const LoadCompanyBrandingEvent());
    });
  }

  Future<void> initDevicePlugin() async {
    await PackageInfo.fromPlatform().then((value) {
      if (mounted) {
        setState(() {
          packageInfo = value;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sidebarState = ref.watch(sidebarProvider);
    final permissionState = context.watch<PermissionBloc>().state;
    final menuIsViewMap = permissionState.menuIsViewMap;

    List<Widget> pages = [];
    List<BottomNavigationBarItem> bottomNavItems = [];

    void addPage(int menuKey, String iconPath, String label, Widget page) {
      if (menuIsViewMap[menuKey].toString() == '1') {
        bottomNavItems.add(
          BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ImageIcon(AssetImage(iconPath), size: 24),
            ),
            label: label,
          ),
        );
        pages.add(page);
      }
    }

    addPage(12, 'assets/images/home-page.png', 'Home', const DashBoardPage());
    addPage(3, 'assets/images/leader.png', 'Leads', const LeadPagePhone());
    addPage(4, 'assets/images/consumer.png', 'Customers',
        const CustomerPagePhone());
    addPage(35, 'assets/images/checklist.png', 'Tasks',
        const TaskPage());

    return Scaffold(
      drawer: const SidebarDrawer(),
      appBar: bottomNavItems.isEmpty ? AppBar() : null,
      body: sidebarState.reportPage != null
          ? sidebarState.reportPage!
          : (bottomNavItems.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : pages[
                  sidebarState.selectedIndexMobile.clamp(0, pages.length - 1)]),
      bottomNavigationBar: bottomNavItems.length >= 2
          ? BottomNavigationBar(
              currentIndex: sidebarState.selectedIndexMobile
                  .clamp(0, bottomNavItems.length - 1),
              iconSize: 20,
              backgroundColor: AppColors.whiteColor,
              elevation: 1,
              selectedItemColor: AppColors.ink,
              unselectedItemColor: AppColors.slate,
              selectedLabelStyle: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              onTap: (index) {
                final notifier = ref.read(sidebarProvider.notifier);
                notifier.setSelectedIndexMobile(index);
                notifier.updateSelectedName(bottomNavItems[index].label ?? '');
              },
              type: BottomNavigationBarType.fixed,
              items: bottomNavItems,
            )
          : null,
    );
  }
}

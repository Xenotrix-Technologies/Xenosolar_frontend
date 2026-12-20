import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/file_downloader.dart';
import 'package:xeno_crm_flutter/infrastructure/core/file_share_function.dart';
import 'package:xeno_crm_flutter/infrastructure/core/pdf_action_helper.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/amc_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/document_list_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/new_drawer_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/customer_profie_widget.dart';

class CustomerDetailsScreen extends ConsumerStatefulWidget {
  static const String route = RouteNames.customerDetails;

  final String customerId;
  final String report;

  const CustomerDetailsScreen(
      {super.key, required this.customerId, required this.report});

  @override
  _CustomerDetailsScreenState createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends ConsumerState<CustomerDetailsScreen>
    with TickerProviderStateMixin {
  int? selectedTaskTypeId;
  int? selectedAmcStatusId;
  int? selectedServiceStatusId;
  int? selectedQuotationStatusId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // final sidebarProvider =
      //     ref.read(sidebarProvider);
      // sidebarProvider.setSelectedIndex(1);
      final customerDetailsBloc = context.read<CustomerDetailsBloc>();
      final leadDetailsBloc = context.read<LeadDetailsBloc>();
      final dropDownBloc = context.read<DropDownBloc>();

      customerDetailsBloc
          .add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
      customerDetailsBloc.add(LoadCustomerTasksEvent(widget.customerId));
      leadDetailsBloc.add(FetchLeadDetailsEvent(widget.customerId));
      customerDetailsBloc.add(LoadCustomerServicesEvent(widget.customerId));
      customerDetailsBloc.add(LoadCustomerAmcEvent(widget.customerId));
      customerDetailsBloc.add(LoadCustomerQuotationsEvent(widget.customerId));
      customerDetailsBloc.add(LoadCustomerDocumentsEvent(widget.customerId));
      customerDetailsBloc.add(LoadTaskDocumentsEvent(widget.customerId));
      customerDetailsBloc.add(LoadCustomerReceiptsEvent(widget.customerId));
      leadDetailsBloc.add(FetchFollowUpHistoryEvent(widget.customerId));

      dropDownBloc.add(const LoadUserDetailsEvent());
      dropDownBloc.add(const LoadTaskTypesEvent());
      dropDownBloc.add(const LoadAmcStatusesEvent());
      dropDownBloc.add(const LoadEnquirySourcesEvent());
      dropDownBloc.add(const LoadEnquiryForEvent());    });

    getUserName();
  }

  final ScrollController _imageScrollController = ScrollController();
  final TextEditingController _taskDescriptionController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _maplinkController = TextEditingController();
  final TextEditingController _taskChoosedateController = TextEditingController();
  final TextEditingController _taskChoosetimeController = TextEditingController();
  late TabController _tabController;
  List<Tab> _tabs = [];
  bool _isControllerInitialized = false;
  Key _checklistKey = UniqueKey();

  bool _canScrollLeft = false;
  bool _canScrollRight = false;
  final GlobalKey _firstTabKey = GlobalKey();

  void _scrollTabs(double delta) {
    if (_firstTabKey.currentContext != null) {
      final scrollable = Scrollable.of(_firstTabKey.currentContext!);
      scrollable.position.animateTo(
        scrollable.position.pixels + delta,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settingsprovider = context.watch<SettingsBloc>().state;
    final sideState = ref.watch(sidebarProvider);

    final newTabs = [
      Tab(key: _firstTabKey, text: "Info"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[13] == 1) const Tab(text: "Summary"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[13] == 1) const Tab(text: "Tasks"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[16] == 1)
        const Tab(text: "Quotations"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[19] == 1) const Tab(text: "Documents"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[85] == 1) const Tab(text: "Forms"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[14] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Complaints"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[15] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Periodic Service"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[100] == 1) const Tab(text: "History"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[18] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Receipt"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[48] == 1)
        const Tab(text: "Expense"),
      // Payment Tab (New)

      if (context.watch<PermissionBloc>().state.menuIsViewMap[37] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "CheckList Management"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[70] == 1)
        const Tab(text: "Payment Schedule"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[81] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Payment"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[71] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Refund Form"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[21] == 1) const Tab(text: "Invoice"),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[78] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Stock Use "),
      if (context.watch<PermissionBloc>().state.menuIsViewMap[79] == 1 &&
          sideState.name != 'Lead /')
        const Tab(text: "Stock Return"),
    ];

    if (!_isControllerInitialized || newTabs.length != _tabs.length) {
      _tabs = newTabs;
      _tabController = TabController(length: _tabs.length, vsync: this);
      _tabController.addListener(() {
        setState(() {});
      });
      _isControllerInitialized = true;
    }
  }

  @override
  void dispose() {
    if (_isControllerInitialized) {
      _tabController.dispose();
    }
    super.dispose();
  }

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userName') ?? "Admin";
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // setTabs() {
  //   tabs = [
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[13] == 1) const Tab(text: "Tasks"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[14] == 1 &&
  //         sideState.name != 'Lead /')
  //       const Tab(text: "Complaints"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[15] == 1 &&
  //         sideState.name != 'Lead /')
  //       const Tab(text: "Periodic Service"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[16] == 1)
  //       const Tab(text: "Quotations"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[19] == 1 &&
  //         sideState.name != 'Lead /')
  //       const Tab(text: "Documents"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[18] == 1 &&
  //         sideState.name != 'Lead /')
  //       const Tab(text: "Receipt"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[30] == 1)
  //       const Tab(text: "Task Documents"),
  //     if (context.watch<PermissionBloc>().state.menuIsViewMap[37] == 1 &&
  //         sideState.name != 'Lead /')
  //       const Tab(text: "CheckList Management"),
  //   ];
  // }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(leadFormProvider);

    final customerDetailsState =
        context.watch<CustomerDetailsBloc>().state;
    final dropDownState = context.watch<DropDownBloc>().state;
    final sideState = ref.watch(sidebarProvider);
    final settingsprovider = context.watch<SettingsBloc>().state;
    // final screenWidth = MediaQuery.of(context).size.width;

    final leadDetailsState = context.watch<LeadDetailsBloc>().state;
    final customerState = context.watch<CustomerBloc>().state;

    // final List<SidebarOption> sidebarOptions = [
    //   SidebarOption(
    //     title: 'Leads',
    //     iconPath: 'assets/images/Leads.svg',
    //     content: const LeadPage(),
    //   ),
    //   SidebarOption(
    //       title: 'Customers',
    //       iconPath: 'assets/images/user-group-03.svg',
    //       content: const CustomerPage()),
    //   // SidebarOption(
    //   //   title: 'Workers',
    //   //   iconPath: 'assets/images/Workers.svg',
    //   //   content: const Center(
    //   //     child: Text(
    //   //       'Workers',
    //   //       style: TextStyle(fontSize: 24),
    //   //     ),
    //   //   ),
    //   // ),
    //   // SidebarOption(
    //   //   title: 'Chats',
    //   //   iconPath: 'assets/images/comment-01.svg',
    //   //   content: const Center(
    //   //     child: Text(
    //   //       'Chats Content',
    //   //       style: TextStyle(fontSize: 24),
    //   //     ),
    //   //   ),
    //   // ),
    //   SidebarOption(
    //       title: 'Settings',
    //       iconPath: 'assets/images/settings-02.svg',
    //       content: const SettingsPage()),
    //   SidebarOption(
    //     title: 'Task Reports',
    //     iconPath: 'assets/images/Reports.svg',
    //     content: const Center(child: TaskPageReport()),
    //   ),
    //   SidebarOption(
    //     title: 'Service Reports',
    //     iconPath: 'assets/images/Reports.svg',
    //     content: const Center(child: ServicePageReport()),
    //   ),
    // ];

    return WillPopScope(
        onWillPop: () async {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
            return false; // Prevent default behavior since we popped manually
          }

          // Existing fallback logic for web dashboard view override
          ref.read(sidebarProvider.notifier).replaceWidget(true, '');
          ref.read(sidebarProvider.notifier).replaceWidgetCustomer(true, '');
          AppStyles.isWebScreen(context)
              ? context.read<LeadsBloc>().add(const SearchLeadsEvent())
              : context.read<LeadsBloc>().add(const SearchLeadsEvent());
          AppStyles.isWebScreen(context)
              ? context.read<CustomerBloc>().add(const SearchCustomersEvent())
              : context.read<CustomerBloc>().add(const SearchCustomersEvent());
          context.read<LeadDetailsBloc>().add(FetchLeadDetailsEvent(widget.customerId));

          return false; // Prevent exiting the app
        },
        child: Scaffold(
          key: _scaffoldKey,
          // appBar: screenWidth < _breakpoint
          //     ? AppBar(
          //         backgroundColor: AppColors.surfaceLight,
          //         elevation: 0,
          //         title: const Image(
          //           image: AssetImage('assets/images/logo.png'),
          //           height: 40,
          //         ),
          //         centerTitle: false,
          //       )
          //     : null,
          // drawer: screenWidth < _breakpoint
          //     ? Drawer(
          //         child: FutureBuilder<String>(
          //           future: getUserName(),
          //           builder: (context, snapshot) {
          //             if (snapshot.hasError) {
          //               return const CommonEmptyState(message: 'Error loading username');
          //             } else {
          //               final userName = snapshot.data ?? '';
          //               return CustomSidebar(
          //                 userName: userName,
          //                 options: sidebarOptions,
          //                 isDrawer: true,
          //                 width: screenWidth * 0.85,
          //               );
          //             }
          //           },
          //         ),
          //       )
          //     : null,
          // endDrawer: const UnmigratedFeaturePage(title: 'TaskDetailsWidget'),
          body: SafeArea(
            child: Row(
              children: [
                // if (screenWidth >= _breakpoint)
                //   FutureBuilder<String>(
                //     future: getUserName(),
                //     builder: (context, snapshot) {
                //       if (snapshot.hasError) {
                //         return const Text('Error loading username');
                //       } else {
                //         final userName = snapshot.data ?? '';
                //         return CustomSidebar(
                //           onPressed: () {
                //             // print('Home');
                //             // context.go(HomePage.route);
                //           },
                //           options: sidebarOptions,
                //           width: 200,
                //           isDrawer: false,
                //           userName: userName,
                //         );
                //       }
                //     },
                //   ),
                Expanded(
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //top
                        if (widget.report == 'true')
                          const SizedBox(
                            height: 20,
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 0),
                          color: AppColors.surfaceLight,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () {
                                  // Check if we can pop (pushed via Navigator/GoRouter)
                                  if (Navigator.of(context).canPop()) {
                                    Navigator.of(context).pop();
                                    return;
                                  }

                                  // Fallback for embedded views (mostly old web logic)
                                  ref.read(sidebarProvider.notifier).replaceWidget(true, '');
                                  ref.read(sidebarProvider.notifier).replaceWidgetCustomer(true, '');
                                  AppStyles.isWebScreen(context)
                                      ? context.read<LeadsBloc>().add(const SearchLeadsEvent())
                                      : context.read<LeadsBloc>().add(const SearchLeadsEvent());
                                  AppStyles.isWebScreen(context)
                                      ? context.read<CustomerBloc>().add(const SearchCustomersEvent())
                                      : context.read<CustomerBloc>().add(const SearchCustomersEvent());
                                  context.read<LeadDetailsBloc>().add(FetchLeadDetailsEvent(
                                      widget.customerId));
                                },
                                child: Icon(
                                  Icons.arrow_back,
                                  size: 18,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(width: 10),
                              AppStyles.isWebScreen(context)
                                  ? Text(
                                      context.watch<LeadDetailsBloc>().state.leadDetails != null
                                          ? context.watch<LeadDetailsBloc>().state.leadDetails!.customerName
                                          : '',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          color: AppColors.navy,
                                          fontWeight: FontWeight.w600),
                                    )
                                  : Expanded(
                                      child: Text(
                                        context.watch<LeadDetailsBloc>().state.leadDetails != null
                                            ? context.watch<LeadDetailsBloc>().state.leadDetails!.customerName
                                            : '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 18),
                                      ),
                                    ),
                              const SizedBox(width: 10),
                              if (context.watch<PermissionBloc>().state.menuIsEditMap[4] == 1)
                                IconButton(
                                    onPressed: () async {
                                      context.read<LeadDetailsBloc>().add(FetchLeadDetailsEvent(widget.customerId));
                                      context.read<LeadsBloc>().add(const LoadLeadDropdownsEvent());
                                      final form = ref.read(leadFormProvider);
                                      form.customerId = int.parse(widget.customerId);
                                      if (leadDetailsState.leadDetails != null) {
                                        form.enquirySourceController.text =
                                            leadDetailsState.leadDetails!.enquirySourceName.toString();
                                        form.enquiryForController.text =
                                            leadDetailsState.leadDetails!.enquiryForName.toString();
                                        form.selectedEnquirySourceId =
                                            leadDetailsState.leadDetails!.enquirySourceId;
                                      }
                                      await showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const NewLeadDrawerWidget(
                                            isEdit: true,
                                          );
                                        },
                                      );
                                      if (context.mounted) {
                                        context.read<LeadDetailsBloc>().add(FetchLeadDetailsEvent(widget.customerId));
                                      }
                                    },
                                    icon: const Icon(Icons.edit)),
                              if (context.watch<PermissionBloc>().state.menuIsDeleteMap[
                                      sideState.name == 'Lead /' ? 3 : 4] ==
                                  1)
                                IconButton(
                                  onPressed: () {
                                    showConfirmationDialog(
                                      context: context,
                                      title: 'Delete Customer/Lead',
                                      content:
                                          'Are you sure you want to delete this ${sideState.name == 'Lead /' ? 'lead' : 'customer'}?',
                                      onCancel: () =>
                                          Navigator.of(context).pop(),
                                      onConfirm: () async {
                                        // Close confirmation dialog first to avoid blocking the loader
                                        Navigator.of(context).pop();

                                        // Perform deletion while page is still mounted
                                        if (sideState.name == 'Lead /') {
                                          context.read<LeadsBloc>().add(DeleteLeadEvent(widget.customerId));
                                        } else {
                                          context.read<CustomerBloc>().add(DeleteCustomerEvent(widget.customerId));
                                        }

                                        if (context.mounted) {
                                          // Optimistic removal from lists
                                          
                                          

                                          // Now go back from details page
                                          if (Navigator.of(context).canPop()) {
                                            Navigator.of(context).pop();
                                          } else {
                                            // Fallback for embedded views (Web logic)
                                            ref.read(sidebarProvider.notifier).replaceWidget(
                                                true, '');
                                            ref.read(sidebarProvider.notifier).replaceWidgetCustomer(
                                                true, '');
                                          }

                                          // Refresh the list silently on the previous page
                                          context.read<CustomerBloc>().add(const SearchCustomersEvent());
                                        }
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.error),
                                ),
                              const SizedBox(width: 20),
                              if (_canScrollLeft)
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => _scrollTabs(-150),
                                  icon: const Icon(Icons.arrow_back_ios_new,
                                      size: 16),
                                ),
                              Expanded(
                                child: NotificationListener<Notification>(
                                  onNotification: (notification) {
                                    if (notification is ScrollNotification ||
                                        notification
                                            is ScrollMetricsNotification) {
                                      final metrics = notification
                                              is ScrollNotification
                                          ? notification.metrics
                                          : (notification
                                                  as ScrollMetricsNotification)
                                              .metrics;
                                      if (metrics.maxScrollExtent > 0) {
                                        setState(() {
                                          _canScrollLeft = metrics.pixels > 5;
                                          _canScrollRight = metrics.pixels <
                                              metrics.maxScrollExtent - 5;
                                        });
                                      } else {
                                        if (_canScrollLeft || _canScrollRight) {
                                          setState(() {
                                            _canScrollLeft = false;
                                            _canScrollRight = false;
                                          });
                                        }
                                      }
                                    }
                                    return false;
                                  },
                                  child: Container(
                                    height: 42,
                                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: TabBar(
                                      controller: _tabController,
                                      labelColor: AppColors.primaryBlue,
                                      unselectedLabelColor: AppColors.navy,
                                      indicator: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        color: AppColors.surfaceLight,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.ink.withValues(alpha: 0.04),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      indicatorPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                                      indicatorSize: TabBarIndicatorSize.tab,
                                      tabAlignment: TabAlignment.start,
                                      isScrollable: true,
                                      dividerColor: AppColors.transparent,
                                      labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                                      labelStyle: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13),
                                      unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13),
                                      tabs: _tabs,
                                    ),
                                  ),
                                ),
                              ),
                              if (_canScrollRight)
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => _scrollTabs(150),
                                  icon: const Icon(Icons.arrow_forward_ios,
                                      size: 16),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[13] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text == "Tasks")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                      
                                      showDialog(
                                        barrierDismissible: false,
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'TaskCreationWidget');
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Create Task'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[37] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text ==
                                      "CheckList Management")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'Add Checklist');
                                        },
                                      ).then((value) {
                                        if (value == true) {
                                          setState(() {
                                            _checklistKey = UniqueKey();
                                          });
                                        }
                                      });
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Checklist'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[15] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text ==
                                      "Periodic Service")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                      showDialog(
                                        barrierDismissible: false,
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'AmcCreationWidget');
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Periodic Service'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[48] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text == "Expense")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      showDialog(
                                        barrierDismissible: false,
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'AddExpenseManagement');
                                        },
                                      ).then((_) {
                                        if (context.mounted) {
                                          context.read<CustomerDetailsBloc>().add(
                                            LoadCustomerExpensesEvent(widget.customerId.toString()),
                                          );
                                        }
                                      });
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Expense'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[18] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text == "Receipt")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                      
                                      showDialog(
                                        barrierDismissible: false,
                                        context: context,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'Add Receipt');
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Receipt'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[14] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text ==
                                      "Complaints")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                      
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'ServiceCreationWidget');
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Complaint'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[81] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text == "Payment")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (BuildContext context) {
                                          return const UnmigratedFeaturePage(title: 'AddPaymentWidget');
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Payment'),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                              if (context.watch<PermissionBloc>().state.menuIsSaveMap[16] == 1 &&
                                  _isControllerInitialized &&
                                  _tabs[_tabController.index].text ==
                                      "Quotations")
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                      
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const UnmigratedFeaturePage(title: 'QuotationCreationWidget'),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('New Quotation '),
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        //down
                        Expanded(
                          child: Row(
                            children: [
                              // Left Panel
                              /* if (AppStyles.isWebScreen(context))
                              Expanded(
                                flex: 2,
                                child: context.watch<LeadDetailsBloc>().state.leadDetails != null
                                    ? ListView(
                                        padding: const EdgeInsets.all(16.0),
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.ink.withValues(alpha: 0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                                            ),
                                            child: Row(
                                              children: [
                                                const CircleAvatar(
                                                  radius: 20,
                                                  backgroundColor:
                                                      AppColors.navy,
                                                  child: Icon(
                                                      Icons.person_rounded,
                                                      size: 30,
                                                      color: AppColors.silver),
                                                ),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          context.watch<LeadDetailsBloc>().state.leadDetails!
                                                              .customerName,
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                      ),
                                                      // Text(
                                                      //   'Order No : 20392',
                                                      //   style: TextStyle(
                                                      //       fontWeight: FontWeight.w500),
                                                      // )
                                                      const SizedBox(
                                                        width: 10,
                                                      ),
                                                      if (context.watch<PermissionBloc>().state.menuIsEditMap[
                                                              4] ==
                                                          1)
                                                        IconButton(
                                                            onPressed:
                                                                () async {
                                                              await leadDetailsState
                                                                  .fetchLeadDetails(
                                                                      widget
                                                                          .customerId,
                                                                      context);
                                                              await form
                                                                  .getLeadDropdowns(
                                                                      context);

                                                              form
                                                                  .customerId = int.tryParse(widget.customerId) ?? 0;
                                                              final form =
                                                                  Provider.of<
                                                                          LeadsState>(
                                                                      context,
                                                                      listen:
                                                                          false);
                                                              form
                                                                      .enquirySourceController
                                                                      .text =
                                                                  leadDetailsState
                                                                      .leadDetails!
                                                                      .enquirySourceName
                                                                      .toString();
                                                              final dropDownState =
                                                                  Provider.of<
                                                                          DropDownProvider>(
                                                                      context,
                                                                      listen:
                                                                          false);
                                                              form.selectedEnquirySourceId =
                                                                  leadDetailsState
                                                                      .leadDetails!
                                                                      .enquirySourceId;
                                                              // sideState
                                                              //     .setSelectedIndex(1);
                                                              // context
                                                              //     .go(HomePage.route);
                                                              showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (BuildContext
                                                                        context) {
                                                                  return const NewLeadDrawerWidget(
                                                                    isEdit:
                                                                        true,
                                                                  );
                                                                },
                                                              );
                                                              // customerDetailsState
                                                              //         .nameController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .customerName;
                                                              // customerDetailsState
                                                              //         .phoneController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .contactNumber;
                                                              // customerDetailsState
                                                              //         .emailController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .email;
                                                              // customerDetailsState
                                                              //         .addressController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .address1;
                                                              // customerDetailsState
                                                              //         .cityController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .address2;
                                                              // customerDetailsState
                                                              //         .districtController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .address3;
                                                              // customerDetailsState
                                                              //         .pincodeController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .pincode;
                                                              // customerDetailsState
                                                              //         .maplinkController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .mapLink;
                                                              // customerDetailsState
                                                              //         .stateController
                                                              //         .text =
                                                              //     customerDetailsState
                                                              //         .leadDetails!
                                                              //         .address4;
                                                              // editProfile(context);
                                                            },
                                                            icon: const Icon(
                                                                Icons.edit))
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 2),
                                          ),
                                          CustomerCard(
                                            title: "Contact",
                                            content: [
                                              // DetailRow(
                                              //     label: "Email",
                                              //     value: customerDetailsState
                                              //         .leadDetails!.email),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Divider(
                                                  color: AppColors.greyMid.withValues(alpha: 
                                                      0.4), // You can adjust the color as per your design
                                                  thickness: 0.4,
                                                  height: 1,
                                                ),
                                              ),
                                              DetailRow(
                                                  label: "Phone no",
                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                      .contactNumber
                                                      .toString()),
                                            ],
                                          ),
                                          CustomerCard(
                                            title: "More Info",
                                            content: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  DetailRow(
                                                      label: "Address",
                                                      value:
                                                          context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                  .address ??
                                                              ''),
                                                  SizedBox(
                                                    height: 2
                                                  ),
                                                  DetailRow(
                                                      label: "Enquiry For",
                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                              .enquiryForName ??
                                                          ''),
                                                  SizedBox(
                                                    height: 2
                                                  ),
                                                  DetailRow(
                                                      label: "Enquiry Source",
                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                              .enquirySourceName ??
                                                          ''),
                                                  SizedBox(
                                                    height: 2
                                                  ),
                                                  DetailRow(
                                                      label: "Consumer Number",
                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                              .consumerNumber ??
                                                          ''),
                                                  // SizedBox(
                                                  //   height: 2
                                                  // ),
                                                  // DetailRow(
                                                  //     label: "Contact Number",
                                                  //     value: customerDetailsState
                                                  //             .leadDetails!
                                                  //             .phoneNumber ??
                                                  //         ''),
                                                  const SizedBox(
                                                    height: 2),
                                                  ),
                                                  const Text(
                                                    "Location: ",
                                                    style: TextStyle(
                                                        color:
                                                            AppColors.greyMid),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: InkWell(
                                                          onTap: () {
                                                            String
                                                                locationData =
                                                                context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                    .location
                                                                    .toString();

                                                            print(
                                                                'DEBUG: Raw location data: "$locationData"');
                                                            print(
                                                                'DEBUG: Location length: ${locationData.length}');
                                                            print(
                                                                'DEBUG: Location characters: ${locationData.codeUnits}');

                                                            _openMaps(
                                                                locationData);
                                                          },
                                                          child: Text(
                                                            context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                .location
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .blue),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 1,
                                                          ),
                                                        ),
                                                      ),
                                                      IconButton(
                                                        color: AppColors.greyMid,
                                                        onPressed: () {
                                                          Clipboard.setData(
                                                            ClipboardData(
                                                              text: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                  .location
                                                                  .toString(),
                                                            ),
                                                          );
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            const SnackBar(
                                                              content: Text(
                                                                  'Link copied to clipboard!'),
                                                            ),
                                                          );
                                                        },
                                                        icon: const Icon(
                                                            Icons.copy),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          // Basic Information
                                          CustomerCard(
                                            title: "Basic",
                                            content: [
                                              DetailRow(
                                                label: "Lead Name",
                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                        .customerName ??
                                                    '',
                                              ),
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                label: "Source",
                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                        .sourceCategoryName ??
                                                    '',
                                              ),
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                label: "Mobile No",
                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                    .contactNumber
                                                    .toString(),
                                              ),
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                label: "Enquiry Source",
                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                        .enquirySourceName ??
                                                    '',
                                              ),
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                label: "Enquiry For",
                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                        .enquiryForName ??
                                                    '',
                                              ),
                                              const SizedBox(height: 2),

                                              DetailRow(
                                                label: "Total project cost",
                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                    .displayProjectCost,
                                              ),
                                              // DetailRow(
                                              //   label: "Engineer",
                                              //   value: customerDetailsState
                                              //       .leadDetails!.engineerName,
                                              // ),
                                              // DetailRow(
                                              //   label: "Engineer Organization",
                                              //   value: customerDetailsState
                                              //       .leadDetails!.organization,
                                              // ),
                                              // DetailRow(
                                              //   label: "Engineer Mobile",
                                              //   value: customerDetailsState
                                              //       .leadDetails!.engineerMobile,
                                              // ),
                                              // DetailRow(
                                              //   label: "Engineer City",
                                              //   value: customerDetailsState
                                              //       .leadDetails!.engineerCity,
                                              // ),
                                              // DetailRow(
                                              //   label: "Engineer District",
                                              //   value: customerDetailsState
                                              //       .leadDetails!.engineerDistrict,
                                              // ),
                                            ],
                                          ),

                                          // Address Details
                                          CustomerCard(
                                            title: "Address Details",
                                            content: [
                                              // Address
                                              DetailRow(
                                                  label: "Address",
                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                          .address ??
                                                      ''),

                                              // Latitude
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                  label: "Latitude",
                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!.latitude
                                                      .toString()),

                                              // Longitude
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                  label: "Longitude",
                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!.longitude
                                                      .toString()),

                                              // District
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                  label: "District",
                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                          .districtName ??
                                                      ''),

                                              // Firestation
                                              const SizedBox(height: 2),
                                              DetailRow(
                                                  label: "Firestation",
                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                      .firestationName.toString()),
                                              const SizedBox(height: 2),
                                              const Text(
                                                'Location',
                                                style: TextStyle(
                                                    color: AppColors.greyMid),
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        String locationData =
                                                            context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                .location
                                                                .toString();

                                                        print(
                                                            'DEBUG: Raw location data: "$locationData"');
                                                        print(
                                                            'DEBUG: Location length: ${locationData.length}');
                                                        print(
                                                            'DEBUG: Location characters: ${locationData.codeUnits}');

                                                        _openMaps(locationData);
                                                      },
                                                      child: Text(
                                                        context.watch<LeadDetailsBloc>().state.leadDetails!
                                                            .location
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: AppColors.navy),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    color: AppColors.greyMid,
                                                    onPressed: () {
                                                      Clipboard.setData(
                                                        ClipboardData(
                                                          text:
                                                              context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                  .location
                                                                  .toString(),
                                                        ),
                                                      );
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                              'Link copied to clipboard!'),
                                                        ),
                                                      );
                                                    },
                                                    icon:
                                                        const Icon(Icons.copy),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),

                                          // Additional
                                          CustomerCard(
                                            title: "Additional Details",
                                            content: (context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ??
                                                        [])
                                                    .isNotEmpty
                                                ? (context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ?? [])
                                                    .where((field) =>
                                                        (field.customFieldName !=
                                                                null &&
                                                            field
                                                                .customFieldName
                                                                .toString()
                                                                .isNotEmpty) &&
                                                        (field.datavalue !=
                                                                null &&
                                                            field.datavalue
                                                                .toString()
                                                                .isNotEmpty))
                                                    .map<Widget>(
                                                      (field) => DetailRow(
                                                        label: field
                                                            .customFieldName
                                                            .toString()
                                                            .replaceAll(
                                                                '_', ' '),
                                                        value: field.datavalue
                                                                ?.toString() ??
                                                            '',
                                                      ),
                                                    )
                                                    .toList()
                                                : [],
                                          )
                                        ],
                                      )
                                    : Container(),
                              ), */
                              // Right Panel
                              /* if (!AppStyles.isWebScreen(context))
                              const SizedBox(
                                width: 15,
                              ), */
                              Expanded(
                                // flex: 4,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 15.0),
                                  child: Column(
                                    children: [
                                      /* // COMMENTED OUT OLD TAB BAR SECTION
                                      // Tabs
                                      // Tabs
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TabBar(
                                              labelColor: AppColors.primaryBlue,
                                              unselectedLabelColor:
                                                  AppColors.slate,
                                              indicatorColor:
                                                  AppColors.primaryBlue,
                                              tabAlignment: TabAlignment.start,
                                              isScrollable: true,
                                              dividerColor: AppColors.surfaceLight,
                                              labelStyle: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                              unselectedLabelStyle:
                                                  const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                              tabs: tabs,
                                            ),
                                          ),
                                          if (context.watch<PermissionBloc>().state.menuIsSaveMap[13] ==
                                              1)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: ElevatedButton.icon(
                                                onPressed: () {
                                                  context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                                  
                                                  showDialog(
                                                    barrierDismissible: false,
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return const UnmigratedFeaturePage(title: 'TaskCreationWidget');
                                                    },
                                                  );
                                                },
                                                icon: const Icon(Icons.add),
                                                label:
                                                    const Text('Create Task'),
                                                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                                                  backgroundColor:
                                                      AppColors.primaryBlue,
                                                  foregroundColor: AppColors.surfaceLight,
                                                  padding:
                                                      AppStyles.isWebScreen(
                                                              context)
                                                          ? const EdgeInsets
                                                              .symmetric(
                                                              horizontal: 16,
                                                              vertical: 12)
                                                          : const EdgeInsets
                                                              .symmetric(
                                                              horizontal: 16,
                                                              vertical: 0),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    */

                                      // Tab views
                                      Expanded(
                                        child: TabBarView(
                                          controller: _tabController,
                                          children: [
                                            // Info Tab
                                            context.watch<LeadDetailsBloc>().state.leadDetails != null
                                                ? (AppStyles.isWebScreen(
                                                        context)
                                                    ? Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Left Half
                                                          Expanded(
                                                            child: ListView(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(
                                                                      16.0),
                                                              children: [
                                                                // Contact
                                                                CustomerCard(
                                                                  title:
                                                                      "Contact",
                                                                  content: [
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          8.0),
                                                                      child:
                                                                          Divider(
                                                                        color: Colors
                                                                            .grey
                                                                            .withValues(alpha: 0.4),
                                                                        thickness:
                                                                            0.4,
                                                                        height:
                                                                            1,
                                                                      ),
                                                                    ),
                                                                    DetailRow(
                                                                        label:
                                                                            "Phone no",
                                                                        value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                            .contactNumber
                                                                            .toString()),
                                                                  ],
                                                                ),
                                                                // More Info
                                                                // CustomerCard(
                                                                //   title:
                                                                //       "More Info",
                                                                //   content: [
                                                                //     Column(
                                                                //       crossAxisAlignment:
                                                                //           CrossAxisAlignment
                                                                //               .start,
                                                                //       children: [
                                                                //         DetailRow(
                                                                //             label:
                                                                //                 "Address",
                                                                //             value:
                                                                //                 context.read<LeadDetailsBloc>().state.leadDetails!.address ?? ''),
                                                                //         const SizedBox(
                                                                //             height:
                                                                //                 2),
                                                                //         DetailRow(
                                                                //             label:
                                                                //                 "Enquiry For",
                                                                //             value:
                                                                //                 context.read<LeadDetailsBloc>().state.leadDetails!.enquiryForName ?? ''),
                                                                //         const SizedBox(
                                                                //             height:
                                                                //                 2),
                                                                //         DetailRow(
                                                                //             label:
                                                                //                 "Enquiry Source",
                                                                //             value:
                                                                //                 context.read<LeadDetailsBloc>().state.leadDetails!.enquirySourceName ?? ''),
                                                                //         const SizedBox(
                                                                //             height:
                                                                //                 2),
                                                                //         DetailRow(
                                                                //             label:
                                                                //                 "Consumer Number",
                                                                //             value:
                                                                //                 context.read<LeadDetailsBloc>().state.leadDetails!.consumerNumber ?? ''),
                                                                //         const SizedBox(
                                                                //           height:
                                                                //               2,
                                                                //         ),
                                                                //         const Text(
                                                                //           "Location: ",
                                                                //           style:
                                                                //               TextStyle(color: AppColors.greyMid),
                                                                //         ),
                                                                //         Row(
                                                                //           children: [
                                                                //             Expanded(
                                                                //               child: InkWell(
                                                                //                 onTap: () {
                                                                //                   String locationData = context.read<LeadDetailsBloc>().state.leadDetails!.location.toString();

                                                                //                   print('DEBUG: Raw location data: "$locationData"');
                                                                //                   print('DEBUG: Location length: ${locationData.length}');
                                                                //                   print('DEBUG: Location characters: ${locationData.codeUnits}');

                                                                //                   _openMaps(locationData);
                                                                //                 },
                                                                //                 child: Text(
                                                                //                   context.read<LeadDetailsBloc>().state.leadDetails!.location.toString(),
                                                                //                   style: const TextStyle(color: AppColors.navy),
                                                                //                   overflow: TextOverflow.ellipsis,
                                                                //                   maxLines: 1,
                                                                //                 ),
                                                                //               ),
                                                                //             ),
                                                                //             IconButton(
                                                                //               color: AppColors.greyMid,
                                                                //               onPressed: () {
                                                                //                 Clipboard.setData(
                                                                //                   ClipboardData(
                                                                //                     text: context.read<LeadDetailsBloc>().state.leadDetails!.location.toString(),
                                                                //                   ),
                                                                //                 );
                                                                //                 ScaffoldMessenger.of(context).showSnackBar(
                                                                //                   const SnackBar(
                                                                //                     content: Text('Link copied to clipboard!'),
                                                                //                   ),
                                                                //                 );
                                                                //               },
                                                                //               icon: const Icon(Icons.copy),
                                                                //             ),
                                                                //           ],
                                                                //         ),
                                                                //       ],
                                                                //     ),
                                                                //   ],
                                                                // ),
                                                                // Basic Information
                                                                CustomerCard(
                                                                  title:
                                                                      "Basic",
                                                                  content: [
                                                                    DetailRow(
                                                                      label:
                                                                          "Lead Name",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                              .customerName ??
                                                                          '',
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                      label:
                                                                          "Source",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                              .sourceCategoryName ??
                                                                          '',
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                      label:
                                                                          "Mobile No",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                          .contactNumber
                                                                          .toString(),
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                      label:
                                                                          "Enquiry Source",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                              .enquirySourceName ??
                                                                          '',
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                      label:
                                                                          "Enquiry For",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                              .enquiryForName ??
                                                                          '',
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                      label:
                                                                          "Total project cost",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                          .displayProjectCost,
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                      label:
                                                                          "Sub Source",
                                                                      value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                          .referenceName,
                                                                    ),
                                                                  ],
                                                                ),
                                                                // Address Details
                                                                CustomerCard(
                                                                  title:
                                                                      "Address Details",
                                                                  content: [
                                                                    // Address
                                                                    DetailRow(
                                                                        label:
                                                                            "Address",
                                                                        value: context.read<LeadDetailsBloc>().state.leadDetails!.address ??
                                                                            ''),

                                                                    // Latitude
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                        label:
                                                                            "Latitude",
                                                                        value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                            .latitude
                                                                            .toString()),

                                                                    // Longitude
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                        label:
                                                                            "Longitude",
                                                                        value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                            .longitude
                                                                            .toString()),

                                                                    // District
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                        label:
                                                                            "District",
                                                                        value: context.read<LeadDetailsBloc>().state.leadDetails!.districtName ??
                                                                            ''),

                                                                    // Consumer Number
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    DetailRow(
                                                                        label:
                                                                            "Consumer Number",
                                                                        value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                            .consumerNumber
                                                                            .toString()),
                                                                    const SizedBox(
                                                                        height:
                                                                            2),
                                                                    const Text(
                                                                      'Location',
                                                                      style: TextStyle(
                                                                          color:
                                                                              AppColors.greyMid),
                                                                    ),
                                                                    Row(
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              InkWell(
                                                                            onTap:
                                                                                () {
                                                                              String locationData = context.read<LeadDetailsBloc>().state.leadDetails!.location.toString();

                                                                              print('DEBUG: Raw location data: "$locationData"');
                                                                              print('DEBUG: Location length: ${locationData.length}');
                                                                              print('DEBUG: Location characters: ${locationData.codeUnits}');

                                                                              _openMaps(locationData);
                                                                            },
                                                                            child:
                                                                                Text(
                                                                              context.read<LeadDetailsBloc>().state.leadDetails!.location.toString(),
                                                                              style: const TextStyle(color: AppColors.navy),
                                                                              overflow: TextOverflow.ellipsis,
                                                                              maxLines: 1,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        IconButton(
                                                                          color:
                                                                              AppColors.greyMid,
                                                                          onPressed:
                                                                              () async {
                                                                            final locStr =
                                                                                context.read<LeadDetailsBloc>().state.leadDetails!.location.toString() ?? '';
                                                                            if (locStr == 'null' ||
                                                                                locStr.trim().isEmpty) {
                                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                                const SnackBar(content: Text('No location available to copy')),
                                                                              );
                                                                              return;
                                                                            }
                                                                            await Clipboard.setData(ClipboardData(text: locStr));
                                                                            if (context.mounted) {
                                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                                const SnackBar(content: Text('Link copied to clipboard!')),
                                                                              );
                                                                            }
                                                                          },
                                                                          icon:
                                                                              const Icon(Icons.copy),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          // Right Half
                                                          Expanded(
                                                            child: ListView(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(
                                                                      16.0),
                                                              children: [
                                                                // Additional Details
                                                                Wrap(
                                                                  spacing: 10,
                                                                  runSpacing:
                                                                      10,
                                                                  crossAxisAlignment:
                                                                      WrapCrossAlignment
                                                                          .center,
                                                                  children: [
                                                                    if (sideState
                                                                            .name !=
                                                                        'Lead /')
                                                                      if (context.watch<PermissionBloc>().state.menuIsDeleteMap[4] ==
                                                                          1)
                                                                        CustomElevatedButton(
                          radius: 4,
                                                                          backgroundColor:
                                                                              AppColors.whiteColor,
                                                                          borderColor:
                                                                              AppColors.textRed,
                                                                          textColor:
                                                                              AppColors.textRed,
                                                                          buttonText:
                                                                              'Remove Registration',
                                                                          onPressed:
                                                                              () {
                                                                            showDialog(
                                                                              context: context,
                                                                              builder: (BuildContext context) {
                                                                                return AlertDialog(
                                                                                  title: const Text('Remove Registration'),
                                                                                  content: const Text('Are you sure you want to Remove Registration '),
                                                                                  actions: <Widget>[
                                                                                    TextButton(
                                                                                      child: const Text('Cancel'),
                                                                                      onPressed: () {
                                                                                        Navigator.of(context).pop(); // Close the dialog
                                                                                      },
                                                                                    ),
                                                                                    TextButton(
                                                                                      child: const Text('Remove Registration'),
                                                                                      onPressed: () {
                                                                                        context.read<CustomerDetailsBloc>().add(RemoveCustomerRegistrationEvent(widget.customerId));
                                                                                      },
                                                                                    ),
                                                                                  ],
                                                                                );
                                                                              },
                                                                            );
                                                                          },
                                                                        ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[61] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'KSEB',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'KSEB PDF',
                                                                            onGenerate: () async {
                                                                              return Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[63] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Vendor Agreement',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Vendor Agreement',
                                                                            onGenerate: () async {
                                                                              return Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[62] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Vendor Feasibility',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Vendor Feasibility',
                                                                            onGenerate: () async {
                                                                              return Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[101] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Annexture1',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Annexture1',
                                                                            pdfUrl: '${ApiConfig.getPdfAnnexure1}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfAnnexure1}${widget.customerId}');
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[102] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Annexture2',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Annexture 2',
                                                                            pdfUrl: '${ApiConfig.getPdfAnnexure2}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfAnnexure2}${widget.customerId}');
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[103] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Annexture3',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Annexture 3',
                                                                            pdfUrl: '${ApiConfig.getPdfAnnexure3}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfAnnexure3}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[105] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Net meter Agreement',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Net meter Agreement',
                                                                            pdfUrl: '${ApiConfig.getPdfNetMeterAgreement}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfNetMeterAgreement}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[106] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'MNRE Agreement',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'MNRE Agreement',
                                                                            pdfUrl: '${ApiConfig.getPdfMnreAgreement}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfMnreAgreement}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[107] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Loan Agreement',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Loan Agreement',
                                                                            pdfUrl: '${ApiConfig.getPdfLoanAgreement}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfLoanAgreement}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[108] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Schedule',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Schedule',
                                                                            pdfUrl: '${ApiConfig.getPdfSchedule}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfSchedule}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[109] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Completion Report',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Completion Report',
                                                                            pdfUrl: '${ApiConfig.getPdfCompletionReport}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfCompletionReport}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[110] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'KSEB Net Meter',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'KSEB Net Meter',
                                                                            pdfUrl: '${ApiConfig.getPdfKsebNetMeter}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfKsebNetMeter}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[111] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Vendor Agreement A3s',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Vendor Agreement A3s',
                                                                            pdfUrl: '${ApiConfig.getPdfVendorAgreement}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfVendorAgreement}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                    if (context.watch<PermissionBloc>().state.menuIsViewMap[112] ==
                                                                            1 &&
                                                                        sideState.name !=
                                                                            'Lead /')
                                                                      CustomElevatedButton(
                          radius: 4,
                                                                        backgroundColor:
                                                                            AppColors.whiteColor,
                                                                        borderColor:
                                                                            AppColors.bluebutton,
                                                                        textColor:
                                                                            AppColors.bluebutton,
                                                                        buttonText:
                                                                            'Warranty',
                                                                        onPressed:
                                                                            () async {
                                                                          PdfActionHelper.showPdfOptions(
                                                                            context: context,
                                                                            title: 'Warranty',
                                                                            pdfUrl: '${ApiConfig.getPdfWarranty}${widget.customerId}',
                                                                            onGenerate: () async {
                                                                              await GlobalLoader.showLoader(context);
                                                                              final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfWarranty}${widget.customerId}');
                                                                              GlobalLoader.stopLoader(context);
                                                                              return bytes ?? Uint8List(0);
                                                                            },
                                                                          );
                                                                        },

                                                                      ),
                                                                  ],
                                                                ),
                                                                const SizedBox(
                                                                    height: 20),
                                                                // ACTION BUTTONS (Moved here)
                                                                CustomerCard(
                                                                  title:
                                                                      "Additional Details",
                                                                  content: (context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ??
                                                                              [])
                                                                          .isNotEmpty
                                                                      ? (context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ??
                                                                              [])
                                                                          .where((field) =>
                                                                              (field.customFieldName != null && field.customFieldName.toString().isNotEmpty) &&
                                                                              (field.datavalue != null && field.datavalue.toString().isNotEmpty))
                                                                          .map<Widget>((field) => DetailRow(
                                                                                label: field.customFieldName.toString().replaceAll('_', ' '),
                                                                                value: field.datavalue?.toString() ?? '',
                                                                              ))
                                                                          .toList()
                                                                      : [
                                                                          if ((context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ?? [])
                                                                              .isEmpty)
                                                                            const Text('No additional details available')
                                                                        ],
                                                                ),
                                                              ],
                                                            ),
                                                          )
                                                        ],
                                                      )
                                                    : ListView(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16.0),
                                                        children: [
                                                          // Duplicate cards for Mobile View
                                                          // Contact
                                                          CustomerCard(
                                                            title: "Contact",
                                                            content: [
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        8.0),
                                                                child: Divider(
                                                                  color: Colors
                                                                      .grey
                                                                      .withValues(alpha: 
                                                                          0.4),
                                                                  thickness:
                                                                      0.4,
                                                                  height: 1,
                                                                ),
                                                              ),
                                                              DetailRow(
                                                                  label:
                                                                      "Phone no",
                                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                      .contactNumber
                                                                      .toString()),
                                                            ],
                                                          ),
                                                          // // More Info
                                                          // CustomerCard(
                                                          //   title: "More Info",
                                                          //   content: [
                                                          //     Column(
                                                          //       crossAxisAlignment:
                                                          //           CrossAxisAlignment
                                                          //               .start,
                                                          //       children: [
                                                          //         DetailRow(
                                                          //             label:
                                                          //                 "Address",
                                                          //             value: customerDetailsState
                                                          //                     .leadDetails!
                                                          //                     .address ??
                                                          //                 ''),
                                                          //         const SizedBox(
                                                          //             height:
                                                          //                 2),
                                                          //         DetailRow(
                                                          //             label:
                                                          //                 "Enquiry For",
                                                          //             value: customerDetailsState
                                                          //                     .leadDetails!
                                                          //                     .enquiryForName ??
                                                          //                 ''),
                                                          //         const SizedBox(
                                                          //             height:
                                                          //                 2),
                                                          //         DetailRow(
                                                          //             label:
                                                          //                 "Enquiry Source",
                                                          //             value: customerDetailsState
                                                          //                     .leadDetails!
                                                          //                     .enquirySourceName ??
                                                          //                 ''),
                                                          //         const SizedBox(
                                                          //             height:
                                                          //                 2),
                                                          //         DetailRow(
                                                          //             label:
                                                          //                 "Consumer Number",
                                                          //             value: customerDetailsState
                                                          //                     .leadDetails!
                                                          //                     .consumerNumber ??
                                                          //                 ''),
                                                          //         const SizedBox(
                                                          //             height:
                                                          //                 2),
                                                          //         const Text(
                                                          //           "Location: ",
                                                          //           style: TextStyle(
                                                          //               color: Color(
                                                          //                   0xFF8E97A3)),
                                                          //         ),
                                                          //         Row(
                                                          //           children: [
                                                          //             Expanded(
                                                          //               child:
                                                          //                   InkWell(
                                                          //                 onTap:
                                                          //                     () {
                                                          //                   String
                                                          //                       locationData =
                                                          //                       context.read<LeadDetailsBloc>().state.leadDetails!.location.toString();
                                                          //                   _openMaps(locationData);
                                                          //                 },
                                                          //                 child:
                                                          //                     Text(
                                                          //                   context.read<LeadDetailsBloc>().state.leadDetails!.location.toString(),
                                                          //                   style:
                                                          //                       const TextStyle(color: AppColors.navy),
                                                          //                   overflow:
                                                          //                       TextOverflow.ellipsis,
                                                          //                   maxLines:
                                                          //                       1,
                                                          //                 ),
                                                          //               ),
                                                          //             ),
                                                          //             IconButton(
                                                          //               color: Colors
                                                          //                   .grey,
                                                          //               onPressed:
                                                          //                   () {
                                                          //                 Clipboard
                                                          //                     .setData(
                                                          //                   ClipboardData(
                                                          //                     text: context.read<LeadDetailsBloc>().state.leadDetails!.location.toString(),
                                                          //                   ),
                                                          //                 );
                                                          //                 ScaffoldMessenger.of(context)
                                                          //                     .showSnackBar(
                                                          //                   const SnackBar(
                                                          //                     content: Text('Link copied to clipboard!'),
                                                          //                   ),
                                                          //                 );
                                                          //               },
                                                          //               icon: const Icon(
                                                          //                   Icons.copy),
                                                          //             ),
                                                          //           ],
                                                          //         ),
                                                          //       ],
                                                          //     ),
                                                          //   ],
                                                          // ),
                                                          // Basic Information
                                                          CustomerCard(
                                                            title: "Basic",
                                                            content: [
                                                              DetailRow(
                                                                label:
                                                                    "Lead Name",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                        .customerName ??
                                                                    '',
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                label: "Source",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                        .sourceCategoryName ??
                                                                    '',
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                label:
                                                                    "Mobile No",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                    .contactNumber
                                                                    .toString(),
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                label:
                                                                    "Enquiry Source",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                        .enquirySourceName ??
                                                                    '',
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                label:
                                                                    "Enquiry For",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                        .enquiryForName ??
                                                                    '',
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                label:
                                                                    "Sub Source",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                    .referenceName,
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                label:
                                                                    "Total project cost :",
                                                                value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                        .totalProjectCost
                                                                        .toString() ??
                                                                    '',
                                                              ),
                                                            ],
                                                          ),
                                                          // Address Details
                                                          CustomerCard(
                                                            title:
                                                                "Address Details",
                                                            content: [
                                                              // Address
                                                              DetailRow(
                                                                  label:
                                                                      "Address",
                                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                          .address ??
                                                                      ''),

                                                              // Latitude
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                  label:
                                                                      "Latitude",
                                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                      .latitude
                                                                      .toString()),

                                                              // Longitude
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                  label:
                                                                      "Longitude",
                                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                      .longitude
                                                                      .toString()),

                                                              // District
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                  label:
                                                                      "District",
                                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                          .districtName ??
                                                                      ''),

                                                              // Consumer Number
                                                              const SizedBox(
                                                                  height: 2),
                                                              DetailRow(
                                                                  label:
                                                                      "Consumer Number",
                                                                  value: context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                      .consumerNumber
                                                                      .toString()),
                                                              const SizedBox(
                                                                  height: 2),
                                                              const Text(
                                                                'Location',
                                                                style: TextStyle(
                                                                    color: Color(
                                                                        0xFF8E97A3)),
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        InkWell(
                                                                      onTap:
                                                                          () {
                                                                        String locationData = context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                            .location
                                                                            .toString();
                                                                        _openMaps(
                                                                            locationData);
                                                                      },
                                                                      child:
                                                                          Text(
                                                                        context.watch<LeadDetailsBloc>().state.leadDetails!
                                                                            .location
                                                                            .toString(),
                                                                        style: const TextStyle(
                                                                            color:
                                                                                AppColors.navy),
                                                                        overflow:
                                                                            TextOverflow.ellipsis,
                                                                        maxLines:
                                                                            1,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  IconButton(
                                                                    color: Colors
                                                                        .grey,
                                                                    onPressed:
                                                                        () async {
                                                                      final locStr =
                                                                          context.read<LeadDetailsBloc>().state.leadDetails!.location.toString() ??
                                                                              '';
                                                                      if (locStr ==
                                                                              'null' ||
                                                                          locStr
                                                                              .trim()
                                                                              .isEmpty) {
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          const SnackBar(
                                                                              content: Text('No location available to copy')),
                                                                        );
                                                                        return;
                                                                      }
                                                                      await Clipboard.setData(
                                                                          ClipboardData(
                                                                              text: locStr));
                                                                      if (context
                                                                          .mounted) {
                                                                        ScaffoldMessenger.of(context)
                                                                            .showSnackBar(
                                                                          const SnackBar(
                                                                              content: Text('Link copied to clipboard!')),
                                                                        );
                                                                      }
                                                                    },
                                                                    icon: const Icon(
                                                                        Icons
                                                                            .copy),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ), // Additional Details
                                                          Wrap(
                                                            spacing: 10,
                                                            runSpacing: 10,
                                                            crossAxisAlignment:
                                                                WrapCrossAlignment
                                                                    .center,
                                                            children: [
                                                              if (sideState
                                                                      .name !=
                                                                  'Lead /')
                                                                if (context.watch<PermissionBloc>().state.menuIsDeleteMap[
                                                                        4] ==
                                                                    1)
                                                                  CustomElevatedButton(
                          radius: 4,
                                                                    backgroundColor:
                                                                        AppColors
                                                                            .whiteColor,
                                                                    borderColor:
                                                                        AppColors
                                                                            .textRed,
                                                                    textColor:
                                                                        AppColors
                                                                            .textRed,
                                                                    buttonText:
                                                                        'Remove Registration',
                                                                    onPressed:
                                                                        () {
                                                                      showDialog(
                                                                        context:
                                                                            context,
                                                                        builder:
                                                                            (BuildContext
                                                                                context) {
                                                                          return AlertDialog(
                                                                            title:
                                                                                const Text('Remove Registration'),
                                                                            content:
                                                                                const Text('Are you sure you want to Remove Registration '),
                                                                            actions: <Widget>[
                                                                              TextButton(
                                                                                child: const Text('Cancel'),
                                                                                onPressed: () {
                                                                                  Navigator.of(context).pop(); // Close the dialog
                                                                                },
                                                                              ),
                                                                              TextButton(
                                                                                child: const Text('Remove Registration'),
                                                                                onPressed: () {
                                                                                  context.read<CustomerDetailsBloc>().add(RemoveCustomerRegistrationEvent(widget.customerId));
                                                                                },
                                                                              ),
                                                                            ],
                                                                          );
                                                                        },
                                                                      );
                                                                    },
                                                                  ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          61] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'KSEB',
                                                                  onPressed:
                                                                      () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'KSEB PDF',
                                                                       onGenerate: () async {
                                                                         return Uint8List(0) ?? Uint8List(0);
                                                                       },
                                                                     );

                                                                  },
                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          63] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Vendor Agreement',
                                                                  onPressed:
                                                                      () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Vendor Agreement',
                                                                       onGenerate: () async {
                                                                         return Uint8List(0) ?? Uint8List(0);
                                                                       },
                                                                     );

                                                                  },
                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          62] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Vendor Feasibility',
                                                                  onPressed:
                                                                      () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Vendor Feasibility',
                                                                       onGenerate: () async {
                                                                         return Uint8List(0) ?? Uint8List(0);
                                                                       },
                                                                     );

                                                                  },
                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          61] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Annexture1',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Annexture1',
                                                                       pdfUrl: '${ApiConfig.getPdfAnnexure1}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfAnnexure1}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          63] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Annexture2',
                                                                  onPressed:
                                                                      () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Annexture 2',
                                                                       pdfUrl: '${ApiConfig.getPdfAnnexure2}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfAnnexure2}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          62] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Annexture3',
                                                                  onPressed:
                                                                      () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Annexture 3',
                                                                       pdfUrl: '${ApiConfig.getPdfAnnexure3}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfAnnexure3}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          105] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Net meter Agreement',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Net meter Agreement',
                                                                       pdfUrl: '${ApiConfig.getPdfNetMeterAgreement}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfNetMeterAgreement}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          106] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'MNRE Agreement',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'MNRE Agreement',
                                                                       pdfUrl: '${ApiConfig.getPdfMnreAgreement}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfMnreAgreement}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          107] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Loan Agreement',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Loan Agreement',
                                                                       pdfUrl: '${ApiConfig.getPdfLoanAgreement}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfLoanAgreement}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          108] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Schedule',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Schedule',
                                                                       pdfUrl: '${ApiConfig.getPdfSchedule}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfSchedule}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          109] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Completion Report',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Completion Report',
                                                                       pdfUrl: '${ApiConfig.getPdfCompletionReport}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfCompletionReport}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          110] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'KSEB Net Meter',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'KSEB Net Meter',
                                                                       pdfUrl: '${ApiConfig.getPdfKsebNetMeter}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfKsebNetMeter}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          111] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Vendor Agreement A3s',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Vendor Agreement A3s',
                                                                       pdfUrl: '${ApiConfig.getPdfVendorAgreement}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfVendorAgreement}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                              if (context.watch<PermissionBloc>().state.menuIsViewMap[
                                                                          112] ==
                                                                      1 &&
                                                                  sideState
                                                                          .name !=
                                                                      'Lead /')
                                                                CustomElevatedButton(
                          radius: 4,
                                                                  backgroundColor:
                                                                      AppColors
                                                                          .whiteColor,
                                                                  borderColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  textColor:
                                                                      AppColors
                                                                          .bluebutton,
                                                                  buttonText:
                                                                      'Warranty',
                                                                   onPressed:
                                                                       () async {
                                                                     PdfActionHelper.showPdfOptions(
                                                                       context: context,
                                                                       title: 'Warranty',
                                                                       pdfUrl: '${ApiConfig.getPdfWarranty}${widget.customerId}',
                                                                       onGenerate: () async {
                                                                         await GlobalLoader.showLoader(context);
                                                                         final bytes = await sl<CustomerRepository>().getAnnexurePdfBytes('${ApiConfig.getPdfWarranty}${widget.customerId}');
                                                                         GlobalLoader.stopLoader(context);
                                                                         return bytes ?? Uint8List(0);
                                                                       },
                                                                     );
                                                                   },

                                                                ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                              height: 20),
                                                          // ACTION BUTTONS (Moved here mobile)
                                                          CustomerCard(
                                                            title:
                                                                "Additional Details",
                                                            content: (context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ??
                                                                        [])
                                                                    .isNotEmpty
                                                                ? (context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ??
                                                                        [])
                                                                    .where((field) =>
                                                                        (field.customFieldName !=
                                                                                null &&
                                                                            field.customFieldName
                                                                                .toString()
                                                                                .isNotEmpty) &&
                                                                        (field.datavalue !=
                                                                                null &&
                                                                            field.datavalue
                                                                                .toString()
                                                                                .isNotEmpty))
                                                                    .map<Widget>(
                                                                        (field) =>
                                                                            DetailRow(
                                                                              label: field.customFieldName.toString().replaceAll('_', ' '),
                                                                              value: field.datavalue?.toString() ?? '',
                                                                            ))
                                                                    .toList()
                                                                : [
                                                                    if ((context.watch<LeadsBloc>().state.customFieldsByEnquiryFor ??
                                                                            [])
                                                                        .isEmpty)
                                                                      const Text(
                                                                          'No additional details available')
                                                                  ],
                                                          ),
                                                        ],
                                                      ))
                                                : Container(),
                                            // Summary Tab
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[13] ==
                                                1)
                                              const UnmigratedFeaturePage(title: 'CustomerTaskOverviewTab'),

                                            // Tasks Tab
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[13] ==
                                                1)
                                              customerDetailsState.isLoading
                                                  ? const Center(
                                                      child:
                                                          CircularProgressIndicator())
                                                  : Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        /* Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceEvenly,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            if (AppStyles
                                                                .isWebScreen(
                                                                    context))
                                                              Expanded(
                                                                child:
                                                                    TaskChipsScroller(
                                                                  chips: [
                                                                    _buildTaskChip(
                                                                        'All tasks',
                                                                        null),
                                                                    ...dropDownState
                                                                        .taskType
                                                                        .map(
                                                                            (task) {
                                                                      return Padding(
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            left:
                                                                                8.0),
                                                                        child: _buildTaskChip(
                                                                            task.taskTypeName,
                                                                            task.taskTypeId),
                                                                      );
                                                                    }).toList(),
                                                                  ],
                                                                ),
                                                              )
                                                            // Expanded(
                                                            //   child: Container(
                                                            //     height: 40,
                                                            //     margin:
                                                            //         const EdgeInsets
                                                            //             .all(4.0),
                                                            //     padding:
                                                            //         const EdgeInsets
                                                            //             .symmetric(
                                                            //             horizontal:
                                                            //                 8),
                                                            //     decoration:
                                                            //         BoxDecoration(
                                                            //       color: const Color(
                                                            //           0xFFEFF2F5),
                                                            //       borderRadius:
                                                            //           BorderRadius
                                                            //               .circular(
                                                            //                   8),
                                                            //     ),
                                                            //     child:
                                                            //         ScrollConfiguration(
                                                            //       behavior: ScrollConfiguration.of(
                                                            //               context)
                                                            //           .copyWith(
                                                            //         scrollbars:
                                                            //             true,
                                                            //         dragDevices: {
                                                            //           PointerDeviceKind
                                                            //               .touch,
                                                            //           PointerDeviceKind
                                                            //               .mouse,
                                                            //         },
                                                            //       ),
                                                            //       child:
                                                            //           SingleChildScrollView(
                                                            //         scrollDirection:
                                                            //             Axis.horizontal,
                                                            //         child: Row(
                                                            //           children: [
                                                            //             _buildTaskChip(
                                                            //                 'All tasks',
                                                            //                 null),
                                                            //             ...dropDownState
                                                            //                 .taskType
                                                            //                 .map(
                                                            //                     (task) {
                                                            //               return Padding(
                                                            //                 padding: const EdgeInsets
                                                            //                     .only(
                                                            //                     left: 8.0),
                                                            //                 child: _buildTaskChip(
                                                            //                     task.taskTypeName,
                                                            //                     task.taskTypeId),
                                                            //               );
                                                            //             }).toList(),
                                                            //           ],
                                                            //         ),
                                                            //       ),
                                                            //     ),
                                                            //   ),
                                                            // )
                                                            else
                                                              Container(
                                                                margin:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        30),
                                                              ),

                                                            // Create Task Button
                                                            if (context.watch<PermissionBloc>().state.menuIsSaveMap[
                                                                    13] ==
                                                                1)
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        8.0),
                                                                child:
                                                                    ElevatedButton
                                                                        .icon(
                                                                  onPressed:
                                                                      () {
                                                                    context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                                                    
                                                                    showDialog(
                                                                      barrierDismissible:
                                                                          false,
                                                                      context:
                                                                          context,
                                                                      builder:
                                                                          (BuildContext
                                                                              context) {
                                                                        return const UnmigratedFeaturePage(title: 'TaskCreationWidget');
                                                                      },
                                                                    );
                                                                  },
                                                                  icon: const Icon(
                                                                      Icons
                                                                          .add),
                                                                  label: const Text(
                                                                      'Create Task'),
                                                                  style: ElevatedButton
                                                                      .styleFrom(
                                                                    backgroundColor:
                                                                        AppColors
                                                                            .primaryBlue,
                                                                    foregroundColor:
                                                                        Colors
                                                                            .white,
                                                                    padding: AppStyles.isWebScreen(
                                                                            context)
                                                                        ? const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                16,
                                                                            vertical:
                                                                                12)
                                                                        : const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                16,
                                                                            vertical:
                                                                                0),
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),

                                                        */
                                                        // Filtered Task List
                                                        _buildFilteredTaskList(
                                                          onTap:
                                                              (taskMasterId) {
                                                            form.customerId = int.tryParse(widget.customerId) ?? 0;
                                                            print(
                                                                'Task ID: $taskMasterId');
                                                            context.read<CustomerDetailsBloc>().add(LoadTaskDetailsEvent(
                                                                    taskMasterId
                                                                        .toString()));
                                                            showDialog(
                                                              context: context,
                                                              builder:
                                                                  (BuildContext
                                                                      context) {
                                                                return const UnmigratedFeaturePage(title: 'TaskDetailsWidget');
                                                              },
                                                            );
                                                          },
                                                          taskTypeId:
                                                              selectedTaskTypeId,
                                                        )
                                                      ],
                                                    ),

                                            // Quotations Tab (can be customized as needed)
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[16] ==
                                                1)
                                              customerDetailsState.isLoading
                                                  ? const Center(
                                                      child:
                                                          CircularProgressIndicator())
                                                  : Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        // Display 4 Chips based on Task_Type_Id filter
                                                        // Display filtered task list
                                                        _buildFilteredQuatationList(
                                                          onTap: (quatationId) {
                                                            form.customerId = int.tryParse(widget.customerId) ?? 0;
                                                            print(
                                                                'Quotation ID: $quatationId');
                                                            context.read<CustomerDetailsBloc>().add(LoadQuotationByMasterIdEvent(
                                                                    quatationId
                                                                        .toString()));
                                                            // _scaffoldKey.currentState
                                                            //     ?.openEndDrawer();
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (BuildContext
                                                                        context) {
                                                                  return const UnmigratedFeaturePage(title: 'QuotationDetailsWidget');
                                                                },
                                                              ),
                                                            );
                                                          },
                                                          quatationId:
                                                              selectedQuotationStatusId,
                                                        )
                                                      ],
                                                    ),

                                            //Documents Tab
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[19] ==
                                                1)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(16.0),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Documents',
                                                          style: GoogleFonts
                                                              .plusJakartaSans(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: const Color(
                                                                0xFF1E293B),
                                                          ),
                                                        ),
                                                        if (context.watch<PermissionBloc>().state.menuIsSaveMap[
                                                                19] ==
                                                            1)
                                                          GestureDetector(
                                                            onTap: () {
                                                              showDialog(
                                                                barrierDismissible:
                                                                    false,
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (context) =>
                                                                        const UnmigratedFeaturePage(title: 'ImageUploadAlert'),
                                                              );
                                                            },
                                                            child: Container(
                                                              width: 44,
                                                              height: 44,
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: AppColors
                                                                    .secondaryBlue,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: AppColors
                                                                        .secondaryBlue
                                                                        .withValues(alpha: 
                                                                            0.3),
                                                                    blurRadius:
                                                                        8,
                                                                    offset: const Offset(
                                                                        0, 4),
                                                                  ),
                                                                ],
                                                              ),
                                                              child: const Icon(
                                                                Icons
                                                                    .add_rounded,
                                                                color: Colors
                                                                    .white,
                                                                size: 26,
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 16),
                                                    Expanded(
                                                      child: ListView.builder(
                                                        itemCount:
                                                            customerDetailsState
                                                                .documentList
                                                                .length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          var userData =
                                                              customerDetailsState
                                                                      .documentList[
                                                                  index];
                                                          userData.userName;
                                                          List<ImageDetail>
                                                              images = userData
                                                                  .imageDetails;

                                                          return Padding(
                                                            padding: const EdgeInsets.only(bottom: 24.0),
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                // Header: Uploaded By
                                                                Row(
                                                                  children: [
                                                                    CircleAvatar(
                                                                      radius: 14,
                                                                      backgroundColor: getAvatarColor(userData.userName),
                                                                      child: Text(
                                                                        userData.userName.isNotEmpty ? userData.userName[0].toUpperCase() : 'U',
                                                                        style: const TextStyle(fontSize: 12, color: AppColors.surfaceLight, fontWeight: FontWeight.bold),
                                                                      ),
                                                                    ),
                                                                    const SizedBox(width: 8),
                                                                    Text(
                                                                      'Uploaded By ',
                                                                      style: TextStyle(
                                                                          fontWeight: FontWeight.w500,
                                                                          fontSize: 14,
                                                                          color: AppColors.textGrey4),
                                                                    ),
                                                                    Text(
                                                                      userData.userName,
                                                                      style: const TextStyle(
                                                                        fontWeight: FontWeight.bold,
                                                                        fontSize: 14,
                                                                        color: AppColors.ink,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                const SizedBox(height: 12),
                                                                // Images List
                                                                Builder(
                                                                  builder: (context) {
                                                                    final isWeb = AppStyles.isWebScreen(context);
                                                                    final imageSize = isWeb ? 140.0 : 100.0;
                                                                    
                                                                    final imageWidgets = images.asMap().entries.map((entry) {
                                                                      final index = entry.key;
                                                                      final image = entry.value;
                                                                      return SizedBox(
                                                                        width: imageSize,
                                                                        child: Column(
                                                                          children: [
                                                                            Stack(
                                                                              children: [
                                                                                Center(
                                                                                  child: InkWell(
                                                                                    onTap: () {
                                                                                      int currentIndex = index;
                                                                                      _showFullScreenImage(context, currentIndex, images, true);
                                                                                    },
                                                                                    child: ClipRRect(
                                                                                      borderRadius: BorderRadius.circular(4),
                                                                                      child: Image.network(
                                                                                        image.filePath,
                                                                                        width: imageSize,
                                                                                        height: imageSize,
                                                                                        fit: BoxFit.cover,
                                                                                        loadingBuilder: (context, child, loadingProgress) {
                                                                                          if (loadingProgress == null) return child;
                                                                                          return SizedBox(
                                                                                            height: imageSize,
                                                                                            width: imageSize,
                                                                                            child: Center(
                                                                                              child: CircularProgressIndicator(
                                                                                                value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1) : null,
                                                                                              ),
                                                                                            ),
                                                                                          );
                                                                                        },
                                                                                        errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                                                                                          return GestureDetector(
                                                                                            onTap: () async {
                                                                                              final Uri url = Uri.parse(image.filePath);
                                                                                              try {
                                                                                                await launchUrl(url, mode: LaunchMode.externalApplication);
                                                                                              } catch (e) {
                                                                                                print('Could not launch $url: $e');
                                                                                              }
                                                                                            },
                                                                                            child: Container(
                                                                                              color: AppColors.surfaceSubtle,
                                                                                              width: imageSize,
                                                                                              height: imageSize,
                                                                                              child: const Column(
                                                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                                                children: [
                                                                                                  Icon(Icons.picture_as_pdf, color: AppColors.error, size: 40),
                                                                                                  SizedBox(height: 2),
                                                                                                  Text('Open PDF', style: TextStyle(color: AppColors.navy, decoration: TextDecoration.underline, fontSize: 10)),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                Positioned(
                                                                                  top: 5,
                                                                                  right: 5,
                                                                                  child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    children: [
                                                                                      GestureDetector(
                                                                                        onTap: () async {
                                                                                          try {
                                                                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloading file...')));
                                                                                            final downloadedPath = await FileDownloader.download(image.filePath);
                                                                                            if (context.mounted) {
                                                                                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Downloaded to $downloadedPath')));
                                                                                            }
                                                                                          } catch (e) {
                                                                                            if (context.mounted) {
                                                                                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to download file')));
                                                                                            }
                                                                                          }
                                                                                        },
                                                                                        child: const CircleAvatar(
                                                                                          radius: 4,
                                                                                          backgroundColor: AppColors.primaryBlue,
                                                                                          child: Icon(Icons.download, size: 14, color: AppColors.surfaceLight),
                                                                                        ),
                                                                                      ),
                                                                                      if (context.watch<PermissionBloc>().state.menuIsDeleteMap[19] == 1) ...[
                                                                                        const SizedBox(width: 4),
                                                                                        GestureDetector(
                                                                                          onTap: () {
                                                                                            showConfirmationDialog(
                                                                                              isLoading: customerDetailsState.isActionLoading,
                                                                                              context: context,
                                                                                              title: 'Confirm Deletion',
                                                                                              content: 'Are you sure you want to delete this file?',
                                                                                              onCancel: () { Navigator.of(context).pop(); },
                                                                                              onConfirm: () {
                                                                                                context.read<CustomerDetailsBloc>().add(DeleteCustomerDocumentEvent(image.imageId.toString(), widget.customerId));
                                                                                                Navigator.of(context).pop();
                                                                                              },
                                                                                              confirmButtonText: 'Delete',
                                                                                            );
                                                                                          },
                                                                                          child: const CircleAvatar(
                                                                                            radius: 4,
                                                                                            backgroundColor: AppColors.greyMid,
                                                                                            child: Icon(Icons.delete, size: 14, color: AppColors.surfaceLight),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                            const SizedBox(height: 6),
                                                                            Text(
                                                                              image.documentTypeName,
                                                                              style: TextStyle(fontSize: 12, color: AppColors.textBlack),
                                                                              textAlign: TextAlign.center,
                                                                              maxLines: 2,
                                                                              overflow: TextOverflow.ellipsis,
                                                                            ),
                                                                            Text(
                                                                              DateFormat('dd/MM/yyyy h:mm a').format(DateTime.parse(image.entryDate)),
                                                                              style: TextStyle(fontSize: 10, color: AppColors.textGrey4),
                                                                              textAlign: TextAlign.center,
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      );
                                                                    }).toList();

                                                                    return MouseRegion(
                                                                      cursor: SystemMouseCursors.click,
                                                                      child: isWeb
                                                                          ? SizedBox(
                                                                              width: double.infinity,
                                                                              child: Wrap(
                                                                                spacing: 16,
                                                                                runSpacing: 16,
                                                                                children: imageWidgets,
                                                                              ),
                                                                            )
                                                                          : SizedBox(
                                                                              height: 160,
                                                                              child: Scrollbar(
                                                                                controller: _imageScrollController,
                                                                                thumbVisibility: true,
                                                                                child: ListView.separated(
                                                                                  controller: _imageScrollController,
                                                                                  scrollDirection: Axis.horizontal,
                                                                                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                                                                                  physics: const ClampingScrollPhysics(),
                                                                                  itemCount: imageWidgets.length,
                                                                                  itemBuilder: (context, index) => imageWidgets[index],
                                                                                ),
                                                                              ),
                                                                            ),
                                                                    );
                                                                  }
                                                                )
                                                              ],
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            //Forms
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[85] ==
                                                1)
                                              const UnmigratedFeaturePage(title: 'FormsTabWidget'),

                                            // Complaints Tab (can be customized as needed)
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[14] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                customerDetailsState
                                                        .isLoading
                                                    ? const Center(
                                                        child:
                                                            CircularProgressIndicator())
                                                    : Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          // Display 4 Chips based on Task_Type_Id filter
                                                          // Display filtered task list
                                                          _buildFilteredServiceList(
                                                            onTap: (serviceId) {
                                                              form
                                                                  .customerId = int.tryParse(widget.customerId) ?? 0;
                                                              print(
                                                                  'Service ID: $serviceId');
                                                              context.read<CustomerDetailsBloc>().add(LoadServiceDetailsEvent(
                                                                      serviceId
                                                                          .toString()));
                                                              // _scaffoldKey.currentState
                                                              //     ?.openEndDrawer();
                                                              showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (BuildContext
                                                                        context) {
                                                                  return const UnmigratedFeaturePage(title: 'ServiceDetailsWidget');
                                                                },
                                                              );
                                                            },
                                                            serviceId:
                                                                selectedServiceStatusId,
                                                          )
                                                        ],
                                                      ),

                                            // Periodic Service Tab (can be customized as needed)
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[15] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                customerDetailsState
                                                        .isLoading
                                                    ? const Center(
                                                        child:
                                                            CircularProgressIndicator())
                                                    : Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              AppStyles.isWebScreen(
                                                                      context)
                                                                  ? Container(
                                                                      margin: const EdgeInsets
                                                                          .all(
                                                                          8.0),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: const Color(
                                                                            0xFFEFF2F5),
                                                                        borderRadius:
                                                                            BorderRadius.circular(4),
                                                                      ),
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .all(
                                                                            4.0),
                                                                        child:
                                                                            Wrap(
                                                                          spacing:
                                                                              8.0, // Space between chips
                                                                          runSpacing:
                                                                              4.0, // Space between rows
                                                                          children: [
// _buildAMCChip('All Periodic Service',
//     null), // All tasks (no filter)
// Wrap(
//   spacing: 8.0, // Space between chips
//   runSpacing: 4.0,
//   children: dropDownState.amcStatus.map((task) {
//     return _buildAMCChip(task.amcStatusName, task.amcStatusId);
//   }).toList(),
// ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : Container(
                                                                      margin: const EdgeInsets
                                                                          .all(
                                                                          30),
                                                                    ),
                                                            ],
                                                          ),
                                                          // const SizedBox(
                                                          //   height: 16,
                                                          // ),
                                                          _buildAmcTaskWidget(
                                                            onTap: (taskId,
                                                                productName,
                                                                service,
                                                                entryDate,
                                                                amount,
                                                                description,
                                                                amcStatus,
                                                                customerName,
                                                                amcId,
                                                                fromDate,
                                                                toDate,
                                                                amc) {
                                                              form
                                                                  .customerId = int.tryParse(widget.customerId) ?? 0;
                                                              print(
                                                                  'Task ID: $taskId');

                                                              showDialog(
                                                                context:
                                                                    context,
                                                                builder:
                                                                    (BuildContext
                                                                        context) {
                                                                  return const UnmigratedFeaturePage(title: 'AmcWidget');
                                                                },
                                                              );
                                                            },
                                                            amcId:
                                                                selectedAmcStatusId,
                                                          )
                                                        ],
                                                      ),

                                            // Follow-Up Details Tab
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[100] ==
                                                1)
                                              const UnmigratedFeaturePage(title: 'FollowUpTabWidget'),

                                            //Reciepts Tab
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[18] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                const UnmigratedFeaturePage(title: 'ReceiptScreen'),

                                            //Expense Tab
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[48] ==
                                                1)
                                              const UnmigratedFeaturePage(title: 'ExpenseScreen'),

                                            //CheckList Management
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[37] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                const UnmigratedFeaturePage(title: 'CheckListManagementWidget'),

                                            //Payment Schedule
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[70] ==
                                                1)
                                              const UnmigratedFeaturePage(title: 'PaymentScheduleTabWidget'),
                                            // Payment Tab (New)
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[81] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                const UnmigratedFeaturePage(title: 'PaymentTabWidget'),

                                            //Refund Form
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[71] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                const UnmigratedFeaturePage(title: 'RefundFormPage'),

                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[21] ==
                                                1)
                                              const UnmigratedFeaturePage(title: 'InvoiceTabPage'),

                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[78] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                const UnmigratedFeaturePage(title: 'StockUsePage'),
                                            if (context.watch<PermissionBloc>().state.menuIsViewMap[79] ==
                                                1)
                                              if (sideState.name != 'Lead /')
                                                const UnmigratedFeaturePage(title: 'StockReturnPage'),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildFilteredServiceList(
      {int? serviceId, void Function(int)? onTap}) {
    final customerDetailsState =
        context.watch<CustomerDetailsBloc>().state;
    var filteredService = serviceId == null
        ? customerDetailsState.serviceList
        : customerDetailsState.serviceList
            .where((task) => task.serviceStatusId == serviceId)
            .toList();

    return filteredService.isEmpty
        ? const Center(child: Text("No Complaints available."))
        : Expanded(
            child: ListView.builder(
              itemCount: filteredService.length,
              itemBuilder: (context, taskIndex) {
                var task = filteredService[taskIndex];
                return GestureDetector(
                  onTap: () {
                    if (onTap != null) {
                      onTap(task.serviceId);
                      
                      _taskDescriptionController.text =
                          task.description.toString();
                      
                      
                    }
                  },
                  child: const UnmigratedFeaturePage(title: 'ServiceCard'),
                );
              },
            ),
          );
  }

  //amc
  // Widget _buildAMCChip(String label, int? taskTypeId) {
  //   return FilterChip(
  //     label: Text(
  //       label,
  //       style: TextStyle(
  //         fontWeight: FontWeight.bold, // Make text bold
  //         fontSize: 14,
  //         color: selectedAmcStatusId == taskTypeId
  //             ? AppColors.primaryBlue
  //             : AppColors.navy,
  //       ),
  //     ),
  //     selected: selectedAmcStatusId == taskTypeId,
  //     onSelected: (bool selected) {
  //       setState(() {
  //         selectedAmcStatusId =
  //             selected ? taskTypeId : null; // Update the selectedTaskTypeId
  //       });
  //     },
  //     backgroundColor:
  //         AppColors.surfaceLight, // Color when the chip is selected
  //     selectedColor: AppColors.surfaceLight, // Color when the chip is unselected
  //     showCheckmark: false, // Removes the tick mark
  //     shape: RoundedRectangleBorder(
  //       // Removes the border by making it flat
  //       borderRadius: BorderRadius.circular(4),
  //     ),
  //     side: BorderSide.none, // Ensures no border is displayed
  //     elevation: 0, // Removes the elevation
  //   );
  // }

  Widget _buildAmcTaskWidget(
      {int? amcId,
      void Function(
        int taskId,
        String productName,
        String service,
        String entryDate,
        String amount,
        String description,
        String amcStatus,
        String customerName,
        String amcId,
        String fromDate,
        String toDate,
        AmcReportModeld amc,
      )? onTap}) {
    final customerDetailsState =
        context.watch<CustomerDetailsBloc>().state;
    final settingsprovider = context.watch<SettingsBloc>().state;
    var filteredAmcList = amcId == null
        ? customerDetailsState.amcList
        : customerDetailsState.amcList
            .where((task) => task.amcStatusId == amcId)
            .toList();

    const borderColor = AppColors.silver;

    return filteredAmcList.isEmpty
        ? const CommonEmptyState(message: 'No Periodic Service found.')
        : Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: borderColor),
                  left: BorderSide(color: borderColor),
                ),
              ),
              child: Column(
                children: [
                  // Header
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeaderCell('#', width: 50.0),
                        _buildHeaderCell('Service Name', flex: 2),
                        _buildHeaderCell('Product Name', flex: 2),
                        _buildHeaderCell('Category', flex: 2),
                        _buildHeaderCell('Amount', flex: 2),
                        _buildHeaderCell('To Date', flex: 2),
                        _buildHeaderCell('Options', flex: 2),
                      ],
                    ),
                  ),
                  // List
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredAmcList.length,
                      itemBuilder: (context, index) {
                        var amc = filteredAmcList[index];
                        return GestureDetector(
                          onTap: () {
                            if (onTap != null) {
                              onTap(
                                  amc.amcId,
                                  amc.productName,
                                  amc.serviceName,
                                  amc.date.toString(),
                                  amc.amount,
                                  amc.description,
                                  amc.amcStatusName,
                                  amc.customerName,
                                  amc.amcId.toString(),
                                  DateFormat('dd-MM-yyyy').format(
                                      DateTime.parse(amc.fromDate.toString())),
                                  DateFormat('dd-MM-yyyy').format(
                                      DateTime.parse(amc.toDate.toString())),
                                  amc);
                            }
                          },
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildDataCell((index + 1).toString(),
                                    width: 50.0),
                                _buildDataCell(amc.serviceName,
                                    flex: 2, isBold: true),
                                _buildDataCell(amc.productName, flex: 2),
                                _buildDataCell(
                                    amc.categoryName.isNotEmpty
                                        ? amc.categoryName
                                        : 'AMC',
                                    flex: 2),
                                _buildDataCell("₹${double.parse(amc.amount)}",
                                    flex: 2),
                                _buildDataCell(
                                    DateFormat('dd MMM yyyy')
                                        .format(DateTime.parse(amc.toDate)),
                                    flex: 2),
                                _buildWidgetCell(
                                  flex: 2,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (context.watch<PermissionBloc>().state.menuIsEditMap[15] ==
                                          1)
                                        IconButton(
                                          tooltip: 'Edit',
                                          icon: const Icon(Icons.edit,
                                              size: 20, color: AppColors.navy),
                                          onPressed: () {
                                            context.read<CustomerDetailsBloc>().add(SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
                                            

                                            showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (BuildContext context) {
                                                return const UnmigratedFeaturePage(title: 'AmcCreationWidget');
                                              },
                                            );
                                          },
                                        ),
                                      if (context.watch<PermissionBloc>().state.menuIsDeleteMap[15] ==
                                          1)
                                        IconButton(
                                          tooltip: 'Delete',
                                          icon: const Icon(Icons.delete,
                                              size: 20, color: AppColors.error),
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return ConfirmationDialog(
                                                  title:
                                                      'Delete Periodic Service',
                                                  content:
                                                      'Are you sure you want to delete this service?',
                                                  onCancel: () =>
                                                      Navigator.of(context)
                                                          .pop(),
                                                  onConfirm: () {
                                                    Navigator.of(context).pop();
                                                    context.read<CustomerDetailsBloc>().add(DeleteCustomerAmcEvent(amc.amcId.toString(), widget.customerId));
                                                  },
                                                );
                                              },
                                            );
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
  }

// Method to build filtered task list based on task type ID
  Widget _buildFilteredTaskList({int? taskTypeId, void Function(int)? onTap}) {
    final customerDetailsState =
        context.watch<CustomerDetailsBloc>().state;
    final settingsprovider = context.watch<SettingsBloc>().state;
    var filteredTasks = taskTypeId == null
        ? customerDetailsState.taskList
        : customerDetailsState.taskList
            .where((task) => task.taskTypeId == taskTypeId)
            .toList();

    const borderColor = AppColors.silver;

    return filteredTasks.isEmpty
        ? const Center(child: Text("No tasks available."))
        : !AppStyles.isWebScreen(context)
            ? Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredTasks.length,
                  itemBuilder: (context, index) {
                    var task = filteredTasks[index];
                    return const UnmigratedFeaturePage(title: 'TaskCard');
                  },
                ),
              )
            : Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: borderColor),
                      left: BorderSide(color: borderColor),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeaderCell('#', width: 50.0),
                            _buildHeaderCell('Tasks', flex: 2),
                            _buildHeaderCell('Action Required', flex: 3),
                            _buildHeaderCell('Schedule', flex: 2),
                            _buildHeaderCell('Created Date', flex: 2),
                            _buildHeaderCell('Status', flex: 1),
                            _buildHeaderCell('Options', flex: 1),
                          ],
                        ),
                      ),
                      // List
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            var task = filteredTasks[index];
                            return GestureDetector(
                              onTap: () {
                                if (onTap != null) {
                                  onTap(task.taskMasterId);
                                  
                                  _taskDescriptionController
                                      .text = task.description.toString();
                                  _taskChoosedateController
                                      .text = task.taskDate.toString() !=
                                              'null' &&
                                          task.taskDate.toString().isNotEmpty
                                      ? DateFormat('dd MMM yyyy').format(
                                          DateTime.parse(
                                              task.taskDate.toString()))
                                      : '';
                                  _taskChoosetimeController
                                      .text = task.taskTime.toString();
                                }
                              },
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildDataCell((index + 1).toString(),
                                        width: 50.0),
                                    _buildDataCell(task.taskTypeName,
                                        flex: 2, isBold: true),
                                    _buildWidgetCell(
                                      flex: 3,
                                      child: Builder(builder: (context) {
                                        String assignedTo = task.toUsername;

                                        if (assignedTo.isEmpty ||
                                            assignedTo == 'null') {
                                          // First try to look up by ID from DropDownProvider
                                          final dropDownState =
                                              context.read<DropDownBloc>().state;
                                          if (task.toUserId > 0 &&
                                              dropDownState.searchUserDetails
                                                  .isNotEmpty) {
                                            final user = dropDownState
                                                .searchUserDetails
                                                .firstWhere(
                                              (u) =>
                                                  u.userDetailsId ==
                                                  task.toUserId, // Assuming userDetailsId is int
                                              orElse: () => dropDownState
                                                  .searchUserDetails.first,
                                            );
                                            // check if we actually found a match or just the first one (dummy)
                                            if (user.userDetailsId ==
                                                task.toUserId) {
                                              assignedTo =
                                                  user.userDetailsName ?? '';
                                            }
                                          }

                                          // If still empty, check taskUser list
                                          if ((assignedTo.isEmpty ||
                                                  assignedTo == 'null') &&
                                              task.taskUser.isNotEmpty) {
                                            assignedTo = task.taskUser
                                                .map((e) => e.toUsername)
                                                .join(', ');
                                          }
                                        }
                                        return Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 4,
                                              backgroundColor: getAvatarColor(
                                                  assignedTo.isNotEmpty
                                                      ? assignedTo
                                                      : 'A'),
                                              child: Text(
                                                (assignedTo.isNotEmpty
                                                        ? assignedTo
                                                        : 'A')[0]
                                                    .toUpperCase(),
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    color: AppColors.surfaceLight),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: Text(assignedTo,
                                                    overflow:
                                                        TextOverflow.ellipsis)),
                                          ],
                                        );
                                      }),
                                    ),
                                    _buildDataCell(
                                        task.taskDate.toString() != 'null'
                                            ? DateFormat('dd MMM yyyy')
                                                .format(task.taskDate)
                                            : '',
                                        flex: 2),
                                    _buildDataCell(
                                        task.entryDate != null
                                            ? DateFormat('dd MMM yyyy')
                                                .format(task.entryDate!)
                                            : '',
                                        flex: 2),
                                    _buildWidgetCell(
                                      flex: 1,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: StatusUtils.getTaskColor(
                                                task.taskStatusId),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            task.taskStatusName,
                                            style: TextStyle(
                                              color:
                                                  StatusUtils.getTaskTextColor(
                                                      task.taskStatusId),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    _buildWidgetCell(
                                      flex: 1,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (context.watch<PermissionBloc>().state.menuIsEditMap[13] ==
                                              1)
                                            IconButton(
                                              icon: const Icon(Icons.edit,
                                                  size: 20, color: AppColors.navy),
                                              onPressed: () {
                                                if (onTap != null) {
                                                  // onTap(task.taskMasterId); // Removed to prevent navigation
                                                  
                                                  _taskDescriptionController
                                                          .text =
                                                      task.description
                                                          .toString();
                                                  _taskChoosedateController
                                                      .text = task.taskDate
                                                                  .toString() !=
                                                              'null' &&
                                                          task.taskDate
                                                              .toString()
                                                              .isNotEmpty
                                                      ? DateFormat(
                                                              'dd MMM yyyy')
                                                          .format(DateTime
                                                              .parse(task
                                                                  .taskDate
                                                                  .toString()))
                                                      : '';
                                                  _taskChoosetimeController
                                                          .text =
                                                      task.taskTime.toString();
                                                  

                                                  // Open TaskCreationWidget in edit mode
                                                  showDialog(
                                                    barrierDismissible: false,
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return const UnmigratedFeaturePage(title: 'TaskCreationWidget');
                                                    },
                                                  );
                                                }
                                              },
                                            ),
                                          if (context.watch<PermissionBloc>().state.menuIsDeleteMap[13] ==
                                              1)
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  size: 20, color: AppColors.error),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder:
                                                      (BuildContext context) {
                                                    return ConfirmationDialog(
                                                      title: 'Delete Task',
                                                      content:
                                                          'Are you sure you want to delete this task?',
                                                      onCancel: () =>
                                                          Navigator.of(context)
                                                              .pop(),
                                                      onConfirm: () {
                                                        Navigator.of(context)
                                                            .pop();
                                                        context.read<CustomerDetailsBloc>().add(DeleteCustomerTaskEvent(widget
                                                                    .customerId, task.taskId
                                                                    .toString()));
                                                      },
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
  }

  Widget _buildHeaderCell(String text,
      {int flex = 1, bool isAction = false, double? width}) {
    const borderColor = AppColors.silver;
    Widget child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          right: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: isAction
          ? const Center(child: Icon(Icons.add, color: AppColors.greyMid, size: 20))
          : Text(
              text,
              style: const TextStyle(
                color: AppColors.greyMid,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(
      flex: flex,
      child: child,
    );
  }

  Widget _buildDataCell(String text,
      {int flex = 1, bool isBold = false, double? width}) {
    const borderColor = AppColors.silver;
    Widget child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          right: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            fontSize: 12,
            color: AppColors.textBlack,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(
      flex: flex,
      child: child,
    );
  }

  Widget _buildWidgetCell({required Widget child, int flex = 1}) {
    const borderColor = AppColors.silver;
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          border: Border(
            right: BorderSide(color: borderColor),
            bottom: BorderSide(color: borderColor),
          ),
        ),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
  }

  Widget _buildFilteredQuatationList(
      {int? quatationId, void Function(int)? onTap}) {
    final customerDetailsState =
        context.watch<CustomerDetailsBloc>().state;
    final settingsprovider = context.watch<SettingsBloc>().state;

    var filteredQuotations = quatationId == null
        ? customerDetailsState.quotationList
        : customerDetailsState.quotationList
            .where((task) => task.quotationStatusId == quatationId)
            .toList();

    const borderColor = AppColors.silver;

    return filteredQuotations.isEmpty
        ? const Center(child: Text("No Quotations available."))
        : !AppStyles.isWebScreen(context)
            ? Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredQuotations.length,
                  itemBuilder: (context, index) {
                    var task = filteredQuotations[index];
                    return const UnmigratedFeaturePage(title: 'QuotationCard');
                  },
                ),
              )
            : Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: filteredQuotations.map((task) {
                        return SizedBox(
                          width: 350,
                          child: const UnmigratedFeaturePage(title: 'QuotationCard'),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              );
  }

  Future<void> _handleEditQuotation(
      String taskId, CustomerDetailsState customerDetailsState) async {
    context.read<CustomerDetailsBloc>().add(LoadQuotationByMasterIdEvent(taskId));
    context.read<CustomerDetailsBloc>().add(
        SetCustomerDetailsIdEvent(int.tryParse(widget.customerId) ?? 0));
  }

  Future<void> _openMaps(String location) async {
    print('DEBUG: _openMaps called with: "$location"');

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No location available')),
      );
      return;
    }

    String cleanLocation = location.trim();

    // Check if location is already a URL
    if (cleanLocation.startsWith('http://') ||
        cleanLocation.startsWith('https://')) {
      print('DEBUG: Location is already a URL');
      try {
        await launchUrl(Uri.parse(cleanLocation),
            mode: LaunchMode.externalApplication);
        return;
      } catch (e) {
        print('DEBUG: Error launching existing URL: $e');
        // If the existing URL fails, try to extract coordinates
        RegExp coordRegex = RegExp(r'q=(-?\d+\.?\d*),(-?\d+\.?\d*)');
        Match? match = coordRegex.firstMatch(cleanLocation);
        if (match != null) {
          String coords = '${match.group(1)},${match.group(2)}';
          String newUrl = 'https://www.google.com/maps/search/$coords';
          print('DEBUG: Trying extracted coordinates URL: $newUrl');
          await launchUrl(Uri.parse(newUrl),
              mode: LaunchMode.externalApplication);
          return;
        }
      }
    }

    // Check if location contains coordinates
    bool isCoordinates =
        RegExp(r'^-?\d+\.?\d*\s*,\s*-?\d+\.?\d*$').hasMatch(cleanLocation);
    print('DEBUG: Is coordinates: $isCoordinates');

    String webUrl;

    if (isCoordinates) {
      webUrl = 'https://www.google.com/maps/search/$cleanLocation';
    } else {
      final encodedLocation = Uri.encodeComponent(cleanLocation);
      webUrl = 'https://www.google.com/maps/search/$encodedLocation';
    }

    print('DEBUG: Final URL: $webUrl');

    try {
      await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
    } catch (e) {
      print('DEBUG: Error launching URL: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open maps: $e')),
      );
    }
  }

  void editProfile(BuildContext context) {
    final customerDetailsState =
        context.read<CustomerDetailsBloc>().state;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Edit Profile'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width / 3,
            child: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _nameController,
                        hintText: 'Name*',
                        labelText: '',
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _phoneController,
                        hintText: 'Phone*',
                        labelText: '',
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _emailController,
                        hintText: 'Email',
                        labelText: '',
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    const Spacer()
                  ],
                ),
                const SizedBox(
                  height: 30,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _addressController,
                        hintText: 'Address',
                        labelText: '',
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _cityController,
                        hintText: 'City',
                        labelText: '',
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _districtController,
                        hintText: 'District',
                        labelText: '',
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _stateController,
                        hintText: 'State',
                        labelText: '',
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _pincodeController,
                        hintText: 'Pincode',
                        labelText: '',
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    const Spacer()
                  ],
                ),
                const SizedBox(
                  height: 30,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        height: 54,
                        controller: _maplinkController,
                        hintText: 'Location',
                        labelText: '',
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty &&
                    _phoneController.text.isNotEmpty) {
                  Navigator.of(context).pop();
                } else {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text(
                          'Cannot save',
                          style: TextStyle(
                            color: AppColors.appViolet,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: const Text(
                          'Missing Details',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 16,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              'OK',
                              style: TextStyle(
                                color: AppColors.appViolet,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                }
              },
              child: const Text(
                'Confirm',
                style:
                    TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showFullScreenImage(BuildContext context, int initialIndex,
      List<dynamic> items, bool baseImgUrl) {
    showDialog(
      context: context,
      builder: (context) {
        // Create a PageController to control the PageView
        PageController pageController =
            PageController(initialPage: initialIndex);

        return Dialog(
          backgroundColor: AppColors.ink,
          child: FocusScope(
            autofocus: true, // Enable focus for keyboard events
            child: KeyboardListener(
              autofocus: true, // Automatically focus on the listener
              focusNode: FocusNode(), // Focus node to capture keyboard events
              onKeyEvent: (KeyEvent event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    // Navigate to the previous image
                    if (pageController.page! > 0) {
                      pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  } else if (event.logicalKey ==
                      LogicalKeyboardKey.arrowRight) {
                    // Navigate to the next image
                    if (pageController.page! < items.length - 1) {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  } else if (event.logicalKey == LogicalKeyboardKey.escape) {
                    // Close the dialog on 'Escape' key
                    Navigator.of(context).pop();
                  }
                }
              },
              child: Stack(
                children: [
                  // PageView.builder to swipe through images
                  PageView.builder(
                    itemCount: items.length, // Total number of images
                    controller:
                        pageController, // Set the controller for the PageView
                    itemBuilder: (context, index) {
                      String imagePath = items[index].filePath;
                      return Center(
                        child: Image.network(
                          baseImgUrl
                              ? imagePath
                              : ApiConfig.imgBaseUrl + imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (BuildContext context, Object error,
                              StackTrace? stackTrace) {
                            // Return a placeholder or error image in case of an error
                            return Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: AppColors.greyMid.withValues(alpha: 0.2)),
                              child: const Icon(
                                Icons.hide_image_outlined,
                                size: 50,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  // Positioned 'Previous' button on the left
                  Positioned(
                    top: 0,
                    left: 20,
                    bottom: 0,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.surfaceLight),
                      onPressed: () {
                        // Go to previous image
                        if (pageController.page! > 0) {
                          pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                    ),
                  ),

                  // Positioned 'Next' button on the right
                  Positioned(
                    top: 0,
                    right: 20,
                    bottom: 0,
                    child: IconButton(
                      icon:
                          const Icon(Icons.arrow_forward, color: AppColors.surfaceLight),
                      onPressed: () {
                        // Go to next image
                        if (pageController.page! < items.length - 1) {
                          pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                    ),
                  ),

                  // Close button
                  // Download button
                  Positioned(
                    top: 20,
                    right: 70,
                    child: IconButton(
                      icon: const Icon(Icons.share, color: AppColors.surfaceLight),
                      onPressed: () {
                        int currentIndex = pageController.hasClients &&
                                pageController.page != null
                            ? pageController.page!.round()
                            : initialIndex;
                        String path = items[currentIndex].filePath;
                        String imageUrl =
                            baseImgUrl ? path : ApiConfig.imgBaseUrl + path;

                        showDialog(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              title: const Text('Share'),
                              content: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.chat,
                                      color: AppColors.success,
                                    ),
                                    onPressed: () async {
                                      Navigator.of(dialogContext).pop();
                                      try {
                                        final launched =
                                            await FileShare.shareToWhatsApp(
                                          imageUrl,
                                          caption: 'Sharing image',
                                        );
                                        if (!launched) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Could not open WhatsApp.')));
                                        }
                                      } catch (e) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(SnackBar(
                                                content: Text(
                                                    'Could not share image: $e')));
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 16),
                                  IconButton(
                                    icon: const Icon(Icons.email),
                                    onPressed: () async {
                                      Navigator.of(dialogContext).pop();
                                      try {
                                        final launched =
                                            await FileShare.shareViaEmail(
                                          imageUrl,
                                          subject: 'Sharing image',
                                          body: 'Sharing image',
                                        );
                                        if (!launched) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'Could not open mail client.')));
                                        }
                                      } catch (e) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(SnackBar(
                                                content: Text(
                                                    'Could not share via mail: $e')));
                                      }
                                    },
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(),
                                  child: const Text('Cancel'),
                                )
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // Close button
                  Positioned(
                    top: 20,
                    right: 20,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.surfaceLight),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

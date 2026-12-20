import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xeno_crm_flutter/application/core/audio_file_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/add_follow_up_dialog.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/new_drawer_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/custom_filter_button.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_multi_level_dropdown.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/table_cell.dart';

class CustomerPage extends ConsumerStatefulWidget {
  const CustomerPage({super.key});
  static _CustomerPageState? _currentState;

  static void callFunction(int customerId) {
    _currentState?.onItemClick(customerId);
  }

  @override
  ConsumerState<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends ConsumerState<CustomerPage> {
  ScrollController scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNodeWeb = FocusNode();
  final FocusNode searchFocusNodeMobile = FocusNode();
  Timer? _debounce;

  int userId = 0;
  String userName = '';
  String userType = '';

  @override
  void initState() {
    super.initState();
    CustomerPage._currentState = this;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final customerProvider =
          context.read<CustomerBloc>().state;
      final permState =
          context.read<SettingsBloc>().state;
      SharedPreferences preferences = await SharedPreferences.getInstance();
      userId = int.tryParse(preferences.getString('userId') ?? "0") ?? 0;
      userName = preferences.getString('userName') ?? "";
      userType = preferences.getString('userType') ?? "";

      context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: '', fromDate: '', toDate: ''));
      context.read<SettingsBloc>().add(const LoadBranchesSettingsEvent());
      context.read<SettingsBloc>().add(const LoadDepartmentsSettingsEvent());

      context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
      final provider = context.read<DropDownBloc>().state;
      // Load all statuses by default (no ViewIn_Id) so the dropdown shows everything.
      // context.read<DropDownBloc>().add(const LoadFollowUpStatusEvent("0"));
      context.read<DropDownBloc>().add(const LoadUserDetailsEvent());
      context.read<DropDownBloc>().add(const LoadFollowUpStatusCustomerEvent());
      context.read<DropDownBloc>().add(const LoadEnquirySourcesEvent());
      context.read<DropDownBloc>().add(const LoadEnquiryForEvent());
      context.read<DropDownBloc>().add(const LoadTaskTypesEvent());

      //search
      // searchController.addListener(() {
      //   context.read<CustomerBloc>().add(SelectCustomerDateFilterOptionEvent(null));
      //   context.read<CustomerBloc>().add(const ClearCustomerFiltersEvent());
      //   String query = searchController.text;
      //   print(query);
      //   customerState.getSearchCustomers(query, '', '', '', context);
      // });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final customerState = context.read<CustomerBloc>().state;
      final customerProvider =
          context.read<CustomerBloc>().state;
      context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: query, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
      context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void onItemClick(dynamic customerId) {
    if (AppStyles.isWebScreen(context)) {
      ref.read(sidebarProvider.notifier).replaceWidgetCustomer(false, customerId.toString());
    } else {
      context.push('/customerDetails/$customerId/true');
    }
  }

  Future<void> loadExistingAudioFiles(List<AudioFileLead> audioFiless) async {
    final audioProvider =
        context.read<AudioFileBloc>();

    // Clear any existing files first
    audioProvider.clearAudios();

    // Filter and load only audio files
    final audioFiles =
        audioFiless.where((file) => file.fileType == 'audio').toList();

    for (var audioFile in audioFiles) {
      try {
        // Create an AudioFile object with the remote URL
        final newAudioFile = AudioFile(
          data: Uint8List(0), // We'll use blobUrl for remote files
          name: audioFile.fileName ?? 'audio_file',
          extension: audioFile.filePath!.split('.').last.toLowerCase(),
          existingPath: audioFile.filePath, // Store the full URL
        );

        // For remote files, we'll use the URL directly for playback
        newAudioFile.blobUrl = audioFile.filePath;

        // Add to provider
        audioProvider.addExistingAudioFile(newAudioFile);

        print('Added existing audio file: ${audioFile.fileName}');
      } catch (e) {
        print('Error loading existing audio file: $e');
        // You might want to show a snackbar or toast here
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading audio: ${audioFile.fileName}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerState = context.watch<CustomerBloc>().state;
    final dropDownState = context.watch<DropDownBloc>().state;
    final settingsState = context.watch<SettingsBloc>().state;
    final permState = context.watch<PermissionBloc>().state;

    // Calculate dynamic heights for table
    final screenHeight = MediaQuery.of(context).size.height;
    const headerHeight = 60.0;
    const searchBarHeight = 70.0;
    const paginationHeight = 60.0;
    const tableHeaderHeight = 40.0;

    final availableHeight = screenHeight -
        headerHeight -
        searchBarHeight -
        paginationHeight -
        tableHeaderHeight -
        40;
    final double rowHeight = AppStyles.isWebScreen(context) ? 36.0 : 48.0;
    return Scaffold(
      key: _scaffoldKey,
      body: SafeArea(
        child: Container(
          color: AppColors.surfaceSubtle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              AppStyles.isWebScreen(context)
                  ? Padding(
                      padding: const EdgeInsets.only(
                          left: 16.0, right: 16.0, top: 8.0, bottom: 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Entry Type Filter
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: customerState.fromDateS, toDate: customerState.toDateS, entryType: 'myown'));
                                      context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: customerState.entryType != 'all' ? AppColors.primaryBlue : AppColors.transparent,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'ME',
                                        style: TextStyle(
                                          color: customerState.entryType != 'all' ? AppColors.primaryBlue : AppColors.greyMid,
                                          fontWeight: customerState.entryType != 'all' ? FontWeight.w600 : FontWeight.normal,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  GestureDetector(
                                    onTap: () {
                                      context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: customerState.fromDateS, toDate: customerState.toDateS, entryType: 'all'));
                                      context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: customerState.entryType == 'all' ? AppColors.primaryBlue : AppColors.transparent,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'ALL',
                                        style: TextStyle(
                                          color: customerState.entryType == 'all' ? AppColors.primaryBlue : AppColors.greyMid,
                                          fontWeight: customerState.entryType == 'all' ? FontWeight.w600 : FontWeight.normal,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 280,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: AppColors.surfaceSubtle,
                                      width: 1.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.ink.withValues(alpha: 0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  controller: searchController,
                                  focusNode: searchFocusNodeWeb,
                                  textAlignVertical: TextAlignVertical.center,
                                  onTap: () {
                                    Future.microtask(() {
                                      if (searchController.text.isNotEmpty &&
                                          searchController.selection.baseOffset == 0 &&
                                          searchController.selection.extentOffset == searchController.text.length) {
                                        searchController.selection = TextSelection.collapsed(offset: searchController.text.length);
                                      }
                                    });
                                  },
                                  onSubmitted: (query) {
                                    if (_debounce?.isActive ?? false) {
                                      _debounce!.cancel();
                                    }
                                    context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: query, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
                                    context.read<CustomerBloc>().add(
                                        const SearchCustomersEvent(
                                            isSilent: true));
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Search here...',
                                    hintStyle: GoogleFonts.plusJakartaSans(
                                      color: AppColors.greyMid,
                                      fontSize: 13,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                    suffixIcon: GestureDetector(
                                      onTap: () {
                                        if (_debounce?.isActive ?? false) {
                                          _debounce!.cancel();
                                        }
                                        context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: searchController.text, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
                                        context.read<CustomerBloc>().add(
                                            const SearchCustomersEvent(
                                                isSilent: true));
                                      },
                                      child: const Icon(Icons.search,
                                          color: AppColors.navy, size: 18),
                                    ),
                                  ),
                                ),
                              ),
                              PopupMenuButton<int>(
                                icon: const Icon(Icons.sort,
                                    color: AppColors.navy),
                                tooltip: 'Sort By',
                                onSelected: (int value) {
                                  context.read<CustomerBloc>().add(SetCustomerSortEvent(
                                      value));
                                },
                                itemBuilder: (BuildContext context) => [
                                  const PopupMenuItem(
                                    value: 0,
                                    child: Text('Default'),
                                  ),
                                  const PopupMenuItem(
                                    value: 1,
                                    child: Text('ID No'),
                                  ),
                                  const PopupMenuItem(
                                    value: 2,
                                    child: Text('Creation Date'),
                                  ),
                                  const PopupMenuItem(
                                    value: 3,
                                    child: Text('Followup Date'),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: Icon(
                                  customerState.sortOrder == 'ASC'
                                      ? Icons.arrow_upward
                                      : Icons.arrow_downward,
                                  color: AppColors.navy,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    context.read<CustomerBloc>().add(const ToggleCustomerSortOrderEvent()),
                                tooltip: customerState.sortOrder == 'ASC'
                                    ? 'Ascending'
                                    : 'Descending',
                              ),
                              CustomFilterButton(
                                onPressed: () {
                                  context.read<CustomerBloc>().add(const ToggleCustomerFilterVisibilityEvent());
                                },
                                isFilter: customerState.isFilter,
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  //mobile design
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0), // Further reduced vertical
                      child: Wrap(
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [

                          Container(
                            width: double.infinity,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                              border:
                                  Border.all(color: AppColors.ink, width: 1.5),
                            ),
                            child: TextField(
                              controller: searchController,
                              focusNode: searchFocusNodeMobile,
                              textAlignVertical: TextAlignVertical.center,
                              onTap: () {
                                Future.microtask(() {
                                  if (searchController.text.isNotEmpty &&
                                      searchController.selection.baseOffset == 0 &&
                                      searchController.selection.extentOffset == searchController.text.length) {
                                    searchController.selection = TextSelection.collapsed(offset: searchController.text.length);
                                  }
                                });
                              },
                              onSubmitted: (query) {
                                if (_debounce?.isActive ?? false) {
                                  _debounce!.cancel();
                                }
                                context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: query, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
                                context.read<CustomerBloc>().add(
                                    const SearchCustomersEvent(isSilent: true));
                              },
                              decoration: InputDecoration(
                                hintText: 'Search here....',
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.only(
                                    left: 16, right: 16, bottom: 11),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    if (_debounce?.isActive ?? false) {
                                      _debounce!.cancel();
                                    }
                                    context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: searchController.text, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
                                    context.read<CustomerBloc>().add(
                                        const SearchCustomersEvent(
                                            isSilent: true));
                                  },
                                  child: const Icon(Icons.search,
                                      color: AppColors.ink),
                                ),
                              ),
                            ),
                          ),
                          PopupMenuButton<int>(
                            icon: const Icon(Icons.sort,
                                color: AppColors.navy),
                            tooltip: 'Sort By',
                            onSelected: (int value) {
                              context.read<CustomerBloc>().add(SetCustomerSortEvent(value));
                            },
                            itemBuilder: (BuildContext context) => [
                              const PopupMenuItem(
                                value: 0,
                                child: Text('Default'),
                              ),
                              const PopupMenuItem(
                                value: 1,
                                child: Text('ID No'),
                              ),
                              const PopupMenuItem(
                                value: 2,
                                child: Text('Creation Date'),
                              ),
                              const PopupMenuItem(
                                value: 3,
                                child: Text('Followup Date'),
                              ),
                            ],
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: Icon(
                              customerState.sortOrder == 'ASC'
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: AppColors.navy,
                              size: 20,
                            ),
                            onPressed: () =>
                                context.read<CustomerBloc>().add(const ToggleCustomerSortOrderEvent()),
                            tooltip: customerState.sortOrder == 'ASC'
                                ? 'Ascending'
                                : 'Descending',
                          ),
                          const SizedBox(width: 8),
                          CustomFilterButton(
                            onPressed: () {
                              context.read<CustomerBloc>().add(const ToggleCustomerFilterVisibilityEvent());
                              print(customerState.isFilter);
                            },
                            isFilter: customerState.isFilter,
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
              if (customerState.isFilter)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(4),
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: 0.02),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildStatusFilter(customerState, dropDownState),
                      GestureDetector(
                        onTap: () {
                          onClickTopButton(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: customerState.fromDate != null ||
                                        customerState.toDate != null
                                    ? AppColors.primaryBlue
                                    : AppColors.surfaceMuted!),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (customerState.fromDate == null &&
                                  customerState.toDate == null)
                                const Text('Follow Up Date: All'),
                              if (customerState.fromDate != null &&
                                  customerState.toDate != null)
                                Text(
                                    'Date : ${(customerState.fromDate != null ? DateFormat('yyyy-MM-dd').format(customerState.fromDate!) : '')} - ${(customerState.toDate != null ? DateFormat('yyyy-MM-dd').format(customerState.toDate!) : '')}'),
                              const SizedBox(
                                width: 10,
                              ),
                              const Icon(
                                Icons.arrow_drop_down_outlined,
                                color: AppColors.slate,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      _buildAssignedStaffFilter(customerState),
                      _buildEnquiryForFilter(customerState),
                      _buildEnquirySourceFilter(customerState),

                      if (customerState.fromDate != null ||
                          customerState.toDate != null ||
                          (customerState.selectedStatusIds.isNotEmpty &&
                              customerState.selectedStatusIds.first != 0) ||
                          (customerState.selectedUser != null &&
                              customerState.selectedUser != 0) ||
                          (customerState.selectedEnquiryFor != null &&
                              customerState.selectedEnquiryFor != 0) ||
                          (customerState.selectedEnquirySource != null &&
                              customerState.selectedEnquirySource != 0) ||
                          customerState.search.isNotEmpty)
                        ElevatedButton(
                          onPressed: () {
                            context.read<CustomerBloc>().add(SelectCustomerDateFilterOptionEvent(null));
                            context.read<CustomerBloc>().add(const ClearCustomerFiltersEvent());
                            context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: customerState.fromDateS, toDate: customerState.toDateS, entryType: 'myown'));
                            searchController.clear();
                            context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: '', fromDate: '', toDate: ''));
                            context.read<CustomerBloc>().add(
                                const SearchCustomersEvent(isSilent: true));
                          },
                          style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                            backgroundColor: AppColors.surfaceLight,
                            foregroundColor: AppColors.textRed,
                            side: BorderSide(color: AppColors.textRed),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 16.0, right: 16.0, top: 0, bottom: 4.0), // Further reduced vertical
                  child: Container(
                    decoration: BoxDecoration(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(4),
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: 0.02),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          // Header Row (Table Column Titles)
                          if (AppStyles.isWebScreen(context))
                            Container(
                              height: tableHeaderHeight,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  TableWidget(
                                    width: 80,
                                    title: 'Sl No.',
                                    padding: EdgeInsets.symmetric(
                                        vertical: 4.0, horizontal: 12.0),
                                    color: AppColors.surfaceLight,
                                  ),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Customer Name',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Address',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Mobile no',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Assigned Staff',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Remarks',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Follow Up Status',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  TableWidget(
                                      flex: 2,
                                      title: 'Follow Up Date',
                                      padding: EdgeInsets.symmetric(
                                          vertical: 4.0, horizontal: 8.0),
                                      color: AppColors.surfaceLight),
                                  if (context.watch<PermissionBloc>().state.menuIsViewMap[142] == 1)
                                    TableWidget(
                                        flex: 2,
                                        title: 'Location',
                                        padding: EdgeInsets.symmetric(
                                            vertical: 4.0, horizontal: 8.0),
                                        color: AppColors.surfaceLight),
                                ],
                              ),
                            ),
                          // Data Rows
                          Expanded(
                            child: ListView.builder(
                              itemCount: customerState
                                  .customerData.length, // Number of leads
                              itemBuilder: (context, index) {
                                var lead = customerState.customerData[index];
                                return GestureDetector(
                                  onTap: () {
                                    // sidedropDownState.replaceWidgetCustomer(
                                    //     false, lead.customerId.toString());
                                    // context.push(
                                    //     '${CustomerDetailsScreen.route}${lead.customerId.toString()}');
                                  },
                                  child: Container(
                                    height: rowHeight,
                                    decoration: BoxDecoration(
                                      color: index % 2 == 0
                                          ? AppColors.surfaceLight
                                          : AppColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    // Alternate row colors
                                    child: AppStyles.isWebScreen(context)
                                        ? Row(
                                            // mainAxisAlignment: MainAxisAlignment.start,
                                            children: [
                                              // Padding(
                                              //   padding: const EdgeInsets.symmetric(
                                              //       vertical: 12.0, horizontal: 25.0),
                                              //   child: Text(lead.customerId.toString(),
                                              //       style: const TextStyle(
                                              //         fontWeight: FontWeight.bold,
                                              //       )),
                                              // ),
                                              TableWidget(
                                                width: 80,
                                                fontSize: 12,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0,
                                                        horizontal: 12.0),
                                                title: ((index + 1) +
                                                        customerState
                                                            .startLimit -
                                                        1)
                                                    .toString(),
                                              ),
                                              // TableWidget(title: lead.orderNo),
                                              TableWidget(
                                                flex: 2,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10.0,
                                                        horizontal: 8.0),
                                                data: Row(
                                                  children: [
                                                    Expanded(
                                                      child: InkWell(
                                                        onTap: () =>
                                                            onItemClick(lead
                                                                .customerId),
                                                        child: Tooltip(
                                                          message:
                                                              lead.customerName,
                                                          child: Text(
                                                            lead.customerName,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 1,
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  AppColors.navy,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    _HoverMenuAnchor(
                                                      builder: (context,
                                                          controller,
                                                          onHover,
                                                          child) {
                                                        return IconButton(
                                                          onPressed: () {
                                                            if (controller
                                                                .isOpen) {
                                                              controller
                                                                  .close();
                                                            } else {
                                                              controller.open();
                                                            }
                                                          },
                                                          icon: const Icon(
                                                              Icons
                                                                  .keyboard_arrow_down,
                                                              size: 20,
                                                              color:
                                                                  AppColors.greyMid),
                                                          padding:
                                                              EdgeInsets.zero,
                                                          constraints:
                                                              const BoxConstraints(),
                                                        );
                                                      },
                                                      menuChildren: [
                                                        if (permState
                                                                    .menuIsSaveMap[
                                                                13] ==
                                                            1)
                                                          (onHover) =>
                                                              MultiLevelHoverMenu(
                                                                isSubMenu:
                                                                    false,
                                                                title:
                                                                    'Create Task',
                                                                onHoverChange:
                                                                    (hovering) {
                                                                  onHover(
                                                                      hovering);
                                                                },
                                                                leadingIcon: const Icon(
                                                                    Icons
                                                                        .add_task,
                                                                    size: 18,
                                                                    color: Colors
                                                                        .teal),
                                                                children: dropDownState
                                                                    .taskType
                                                                    .map(
                                                                        (taskType) {
                                                                  final users = dropDownState
                                                                      .searchUserDetails
                                                                      .where(
                                                                          (user) {
                                                                    return user
                                                                            .departmentId
                                                                            .toString() ==
                                                                        taskType
                                                                            .departmentIds
                                                                            .toString();
                                                                  }).toList();

                                                                  if (users
                                                                      .isEmpty) {
                                                                    return MenuItemButton(
                                                                      onPressed:
                                                                          null,
                                                                      child: Text(
                                                                          taskType
                                                                              .taskTypeName),
                                                                    );
                                                                  }

                                                                  return MultiLevelHoverMenu(
                                                                    title: taskType
                                                                        .taskTypeName,
                                                                    children:
                                                                        users.map(
                                                                            (user) {
                                                                      return MenuItemButton(
                                                                        onPressed:
                                                                            () {
                                                                          _quickSaveTask(
                                                                              lead,
                                                                              taskType,
                                                                              user);
                                                                        },
                                                                        child: Text(
                                                                            user.userDetailsName),
                                                                      );
                                                                    }).toList(),
                                                                  );
                                                                }).toList(),
                                                              ),
                                                        if (permState
                                                                    .menuIsSaveMap[
                                                                16] ==
                                                            1)
                                                          (onHover) =>
                                                              MenuItemButton(
                                                                onPressed: () =>
                                                                    _handleLeadAction(
                                                                        'quotation',
                                                                        lead),
                                                                child: Row(
                                                                  children: [
                                                                    Icon(
                                                                        Icons
                                                                            .request_quote,
                                                                        size:
                                                                            18,
                                                                        color: Colors
                                                                            .orange),
                                                                    const SizedBox(
                                                                        width:
                                                                            8),
                                                                    const Text(
                                                                        'Quotation'),
                                                                  ],
                                                                ),
                                                              ),
                                                        if (permState
                                                                    .menuIsSaveMap[
                                                                19] ==
                                                            1)
                                                          (onHover) =>
                                                              MenuItemButton(
                                                                onPressed: () =>
                                                                    _handleLeadAction(
                                                                        'document',
                                                                        lead),
                                                                child: Row(
                                                                  children: [
                                                                    Icon(
                                                                        Icons
                                                                            .description,
                                                                        size:
                                                                            18,
                                                                        color: Colors
                                                                            .purple),
                                                                    const SizedBox(
                                                                        width:
                                                                            8),
                                                                    const Text(
                                                                        'Document'),
                                                                  ],
                                                                ),
                                                              ),
                                                        if (permState
                                                                    .menuIsEditMap[
                                                                4] ==
                                                            1)
                                                          (onHover) =>
                                                              MenuItemButton(
                                                                onPressed: () =>
                                                                    _handleLeadAction(
                                                                        'edit',
                                                                        lead),
                                                                child: Row(
                                                                  children: [
                                                                    Icon(
                                                                        Icons
                                                                            .edit,
                                                                        size:
                                                                            18,
                                                                        color: Colors
                                                                            .blue),
                                                                    const SizedBox(
                                                                        width:
                                                                            8),
                                                                    const Text(
                                                                        'Edit Customer'),
                                                                  ],
                                                                ),
                                                              ),
                                                        if (permState
                                                                    .menuIsDeleteMap[
                                                                4] ==
                                                            1)
                                                          (onHover) =>
                                                              MenuItemButton(
                                                                onPressed: () =>
                                                                    _handleLeadAction(
                                                                        'delete',
                                                                        lead),
                                                                child: Row(
                                                                  children: [
                                                                    Icon(
                                                                        Icons
                                                                            .delete,
                                                                        size:
                                                                            18,
                                                                        color: Colors
                                                                            .red),
                                                                    const SizedBox(
                                                                        width:
                                                                            8),
                                                                    const Text(
                                                                        'Delete'),
                                                                  ],
                                                                ),
                                                              ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              TableWidget(
                                                flex: 2,
                                                fontSize: 12,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0,
                                                        horizontal: 8.0),
                                                data: Tooltip(
                                                  message: lead.displayAddress,
                                                  child: Text(
                                                    lead.displayAddress,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              TableWidget(
                                                  flex: 2,
                                                  fontSize: 12,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 6.0,
                                                      horizontal: 8.0),
                                                  title: lead.contactNumber),
                                              TableWidget(
                                                  flex: 2,
                                                  fontSize: 12,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 6.0,
                                                      horizontal: 8.0),
                                                  title: lead.toUserName),
                                              TableWidget(
                                                  flex: 2,
                                                  fontSize: 12,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 6.0,
                                                      horizontal: 8.0),
                                                  title: lead.remark),
                                              TableWidget(
                                                flex: 2,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 4.0,
                                                        horizontal: 8.0),
                                                data: InkWell(
                                                  onTap: () => _onStatusClick(
                                                      context, lead),
                                                  child: Container(
                                                    padding: lead.statusName
                                                            .isNotEmpty
                                                        ? const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 8,
                                                            vertical: 4)
                                                        : EdgeInsets.zero,
                                                    decoration: BoxDecoration(
                                                      color: parseColor(
                                                              lead.colorCode)
                                                          .withValues(alpha: 0.12),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                          color: parseColor(lead
                                                                  .colorCode)
                                                              .withValues(alpha: 0.5),
                                                          width: 0.5),
                                                    ),
                                                    child: Text(
                                                      lead.statusName,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      style: TextStyle(
                                                        color: parseColor(
                                                            lead.colorCode),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              TableWidget(
                                                  flex: 2,
                                                  fontSize: 12,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 4.0,
                                                      horizontal: 8.0),
                                                  title: lead.nextFollowUpDate
                                                          .isNotEmpty
                                                      ? lead.nextFollowUpDate
                                                          .toDayMonthYearFormat()
                                                      : ''),
                                              if (permState
                                                      .menuIsViewMap[142] ==
                                                  1)
                                                TableWidget(
                                                    flex: 2,
                                                    fontSize: 12,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 4.0,
                                                        horizontal: 8.0),
                                                    title: lead.locationName ??
                                                        ''),
                                            ],
                                          )
                                        //Mobile Design
                                        : Expanded(
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                  bottom: 12),
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceLight,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors.ink
                                                        .withValues(alpha: 0.05),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: InkWell(
                                                          onTap: () =>
                                                              onItemClick(lead
                                                                  .customerId),
                                                          child: Text(
                                                            lead.customerName,
                                                            style: const TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        lead.nextFollowUpDate
                                                            .toFormattedDate(),
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color:
                                                              lead.lateFollowUp ==
                                                                      '0'
                                                                  ? AppColors.success
                                                                  : AppColors.error,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'To: ${lead.toUserName}',
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors
                                                            .grey.shade600),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  if (lead.remark.isNotEmpty)
                                                    Text(
                                                      lead.remark,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          color:
                                                              AppColors.ink),
                                                    ),
                                                  const SizedBox(height: 12),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      InkWell(
                                                        onTap: () =>
                                                            _onStatusClick(
                                                                context, lead),
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      10,
                                                                  vertical: 8),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: parseColor(lead
                                                                    .colorCode)
                                                                .withValues(alpha: 
                                                                    0.15),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        20),
                                                            border: Border.all(
                                                                color: parseColor(
                                                                    lead.colorCode)),
                                                          ),
                                                          child: Text(
                                                            lead.statusName,
                                                            style: TextStyle(
                                                              color: parseColor(
                                                                  lead.colorCode),
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildPaginationControls(context),
    );
  }

  Widget _buildPaginationControls(BuildContext context) {
    final customerState = context.watch<CustomerBloc>().state;

    // Calculate the range for the current page
    int startItem = customerState.startLimit; // Now it starts from 1
    int endItem = (customerState.endLimit < customerState.totalCount)
        ? customerState.endLimit
        : customerState.totalCount; // Ensure it doesn't exceed total count

    return SizedBox(
      height: 60, // Reduced from 100
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: customerState.startLimit > 1
                ? () {
                    context.read<CustomerBloc>().add(const FetchPreviousCustomersPageEvent());
                  }
                : null,
          ),
          Text(
            'Showing $startItem / $endItem of ${customerState.totalCount}',
            style: const TextStyle(fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: customerState.endLimit < customerState.totalCount
                ? () {
                    context.read<CustomerBloc>().add(const FetchNextCustomersPageEvent());
                  }
                : null,
          ),
        ],
      ),
    );
  }

  void onClickTopButton(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (contextx) => BlocBuilder<CustomerBloc, CustomerState>(
      builder: (contextx, customerState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            contentPadding: const EdgeInsets.all(10),
            content: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Center(
                      child: Text(
                        'Choose Date',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List<Widget>.generate(dateButtonTitles.length,
                          (index) {
                        String title = dateButtonTitles[index];
                        return ActionChip(
                          onPressed: () {
                            context.read<CustomerBloc>().add(SetCustomerDateFilterTitleEvent(title));
                            context.read<CustomerBloc>().add(SelectCustomerDateFilterOptionEvent(index));
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              customerState.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : AppColors.surfaceLight,
                          labelStyle: TextStyle(
                            color: customerState.selectedDateFilterIndex ==
                                    index
                                ? AppColors.surfaceLight
                                : AppColors.ink,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    customerState.fromDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (picked != null && contextx.mounted) {
                                contextx
                                    .read<CustomerBloc>()
                                    .add(SetCustomerFromDateEvent(picked));
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerState.fromDate != null
                                  ? '${customerState.fromDate!.toLocal()}'
                                      .split(' ')[0]
                                  : 'From',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    customerState.toDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (picked != null && contextx.mounted) {
                                contextx
                                    .read<CustomerBloc>()
                                    .add(SetCustomerToDateEvent(picked));
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: customerState.toDate != null
                                  ? '${customerState.toDate!.toLocal()}'
                                      .split(' ')[0]
                                  : 'To',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);

                          

                          print((customerState.fromDate != null ? DateFormat('yyyy-MM-dd').format(customerState.fromDate!) : ''));
                          print((customerState.toDate != null ? DateFormat('yyyy-MM-dd').format(customerState.toDate!) : ''));
                          String status =
                              customerState.selectedStatusIds.join(',');
                          String fromDate = (customerState.fromDate != null ? DateFormat('yyyy-MM-dd').format(customerState.fromDate!) : '');
                          String toDate = (customerState.toDate != null ? DateFormat('yyyy-MM-dd').format(customerState.toDate!) : '');
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                          context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: fromDate, toDate: toDate));
                          context.read<CustomerBloc>().add(
                              const SearchCustomersEvent(isSilent: true));
                        },
                        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.surfaceLight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Apply',
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<CustomerBloc>().add(SelectCustomerDateFilterOptionEvent(null));
                          String status =
                              customerState.selectedStatusIds.join(',');
                          String fromDate = '';
                          String toDate = '';
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate');
                          context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: fromDate, toDate: toDate));
                          context.read<CustomerBloc>().add(
                              const SearchCustomersEvent(isSilent: true));
                        },
                        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                          backgroundColor: AppColors.textRed.withValues(alpha: 0.1),
                          foregroundColor: AppColors.textRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Clear',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleLeadAction(String value, SearchLeadModel lead) async {
    final leadsProvider = ref.read(leadFormProvider);
    final customerProvider =
        context.read<CustomerBloc>().state;
    if (value == 'edit') {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      final leadDetails = await sl<LeadsRepository>()
          .fetchLeadDetails(lead.customerId.toString());

      leadsProvider.customerId = int.tryParse(lead.customerId.toString()) ?? 0;

      if (leadDetails != null) {
        leadsProvider.enquirySourceController.text =
            leadDetails.enquirySourceName.toString();
        leadsProvider.selectedEnquirySourceId = leadDetails.enquirySourceId;
        context
            .read<LeadsBloc>()
            .add(const LoadLeadDropdownsEvent());
      }
      Navigator.pop(context); // Close loading dialog

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return const NewLeadDrawerWidget(
            isEdit: true,
          );
        },
      );
    } else if (value == 'quotation') {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => const UnmigratedFeaturePage(title: 'Add Quotation'),
      );
    } else if (value == 'document') {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => const UnmigratedFeaturePage(title: 'Upload Document'),
      );
    } else if (value == 'task') {
      context
          .read<CustomerDetailsBloc>()
          .add(SetCustomerDetailsIdEvent(lead.customerId));
      if (AppStyles.isWebScreen(context)) {
        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (_) => const UnmigratedFeaturePage(title: 'Add Task'),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                const UnmigratedFeaturePage(title: 'Add Task'),
          ),
        );
      }
    } else if (value == 'delete') {
      showConfirmationDialog(
        context: context,
        title: 'Confirm Deletion',
        content: 'Are you sure you want to delete this customer?',
        confirmButtonText: 'Delete',
        confirmButtonColor: AppColors.error,
        onCancel: () => Navigator.of(context).pop(),
        onConfirm: () {
          Navigator.of(context).pop();
          context
              .read<LeadsBloc>()
              .add(DeleteLeadEvent(lead.customerId.toString()));
          context
              .read<CustomerBloc>()
              .add(const SearchCustomersEvent(isSilent: true));
        },
      );
    }
  }

  Future<void> _quickSaveTask(SearchLeadModel lead, TaskTypeItem taskType,
      UserDetailItem user) async {
    final customerDetailsBloc = context.read<CustomerDetailsBloc>();
    customerDetailsBloc.add(SetCustomerDetailsIdEvent(lead.customerId));
    customerDetailsBloc.add(SaveCustomerTaskEvent(
      lead.customerId.toString(),
      {
        'Task_Id': 0,
        'Task_Type_Id': taskType.taskTypeId,
        'Task_Type_Name': taskType.taskTypeName,
        'Description': '',
        'Task_Date': DateFormat('dd MMM yyyy')
            .format(DateTime.now().add(Duration(days: taskType.duration))),
        'Task_Time': DateFormat('HH:mm').format(DateTime.now()),
        'To_User_Id': user.userDetailsId,
        'To_User_Name': user.userDetailsName,
        'Customer_Id': lead.customerId,
        'Audio_Files': [],
      },
    ));
    if (mounted) {
      context.read<CustomerBloc>().add(const SearchCustomersEvent());
    }
  }

  void _onStatusClick(BuildContext context, SearchLeadModel lead) {
    final form = ref.read(leadFormProvider);

    form.selectedStatusId = int.tryParse(lead.statusId.toString());
    form.statusController.text = lead.statusName;
    form.selectedUserId = int.tryParse(lead.toUserId.toString());
    form.searchUserController.text = lead.toUserName;
    form.customerId = lead.customerId;
    form.branchController.text = lead.branchName;
    form.selectedBranchId = lead.branchId;
    form.selectedDepartmentId =
        int.tryParse(lead.departmentId.toString()) ?? 0;
    form.departmentController.text = lead.departmentName;
    form.nextFollowUpDateController.text =
        lead.nextFollowUpDate.isNotEmpty
            ? lead.nextFollowUpDate.toDayMonthYearFormat()
            : '';
    form.messageController.text = lead.remark;

    context.read<DropDownBloc>().add(FilterStaffByBranchDeptEvent(
      branchId: lead.branchId,
      departmentId: int.tryParse(lead.departmentId.toString()) ?? 0,
    ));
    context.read<AudioFileBloc>().clearAudios();

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) => AddFollowupDialog(
        customerName: lead.customerName,
        statusId: lead.statusId.toString(),
        amount: lead.amount,
      ),
    );
  }

  void _openTaskDialog(
      SearchLeadModel lead, TaskTypeItem taskType, UserDetailItem user) {
    context
        .read<CustomerDetailsBloc>()
        .add(SetCustomerDetailsIdEvent(lead.customerId));

    // Open Dialog
    if (AppStyles.isWebScreen(context)) {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) => Dialog(
          backgroundColor: AppColors.transparent,
          child: const UnmigratedFeaturePage(title: 'Add Task'),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const UnmigratedFeaturePage(title: 'Add Task'),
        ),
      );
    }
  }

  List<String> dateButtonTitles = [
    'Yesterday',
    'Today',
    'Tomorrow',
    'This Week',
    'This Month',
  ];

  Widget _buildStatusFilter(
      CustomerState customerState, DropDownState dropDownState) {
    final bool hasSelection = customerState.selectedStatusIds.isNotEmpty &&
        customerState.selectedStatusIds.first != 0;

    // Build label text from selected statuses
    String labelText = 'All';
    if (hasSelection) {
      final selectedNames = dropDownState.followUpData
          .where((s) => customerState.selectedStatusIds.contains(s.statusId))
          .map((s) => s.statusName ?? '')
          .toList();
      labelText = selectedNames.join(', ');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: hasSelection ? AppColors.primaryBlue : AppColors.surfaceMuted!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () async {
              // Use a bottom sheet / dialog for multi-select
              await showDialog(
                context: context,
                barrierColor: AppColors.transparent,
                builder: (ctx) {
                  return _StatusMultiSelectDialog(
                    allStatuses: dropDownState.followUpData,
                    selectedIds:
                        List<int>.from(customerState.selectedStatusIds),
                    onApply: (selectedIds) {
                      if (selectedIds.isEmpty || selectedIds.contains(0)) {
                        context.read<CustomerBloc>().add(ToggleCustomerStatusFilterEvent(0));
                      } else {
                        context.read<CustomerBloc>().add(ToggleCustomerStatusFilterEvent(0)); // resets to [0]
                        for (final id in selectedIds) {
                          context.read<CustomerBloc>().add(ToggleCustomerStatusFilterEvent(id));
                        }
                      }
                      context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: (customerState.fromDate != null ? DateFormat('yyyy-MM-dd').format(customerState.fromDate!) : ''), toDate: (customerState.toDate != null ? DateFormat('yyyy-MM-dd').format(customerState.toDate!) : '')));
                      context.read<CustomerBloc>().add(
                          const SearchCustomersEvent(isSilent: true));
                    },
                  );
                },
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.2),
                  child: Text(
                    'Status: $labelText',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          hasSelection ? AppColors.primaryBlue : AppColors.ink,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_drop_down,
                  size: 18,
                  color: hasSelection ? AppColors.primaryBlue : AppColors.slate,
                ),
              ],
            ),
          ),
          if (hasSelection) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () {
                context.read<CustomerBloc>().add(ToggleCustomerStatusFilterEvent(0)); // Reset to All
                context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: (customerState.fromDate != null ? DateFormat('yyyy-MM-dd').format(customerState.fromDate!) : ''), toDate: (customerState.toDate != null ? DateFormat('yyyy-MM-dd').format(customerState.toDate!) : '')));
                context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
              },
              child: Icon(
                Icons.close,
                size: 16,
                color: AppColors.primaryBlue,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAssignedStaffFilter(CustomerState customerState) {
    return BlocBuilder<DropDownBloc, DropDownState>(
      builder: (context, dropDownState) {
        bool isAdmin = userType == '1';

        if (!isAdmin) {
          return const SizedBox();
        }
        int dropdownValue;
        List<DropdownMenuItem<int>> dropdownItems;

        if (isAdmin) {
          // Admin: Show all users with "All" option
          dropdownItems = [
                const DropdownMenuItem<int>(
                  value: 0,
                  child: Text(
                    'All',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ] +
              dropDownState.searchUserDetails
                  .map((user) => DropdownMenuItem<int>(
                        value: user.userDetailsId,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: Text(
                            user.userDetailsName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ))
                  .toList();
          dropdownValue = customerState.selectedUser ?? 0;
        } else {
          // Non-admin staff: Show only their own name
          dropdownItems = [
            DropdownMenuItem<int>(
              value: userId, // Use userId from state
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(
                  userName.isNotEmpty ? userName : 'Current User',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
          ];
          dropdownValue = userId;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: (customerState.selectedUser != null &&
                      customerState.selectedUser != 0)
                  ? AppColors.primaryBlue
                  : AppColors.surfaceMuted!,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: dropdownValue,
              hint: const Text('Assigned Staff: All', style: TextStyle(fontSize: 14, color: AppColors.ink)),
              items: dropdownItems,
              selectedItemBuilder: (BuildContext context) {
                return dropdownItems.map<Widget>((DropdownMenuItem<int> item) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Assigned Staff: ', style: TextStyle(fontSize: 14, color: AppColors.ink)),
                      item.child,
                    ],
                  );
                }).toList();
              },
              onChanged: isAdmin
                  ? (int? newValue) {
                      if (newValue != null) {
                        context.read<CustomerBloc>().add(SetCustomerUserFilterEvent(newValue));
                      }
                      context.read<CustomerBloc>().add(
                          const SearchCustomersEvent(isSilent: true));
                    }
                  : null,
              isDense: true,
              iconSize: 18,
              disabledHint: Text(
                'Assigned Staff: ${userName.isNotEmpty ? userName : 'Current User'}',
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnquiryForFilter(CustomerState customerState) {
    return BlocBuilder<DropDownBloc, DropDownState>(
      builder: (context, dropDownState) {
        final List<DropdownMenuItem<int>> items = [
          const DropdownMenuItem<int>(
            value: 0,
            child: Text(
              'All',
              style: TextStyle(fontSize: 14),
            ),
          ),
        ] +
        dropDownState.enquiryForList
            .map((item) => DropdownMenuItem<int>(
                  value: item.enquiryForId,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Text(
                      item.enquiryForName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ))
            .toList();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: (customerState.selectedEnquiryFor != null &&
                      customerState.selectedEnquiryFor != 0)
                  ? AppColors.primaryBlue
                  : AppColors.surfaceMuted!,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: customerState.selectedEnquiryFor ?? 0,
              hint: const Text('Enquiry For: All', style: TextStyle(fontSize: 14, color: AppColors.ink)),
              items: items,
              selectedItemBuilder: (BuildContext context) {
                return items.map<Widget>((DropdownMenuItem<int> item) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Enquiry For: ', style: TextStyle(fontSize: 14, color: AppColors.ink)),
                      item.child,
                    ],
                  );
                }).toList();
              },
              onChanged: (int? newValue) {
                if (newValue != null) {
                  context.read<CustomerBloc>().add(SetCustomerEnquiryForFilterEvent(newValue));
                }
                context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
              },
              isDense: true,
              iconSize: 18,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnquirySourceFilter(CustomerState customerState) {
    return BlocBuilder<DropDownBloc, DropDownState>(
      builder: (context, dropDownState) {
        final List<DropdownMenuItem<int>> items = [
          const DropdownMenuItem<int>(
            value: 0,
            child: Text(
              'All',
              style: TextStyle(fontSize: 14),
            ),
          ),
        ] +
        dropDownState.enquiryData
            .map((item) => DropdownMenuItem<int>(
                  value: item.enquirySourceId,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Text(
                      item.enquirySourceName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ))
            .toList();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: (customerState.selectedEnquirySource != null &&
                      customerState.selectedEnquirySource != 0)
                  ? AppColors.primaryBlue
                  : AppColors.surfaceMuted!,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: customerState.selectedEnquirySource ?? 0,
              hint: const Text('Enquiry Source: All', style: TextStyle(fontSize: 14, color: AppColors.ink)),
              items: items,
              selectedItemBuilder: (BuildContext context) {
                return items.map<Widget>((DropdownMenuItem<int> item) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Enquiry Source: ', style: TextStyle(fontSize: 14, color: AppColors.ink)),
                      item.child,
                    ],
                  );
                }).toList();
              },
              onChanged: (int? newValue) {
                if (newValue != null) {
                  context.read<CustomerBloc>().add(SetCustomerEnquirySourceFilterEvent(newValue));
                }
                context.read<CustomerBloc>().add(const SearchCustomersEvent(isSilent: true));
              },
              isDense: true,
              iconSize: 18,
            ),
          ),
        );
      },
    );
  }

  Color parseColor(String colorCode) {
    try {
      final hexValue = colorCode.replaceAll("Color(", "").replaceAll(")", "");
      return Color(
          int.parse(hexValue)); // Convert the hex string to a Color object
    } catch (e) {
      return AppColors.success; // Default green color
    }
  }
}

class _HoverMenuAnchor extends StatefulWidget {
  final Widget Function(
      BuildContext, MenuController, void Function(bool), Widget?) builder;
  final List<Widget Function(void Function(bool))> menuChildren;

  const _HoverMenuAnchor({
    required this.builder,
    required this.menuChildren,
  });

  @override
  State<_HoverMenuAnchor> createState() => _HoverMenuAnchorState();
}

class _HoverMenuAnchorState extends State<_HoverMenuAnchor> {
  final MenuController _controller = MenuController();
  Timer? _hoverTimer;

  void _updateHover(bool isIn) {
    _hoverTimer?.cancel();
    if (isIn) {
      // Small 150ms delay before opening to ensure it's intention
      _hoverTimer = Timer(const Duration(milliseconds: 150), () {
        if (mounted && !_controller.isOpen) {
          _controller.open();
        }
      });
    } else {
      // 200ms grace period to move pointer between menu levels
      _hoverTimer = Timer(const Duration(milliseconds: 200), () {
        if (mounted && _controller.isOpen) {
          _controller.close();
        }
      });
    }
  }

  @override
  void dispose() {
    _hoverTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _updateHover(true),
      onExit: (_) => _updateHover(false),
      child: MenuAnchor(
        controller: _controller,
        // Adjust vertically to overlap slightly for smoother transition
        alignmentOffset: const Offset(0, -5),
        builder: (context, controller, child) =>
            widget.builder(context, controller, _updateHover, child),
        menuChildren: widget.menuChildren.map((builder) {
          final child = builder(_updateHover);
          // Check if the child is our MultiLevelHoverMenu to pass the recursive callback
          if (child is MultiLevelHoverMenu) {
            return MultiLevelHoverMenu(
              title: child.title,
              leadingIcon: child.leadingIcon,
              onTap: child.onTap,
              isSubMenu: child.isSubMenu,
              hoverColor: child.hoverColor,
              onHoverChange: (hovering) {
                _updateHover(hovering);
              },
              children: child.children,
            );
          }
          return MouseRegion(
            onEnter: (_) => _updateHover(true),
            onExit: (_) => _updateHover(false),
            child: child,
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Multi-select Status dialog
// ---------------------------------------------------------------------------
class _StatusMultiSelectDialog extends StatefulWidget {
  final List allStatuses; // List<MandatoryStatusModel>
  final List<int> selectedIds;
  final void Function(List<int>) onApply;

  const _StatusMultiSelectDialog({
    required this.allStatuses,
    required this.selectedIds,
    required this.onApply,
  });

  @override
  State<_StatusMultiSelectDialog> createState() =>
      _StatusMultiSelectDialogState();
}

class _StatusMultiSelectDialogState extends State<_StatusMultiSelectDialog> {
  late List<int> _tempSelected;

  @override
  void initState() {
    super.initState();
    // Clone so we don't mutate the original list
    _tempSelected = List<int>.from(widget.selectedIds);
    // Remove the placeholder 0 so the UI starts clean
    _tempSelected.remove(0);
  }

  void _toggle(int id) {
    setState(() {
      if (_tempSelected.contains(id)) {
        _tempSelected.remove(id);
      } else {
        _tempSelected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
          maxWidth: 360,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Scrollable list
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.allStatuses.length,
                itemBuilder: (ctx, index) {
                  final status = widget.allStatuses[index];
                  final int id = status.statusId as int;
                  final String name = (status.statusName ?? '') as String;
                  final bool isChecked = _tempSelected.contains(id);
                  return CheckboxListTile(
                    dense: true,
                    title: Text(name, style: const TextStyle(fontSize: 14)),
                    value: isChecked,
                    activeColor: AppColors.navy,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) => _toggle(id),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            // Action buttons
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() => _tempSelected.clear());
                        widget.onApply([0]);
                        Navigator.pop(context);
                      },
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                        backgroundColor: AppColors.navy,
                        foregroundColor: AppColors.surfaceLight,
                      ),
                      onPressed: () {
                        widget.onApply(
                          _tempSelected.isEmpty
                              ? [0]
                              : List<int>.from(_tempSelected),
                        );
                        Navigator.pop(context);
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

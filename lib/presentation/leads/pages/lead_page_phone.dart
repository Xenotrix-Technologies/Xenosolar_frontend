import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/leads/leads_state.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_widget.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/new_drawer_widget_mobile.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/side_drawer_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/filter_chip_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/loading_circle.dart';

class LeadPagePhone extends ConsumerStatefulWidget {
  final bool fromDashBoard;

  const LeadPagePhone({super.key, this.fromDashBoard = false});

  @override
  ConsumerState<LeadPagePhone> createState() => _LeadPagePhoneState();
}

class _LeadPagePhoneState extends ConsumerState<LeadPagePhone> {
  TextEditingController searchController = TextEditingController();
  TextEditingController leadIdController = TextEditingController();
  Timer? _debounce;

  final ScrollController _scrollController = ScrollController();

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final leadsBloc = context.read<LeadsBloc>();
      final leadsState = leadsBloc.state;
      leadsBloc.add(SetLeadSearchCriteriaEvent(
        search: query,
        fromDate: leadsState.fromDateS,
        toDate: leadsState.toDateS,
        leadId: leadIdController.text,
      ));
      leadsBloc.add(const SearchLeadsEvent(isSilent: true));
    });
  }

  Future<void> _refreshData() async {
    final leadsBloc = context.read<LeadsBloc>();
    final dropDownBloc = context.read<DropDownBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    ref.read(sidebarProvider.notifier).stopSearch();

    leadsBloc.add(const ToggleLeadFilterVisibilityEvent(isFilter: false));
    leadsBloc.add(const ClearLeadFiltersEvent());
    dropDownBloc.add(const LoadEnquirySourcesEvent());
    dropDownBloc.add(const LoadEnquiryForEvent());
    dropDownBloc.add(const LoadUserDetailsEvent());
    dropDownBloc.add(const LoadFollowUpStatusEvent('1'));
    settingsBloc.add(const LoadSourceCategoriesSettingsEvent());
    dropDownBloc.add(const LoadDistrictsEvent());
    settingsBloc.add(const LoadBranchesSettingsEvent());
    settingsBloc.add(const LoadDepartmentsSettingsEvent());

    leadsBloc.add(SetLeadSearchCriteriaEvent(
      search: '',
      fromDate: '',
      toDate: '',
      leadId: leadIdController.text,
    ));
    leadsBloc.add(const SearchLeadsEvent());
  }

  int userId = 0;
  String userName = '';
  String userType = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(sidebarProvider.notifier).stopSearch();
      final leadsBloc = context.read<LeadsBloc>();
      final dropDownBloc = context.read<DropDownBloc>();
      final settingsBloc = context.read<SettingsBloc>();
      final preferences = await SharedPreferences.getInstance();
      userId = int.tryParse(preferences.getString('userId') ?? "0") ?? 0;
      userName = preferences.getString('userName') ?? "";
      userType = preferences.getString('userType') ?? "";

      leadsBloc.add(const ToggleLeadFilterVisibilityEvent(isFilter: false));
      leadsBloc.add(const ClearLeadFiltersEvent());
      settingsBloc.add(const LoadBranchesSettingsEvent());
      settingsBloc.add(const LoadDepartmentsSettingsEvent());
      leadsBloc.add(const ResetLeadExpansionEvent());
      dropDownBloc.add(const LoadEnquirySourcesEvent());
      dropDownBloc.add(const LoadEnquiryForEvent());
      dropDownBloc.add(const LoadUserDetailsEvent());
      dropDownBloc.add(const LoadFollowUpStatusEvent('1'));
      settingsBloc.add(const LoadSourceCategoriesSettingsEvent());
      dropDownBloc.add(const LoadDistrictsEvent());

      leadsBloc.add(const SetLeadSearchCriteriaEvent(
        search: '',
        fromDate: '',
        toDate: '',
        leadId: '0',
      ));
      leadsBloc.add(const SearchLeadsEvent());
    });
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (!mounted) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<LeadsBloc>().add(const LoadMoreLeadsEvent());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leadsState = context.watch<LeadsBloc>().state;
    final provider = context.watch<DropDownBloc>().state;

    return Scaffold(
      drawer: const SidebarDrawer(),
      backgroundColor: AppColors.scaffoldColor,
      appBar: widget.fromDashBoard
          ? CustomAppBar(
              leadingWidget: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppColors.ink,
                  ),
                ),
              ),
              onSearchTap: () {
                ref.read(sidebarProvider.notifier).startSearch();
                context.read<LeadsBloc>().add(const ToggleLeadFilterVisibilityEvent());
              },
              onFilterTap: () {
                log('sdf');
                context.read<LeadsBloc>().add(const ToggleLeadFilterVisibilityEvent());
              },
              onClearTap: () {
                searchController.clear();
                ref.read(sidebarProvider.notifier).stopSearch();
                context.read<LeadsBloc>().add(const ToggleLeadFilterVisibilityEvent());

                context.read<LeadsBloc>().add(const SelectLeadDateFilterOptionEvent(null));
                context.read<LeadsBloc>().add(const ClearLeadFiltersEvent());
                context.read<LeadsBloc>().add(const SetLeadSearchCriteriaEvent(
                      search: '',
                      fromDate: '',
                      toDate: '',
                    ));
                context.read<LeadsBloc>().add(const SearchLeadsEvent());
              },
              title: "Leads",
              showLogo: false,
              showUserName: false,
              showFilterIcon: false,
              showSort: true,
              showOrder: true,
              sortOrder: leadsState.sortOrder,
              onOrderTap: () => context
                  .read<LeadsBloc>()
                  .add(const ToggleLeadSortOrderEvent()),
              onSortTap: (value) {
                context.read<LeadsBloc>().add(SetLeadSortEvent(value));
              },
              onSearch: (String query) {
                context.read<LeadsBloc>().add(SetLeadSearchCriteriaEvent(search: query, fromDate: leadsState.fromDateS, toDate: leadsState.toDateS, leadId: leadIdController.text));
                context.read<LeadsBloc>().add(const SearchLeadsEvent());
              },
              // onChanged: _onSearchChanged,
              searchController: searchController,
            )
          : CustomAppBar(
              onSearchTap: () {
                ref.read(sidebarProvider.notifier).startSearch();
                context.read<LeadsBloc>().add(const ToggleLeadFilterVisibilityEvent());
              },
              onFilterTap: () {
                context.read<LeadsBloc>().add(const ToggleLeadFilterVisibilityEvent());
              },
              onClearTap: () {
                searchController.clear();
                ref.read(sidebarProvider.notifier).stopSearch();
                context.read<LeadsBloc>().add(const ClearLeadFiltersEvent());
                context.read<LeadsBloc>().add(const SearchLeadsEvent());
              },
              title: "Leads",
              showLogo: false,
              showUserName: false,
              showFilterIcon: false,
              showSort: true,
              showOrder: true,
              sortOrder: leadsState.sortOrder,
              onOrderTap: () => context
                  .read<LeadsBloc>()
                  .add(const ToggleLeadSortOrderEvent()),
              onSortTap: (value) {
                context.read<LeadsBloc>().add(SetLeadSortEvent(value));
              },
              onSearch: (String query) {
                context.read<LeadsBloc>().add(SetLeadSearchCriteriaEvent(search: query, fromDate: leadsState.fromDateS, toDate: leadsState.toDateS, leadId: leadIdController.text));
                context.read<LeadsBloc>().add(const SearchLeadsEvent());
              },
              searchController: searchController,
            ),
      body: leadsState.isLoading
          ? const Center(
              child: LoadingCircle(),
            )
          : Column(
              children: [
                if (leadsState.isFilter)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          CustomText(
                            'Lead ID',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: leadIdController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: InputDecoration(
                              hintText: 'Enter Lead ID',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            onChanged: (v) => context
                                .read<LeadsBloc>()
                                .add(SetLeadSearchCriteriaEvent(leadId: v)),
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            'Status',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              FilterChipWidget(
                                label: 'All',
                                isSelected:
                                    leadsState.selectedStatusIds.contains(0),
                                onTap: () {
                                  context
                                      .read<LeadsBloc>()
                                      .add(const ToggleLeadStatusFilterEvent(0));
                                },
                              ),
                              ...provider.followUpData.map((status) {
                                return FilterChipWidget(
                                  label: status.statusName ?? 'Unknown',
                                  isSelected: leadsState.selectedStatusIds
                                      .contains(status.statusId),
                                  onTap: () {
                                    context.read<LeadsBloc>().add(
                                        ToggleLeadStatusFilterEvent(
                                            status.statusId ?? 0));
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            alignment: WrapAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onClickTopButton(context);
                                },
                                child: Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldColor,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                                maxWidth: 200),
                                            child: CustomText(
                                              leadsState.fromDate == null &&
                                                      leadsState.toDate ==
                                                          null
                                                  ? 'Date'
                                                  : 'Date : ${(leadsState.fromDate != null ? DateFormat('yyyy-MM-dd').format(leadsState.fromDate!) : '').toString().toDayMonthYearFormat()} - ${(leadsState.toDate != null ? DateFormat('yyyy-MM-dd').format(leadsState.toDate!) : '').toString().toDayMonthYearFormat()}',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textBlack,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.keyboard_arrow_down,
                                          color: AppColors.textGrey3,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (userId == 1) ...[
                            const SizedBox(height: 16),
                            CustomText(
                              'Assigned Staff',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBlack,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: [
                                FilterChipWidget(
                                  label: 'All',
                                  isSelected:
                                      leadsState.selectedUserIds.contains(0),
                                  onTap: () {
                                    context.read<LeadsBloc>().add(ToggleLeadUserFilterEvent(0));
                                  },
                                ),
                                ...provider.searchUserDetails.map((staff) {
                                  return FilterChipWidget(
                                    label: staff.userDetailsName,
                                    isSelected: leadsState.selectedUserIds
                                        .contains(staff.userDetailsId),
                                    onTap: () {
                                      context.read<LeadsBloc>().add(ToggleLeadUserFilterEvent(
                                          staff.userDetailsId ?? 0));
                                    },
                                  );
                                }),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          CustomText(
                            'Entry Type',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              FilterChipWidget(
                                label: 'All',
                                isSelected: leadsState.entryType == 'all',
                                onTap: () {
                                  context.read<LeadsBloc>().add(
                                      const SetLeadSearchCriteriaEvent(
                                          entryType: 'all'));
                                },
                              ),
                              FilterChipWidget(
                                label: 'My Own',
                                isSelected: leadsState.entryType == 'myown',
                                onTap: () {
                                  context.read<LeadsBloc>().add(
                                      const SetLeadSearchCriteriaEvent(
                                          entryType: 'myown'));
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            'Enquiry For',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              FilterChipWidget(
                                label: 'All',
                                isSelected: [if (leadsState.enquiryForS.isNotEmpty && leadsState.enquiryForS != "0") int.tryParse(leadsState.enquiryForS) ?? 0]
                                    .contains(0),
                                onTap: () {
                                  context.read<LeadsBloc>().add(SetLeadEnquiryForFilterEvent(0));
                                },
                              ),
                              ...provider.enquiryForList.map((enquiry) {
                                return FilterChipWidget(
                                  label: enquiry.enquiryForName,
                                  isSelected: [if (leadsState.enquiryForS.isNotEmpty && leadsState.enquiryForS != "0") int.tryParse(leadsState.enquiryForS) ?? 0]
                                      .contains(enquiry.enquiryForId),
                                  onTap: () {
                                    context.read<LeadsBloc>().add(SetLeadEnquiryForFilterEvent(
                                        enquiry.enquiryForId ?? 0));
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            'Enquiry Source',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              FilterChipWidget(
                                label: 'All',
                                isSelected: leadsState
                                    .selectedEnquirySourceIds
                                    .contains(0),
                                onTap: () {
                                  context.read<LeadsBloc>().add(ToggleLeadEnquirySourceFilterEvent(0));
                                },
                              ),
                              ...provider.enquiryData.map((source) {
                                return FilterChipWidget(
                                  label: source.enquirySourceName,
                                  isSelected: leadsState
                                      .selectedEnquirySourceIds
                                      .contains(source.enquirySourceId),
                                  onTap: () {
                                    context.read<LeadsBloc>().add(ToggleLeadEnquirySourceFilterEvent(
                                        source.enquirySourceId ?? 0));
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (leadsState.fromDate != null ||
                              leadsState.toDate != null ||
                              !leadsState.selectedStatusIds
                                  .every((id) => id == 0) ||
                              !leadsState.selectedUserIds
                                  .every((id) => id == 0) ||
                              ![if (leadsState.enquiryForS.isNotEmpty && leadsState.enquiryForS != "0") int.tryParse(leadsState.enquiryForS) ?? 0]
                                  .every((id) => id == 0) ||
                              !leadsState.selectedEnquirySourceIds
                                  .every((id) => id == 0) ||
                              leadsState.search.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  context.read<LeadsBloc>().add(const ClearLeadFiltersEvent());
                                  searchController.clear();
                                  leadIdController.clear();
                                  context.read<LeadsBloc>().add(const SearchLeadsEvent());
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textRed,
                                  side: BorderSide(color: AppColors.textRed),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: const Text('Reset All Filters'),
                              ),
                            ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                if (!leadsState.isFilter)
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refreshData,
                      child: CustomScrollView(
                        controller: _scrollController,
                        slivers: [

                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CustomText(
                                    'Total Leads: ${leadsState.totalCount}',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textGrey3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                if (index == leadsState.leadData.length) {
                                  return leadsState.isLoadingMore
                                      ? const Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        )
                                      : const SizedBox.shrink();
                                }
                                var lead = leadsState.leadData[index];
                                return Column(
                                  key: ValueKey(lead.customerId),
                                  children: [
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.grey,
                                    ),
                                    LeadCard(
                                      isLead: true,
                                      lead: lead,
                                      isExpanded:
                                          leadsState.expandedItems.contains(index),
                                      onTap: () {
                                        context.read<LeadsBloc>().add(ToggleLeadExpansionEvent(index));
                                        if (!leadsState.expandedItems
                                            .contains(index)) {
                                          context.read<LeadCheckInBloc>().add(
                                              FetchLeadCheckInReportsEvent(
                                                  userId: lead.customerId
                                                      .toString()));
                                        }
                                      },
                                    ),
                                  ],
                                );
                              },
                              childCount: leadsState.leadData.length + 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: leadsState.isFilter
            ? SizedBox(
                height: 40,
                child: FloatingActionButton.extended(
                  heroTag: 'apply_filter_fab',
                  onPressed: () {
                    context.read<LeadsBloc>().add(SetLeadSearchCriteriaEvent(search: searchController.text, fromDate: leadsState.fromDateS, toDate: leadsState.toDateS, leadId: leadIdController.text));
                    context.read<LeadsBloc>().add(const SearchLeadsEvent());
                    ref.read(sidebarProvider.notifier).stopSearch();
                    context.read<LeadsBloc>().add(const ToggleLeadFilterVisibilityEvent(isFilter: false));
                  },
                  backgroundColor: AppColors.darkGreen,
                  label: const CustomText(
                    'APPLY',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.surfaceLight,
                  ),
                  icon: const Icon(Icons.check, color: AppColors.surfaceLight, size: 18),
                ),
              )
            : leadsState.expandedItems.isNotEmpty
                ? null
                : FloatingActionButton(
                    heroTag: 'add_lead_fab',
                    shape: const CircleBorder(),
                    elevation: 0,
                    backgroundColor: AppColors.bluebutton,
                    onPressed: () async {
                      
                      
                      

                      context.read<LeadsBloc>().add(const LoadLeadDropdownsEvent());
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NewLeadDrawerMobileWidget(
                            isEdit: false,
                            customerId: '0',
                          ),
                        ),
                      );
                    },
                    child: Icon(
                      Icons.add,
                      color: AppColors.whiteColor,
                    ),
                  ),
      ),
    );
  }

  void onClickTopButton(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => BlocBuilder<LeadsBloc, LeadsState>(
        builder: (contextx, leadsState) {
          // return CustomCalendarWidget(
          //   decoration: CustomCalenderDecoration(
          //       selectedDateColor: AppColors.primaryBlue,
          //       trackColor: AppColors.lightBlueColor2),
          //   onApplyDateTapped: (date) {
          //     print(date);
          //   },
          //   startYear: 2000,
          //   endYear: 2050,
          // );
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
                            context.read<LeadsBloc>().add(SetLeadDateFilterTitleEvent(title));
                            context.read<LeadsBloc>().add(SelectLeadDateFilterOptionEvent(index));
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              leadsState.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : AppColors.surfaceLight,
                          labelStyle: TextStyle(
                            color: leadsState.selectedDateFilterIndex == index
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
                                    initialDate: leadsState.fromDate ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null && context.mounted) {
                                    context.read<LeadsBloc>().add(SetLeadFromDateEvent(picked));
                                  }
                                },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: leadsState.fromDate != null
                                  ? '${leadsState.fromDate!.toLocal()}'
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
                            onTap: () =>
                                () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: leadsState.toDate ?? DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null && context.mounted) {
                                    context.read<LeadsBloc>().add(SetLeadToDateEvent(picked));
                                  }
                                },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: leadsState.toDate != null
                                  ? '${leadsState.toDate!.toLocal()}'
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

                          ;

                          print((leadsState.fromDate != null ? DateFormat('yyyy-MM-dd').format(leadsState.fromDate!) : ''));
                          print((leadsState.toDate != null ? DateFormat('yyyy-MM-dd').format(leadsState.toDate!) : ''));
                          String status =
                              leadsState.selectedStatusIds.join(',');
                          String fromDate = (leadsState.fromDate != null ? DateFormat('yyyy-MM-dd').format(leadsState.fromDate!) : '');
                          String toDate = (leadsState.toDate != null ? DateFormat('yyyy-MM-dd').format(leadsState.toDate!) : '');
                          String enquiryFor =
                              leadsState.enquiryForS;
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate,Selected Enquiry For : $enquiryFor');
                          context.read<LeadsBloc>().add(SetLeadSearchCriteriaEvent(search: searchController.text, fromDate: fromDate, toDate: toDate, leadId: leadIdController.text));
                          context.read<LeadsBloc>().add(const SearchLeadsEvent());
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
                          context.read<LeadsBloc>().add(const SelectLeadDateFilterOptionEvent(null));
                          String status =
                              leadsState.selectedStatusIds.join(',');
                          String fromDate = '';
                          String toDate = '';
                          String enquiryFor =
                              leadsState.enquiryForS;
                          print(
                              'Selected Status: $status, Selected From Date: $fromDate,Selected To Date: $toDate,Selected Enquiry For : $enquiryFor');
                          context.read<LeadsBloc>().add(
                                SetLeadSearchCriteriaEvent(
                                  search: searchController.text,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                ),
                              );
                          context.read<LeadsBloc>().add(const SearchLeadsEvent());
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

  List<String> dateButtonTitles = [
    'Yesterday',
    'Today',
    'Tomorrow',
    'This Week',
    'This Month',
  ];
}

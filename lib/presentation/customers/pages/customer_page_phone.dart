import 'dart:developer';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/side_drawer_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/filter_chip_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/loading_circle.dart';

class CustomerPagePhone extends ConsumerStatefulWidget {
  const CustomerPagePhone({super.key});

  @override
  ConsumerState<CustomerPagePhone> createState() => _CustomerPagePhoneState();
}

class _CustomerPagePhoneState extends ConsumerState<CustomerPagePhone> {
  TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  final ScrollController _scrollController = ScrollController();

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final customerBloc = context.read<CustomerBloc>();
      final customerState = customerBloc.state;
      customerBloc.add(SetCustomerSearchCriteriaEvent(
        search: query,
        fromDate: customerState.fromDateS,
        toDate: customerState.toDateS,
      ));
      customerBloc.add(const SearchCustomersEvent());
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _refreshData() async {
    final customerBloc = context.read<CustomerBloc>();
    final dropDownBloc = context.read<DropDownBloc>();
    final settingsBloc = context.read<SettingsBloc>();
    customerBloc.add(const ToggleCustomerFilterVisibilityEvent(isFilter: false));
    settingsBloc.add(const LoadBranchesSettingsEvent());
    settingsBloc.add(const LoadDepartmentsSettingsEvent());

    ref.read(sidebarProvider.notifier).stopSearch();
    dropDownBloc.add(const LoadUserDetailsEvent());
    dropDownBloc.add(const LoadFollowUpStatusEvent('0'));
    dropDownBloc.add(const LoadEnquiryForEvent());
    customerBloc.add(const ResetCustomerExpansionEvent());
    customerBloc.add(const ClearCustomerFiltersEvent());
    customerBloc.add(const SetCustomerSearchCriteriaEvent());
    customerBloc.add(const SearchCustomersEvent());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sidebarProvider.notifier).stopSearch();
      final customerBloc = context.read<CustomerBloc>();
      final dropDownBloc = context.read<DropDownBloc>();
      final settingsBloc = context.read<SettingsBloc>();
      customerBloc.add(const ToggleCustomerFilterVisibilityEvent(isFilter: false));
      settingsBloc.add(const LoadBranchesSettingsEvent());
      settingsBloc.add(const LoadDepartmentsSettingsEvent());
      customerBloc.add(const ResetCustomerExpansionEvent());
      dropDownBloc.add(const LoadFollowUpStatusEvent('0'));
      dropDownBloc.add(const LoadUserDetailsEvent());
      dropDownBloc.add(const LoadEnquiryForEvent());
      customerBloc.add(const ClearCustomerFiltersEvent());
      customerBloc.add(const SetCustomerSearchCriteriaEvent());
      customerBloc.add(const SearchCustomersEvent());
    });
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (!mounted) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<CustomerBloc>().add(const LoadMoreCustomersEvent());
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
    final customerState = context.watch<CustomerBloc>().state;
    final provider = context.watch<DropDownBloc>().state;
    final searchState = ref.watch(sidebarProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldColor,
      appBar: CustomAppBar(
        onSearchTap: () {
          context.read<CustomerBloc>().add(const ToggleCustomerFilterVisibilityEvent());

          ref.read(sidebarProvider.notifier).startSearch();
        },
        onFilterTap: () {
          log('sdf');
          context.read<CustomerBloc>().add(const ToggleCustomerFilterVisibilityEvent());
        },
        onClearTap: () {
          searchController.clear();
          context.read<CustomerBloc>().add(const ToggleCustomerFilterVisibilityEvent());
          ref.read(sidebarProvider.notifier).stopSearch();
          context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: '', fromDate: '', toDate: ''));
          context.read<CustomerBloc>().add(const SearchCustomersEvent());
        },
        title: 'Customers',
        showLogo: false,
        showUserName: false,
        showFilterIcon: false,
        showSort: true,
        showOrder: true,
        sortOrder: customerState.sortOrder,
        onOrderTap: () => context.read<CustomerBloc>().add(const ToggleCustomerSortOrderEvent()),
        onSortTap: (value) {
          context.read<CustomerBloc>().add(SetCustomerSortEvent(value));
        },
        onSearch: (String query) {
          context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: query, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
          context.read<CustomerBloc>().add(const SearchCustomersEvent());
        },
        // onChanged: _onSearchChanged,
        searchController: searchController,
      ),
      drawer: const SidebarDrawer(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: customerState.isFilter
            ? SizedBox(
                height: 40,
                child: FloatingActionButton.extended(
                  heroTag: 'apply_customer_filter_fab',
                  onPressed: () {
                    context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: searchController.text, fromDate: customerState.fromDateS, toDate: customerState.toDateS));
                    ref.read(sidebarProvider.notifier).stopSearch();
                    context.read<CustomerBloc>().add(const SearchCustomersEvent());
                    context.read<CustomerBloc>().add(const ToggleCustomerFilterVisibilityEvent());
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
            : null,
      ),
      body: customerState.isLoading
          ? const Center(
              child: LoadingCircle(),
            )
          : Column(
              children: [
                if (customerState.isFilter)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                                isSelected: customerState.selectedStatusIds
                                    .contains(0),
                                onTap: () {
                                  context.read<CustomerBloc>().add(ToggleCustomerStatusFilterEvent(0));
                                },
                              ),
                              ...provider.followUpData.map((status) {
                                return FilterChipWidget(
                                  label: status.statusName ?? 'Unknown',
                                  isSelected: customerState.selectedStatusIds
                                      .contains(status.statusId),
                                  onTap: () {
                                    context.read<CustomerBloc>().add(
                                        ToggleCustomerStatusFilterEvent(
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
                                              customerState.fromDate ==
                                                          null &&
                                                      customerState.toDate ==
                                                          null
                                                  ? 'Date'
                                                  : 'Date : ${(customerState.fromDate != null ? DateFormat('yyyy-MM-dd').format(customerState.fromDate!) : '').toString().toDayMonthYearFormat()} - ${(customerState.toDate != null ? DateFormat('yyyy-MM-dd').format(customerState.toDate!) : '').toString().toDayMonthYearFormat()}',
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
                                isSelected: customerState.entryType == 'all',
                                onTap: () {
                                  context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: customerState.fromDateS, toDate: customerState.toDateS, entryType: 'all'));
                                },
                              ),
                              FilterChipWidget(
                                label: 'My Own',
                                isSelected:
                                    customerState.entryType == 'myown',
                                onTap: () {
                                  context.read<CustomerBloc>().add(SetCustomerSearchCriteriaEvent(search: customerState.search, fromDate: customerState.fromDateS, toDate: customerState.toDateS, entryType: 'myown'));
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (customerState.fromDate != null ||
                              customerState.toDate != null ||
                              !customerState.selectedStatusIds
                                  .every((id) => id == 0) ||
                              customerState.search.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  context.read<CustomerBloc>().add(const ClearCustomerFiltersEvent());
                                  searchController.clear();
                                  context.read<CustomerBloc>().add(const SearchCustomersEvent());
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
                if (!customerState.isFilter)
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
                                    'Total Customers: ${customerState.totalCount}',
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
                                if (index ==
                                    customerState.customerData.length) {
                                  return customerState.isLoadingMore
                                      ? const Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        )
                                      : const SizedBox.shrink();
                                }
                                var customer =
                                    customerState.customerData[index];
                                return Column(
                                  key: ValueKey(customer.customerId),
                                  children: [
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.grey,
                                    ),
                                    LeadCard(
                                      isLead: false,
                                      lead: customer,
                                      isExpanded:
                                          customerState.expandedItems.firstOrNull ==
                                              index,
                                      onTap: () {
                                        context.read<CustomerBloc>().add(ToggleCustomerExpansionEvent(index));
                                        if (customerState.expandedItems.firstOrNull ==
                                            index) {
                                          context.read<LeadCheckInBloc>().add(
                                              FetchLeadCheckInReportsEvent(
                                                  userId: customer.customerId
                                                      .toString()));
                                        }
                                      },
                                    ),
                                  ],
                                );
                              },
                              childCount:
                                  customerState.customerData.length + 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void onClickTopButton(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => BlocBuilder<CustomerBloc, CustomerState>(
        builder: (contextx, leadProvider) {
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
                            contextx
                                .read<CustomerBloc>()
                                .add(SetCustomerDateFilterTitleEvent(title));
                            contextx
                                .read<CustomerBloc>()
                                .add(SelectCustomerDateFilterOptionEvent(index));
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              leadProvider.selectedDateFilterIndex == index
                                  ? AppColors.primaryBlue
                                  : AppColors.surfaceLight,
                          labelStyle: TextStyle(
                            color: leadProvider.selectedDateFilterIndex == index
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
                                    leadProvider.fromDate ?? DateTime.now(),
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
                              hintText: leadProvider.fromDate != null
                                  ? '${leadProvider.fromDate!.toLocal()}'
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
                                    leadProvider.toDate ?? DateTime.now(),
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
                              hintText: leadProvider.toDate != null
                                  ? '${leadProvider.toDate!.toLocal()}'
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

                          String status =
                              leadProvider.selectedStatusIds.join(',');
                          String fromDate = leadProvider.fromDateS;
                          String toDate = leadProvider.toDateS;
                          context.read<CustomerBloc>().add(
                                SetCustomerSearchCriteriaEvent(
                                  search: searchController.text,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                ),
                              );
                          context
                              .read<CustomerBloc>()
                              .add(const SearchCustomersEvent());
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
                          context
                              .read<CustomerBloc>()
                              .add(const SelectCustomerDateFilterOptionEvent(null));
                          String fromDate = '';
                          String toDate = '';
                          context.read<CustomerBloc>().add(
                                SetCustomerSearchCriteriaEvent(
                                  search: searchController.text,
                                  fromDate: fromDate,
                                  toDate: toDate,
                                ),
                              );
                          context
                              .read<CustomerBloc>()
                              .add(const SearchCustomersEvent());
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

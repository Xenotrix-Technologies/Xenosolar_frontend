import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/inventory/expense_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/purchase_widget.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/inventory_list_item.dart';
import 'package:xeno_crm_flutter/presentation/reports/widgets/common_report_widgets.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final expenseProvider =
          context.read<ExpenseBloc>();
      expenseProvider.getPurchaseDataMaster(context);
      final settingsProvider =
          context.read<SettingsFormBloc>();
      settingsProvider.searchSupplierApi('', context);
    });
    super.initState();
  }

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseBloc>();
    final settingsProvider = context.watch<SettingsFormBloc>();

    return LayoutBuilder(
      builder: (context, constraints) {
        return Material(
          color: AppColors.transparent,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, expenseProvider, settingsProvider),
                if (expenseProvider.isFilter)
                  _buildFilterPanel(context, expenseProvider, settingsProvider),
                const SizedBox(height: 10),
                AppStyles.isWebScreen(context)
                    ? _buildDesktopTable(expenseProvider, settingsProvider)
                    : _buildMobileList(expenseProvider, settingsProvider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, ExpenseBloc expenseProvider,
      SettingsFormBloc settingsProvider) {
    if (AppStyles.isWebScreen(context)) {
      return const SizedBox.shrink();
    } else {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: _buildMobileSearch(expenseProvider),
      );
    }
  }

  Widget _buildDesktopSearch(ExpenseBloc provider) {
    return Container(
      width: 250,
      height: 40,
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
      child: TextField(
        controller: searchController,
        onSubmitted: (query) => _handleSearch(provider, query),
        decoration: InputDecoration(
          hintText: 'Search...',
          prefixIcon: const Icon(Icons.search, size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
    );
  }

  Widget _buildMobileSearch(ExpenseBloc provider) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: TextField(
              controller: searchController,
              onSubmitted: (query) => _handleSearch(provider, query),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.textBlue800,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Search invoices...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.greyMid,
                ),
                prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.navy),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                suffixIcon: provider.search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.navy),
                        onPressed: () {
                          searchController.clear();
                          _handleSearch(provider, '');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () => provider.toggleFilter(),
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: provider.isFilter ? AppColors.textBlue800 : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              Icons.tune_rounded,
              color: provider.isFilter ? AppColors.surfaceLight : AppColors.navy,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  void _handleSearch(ExpenseBloc provider, String query) {
    provider.setSearchCriteria(query, provider.fromDateS, provider.toDateS,
        provider.status, provider.enquiryForS);
    provider.getPurchaseDataMaster(context);
  }

  Widget _buildFilterPanel(BuildContext context,
      ExpenseBloc expenseProvider, SettingsFormBloc settingsProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(color: AppColors.greyMid.withValues(alpha: 0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Date Filter',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          CommonReportDateFilter(
            fromDate: expenseProvider.fromDate?.toString(),
            toDate: expenseProvider.toDate?.toString(),
            formattedFromDate: expenseProvider.formattedFromDate,
            formattedToDate: expenseProvider.formattedToDate,
            onTap: () => _showDateDialog(context, expenseProvider),
          ),
          const SizedBox(height: 16),
          const Text('Supplier Filter',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.grey),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: expenseProvider.selectedSupplier,
                isExpanded: true,
                hint: const Text('All Suppliers'),
                items: [
                  const DropdownMenuItem(
                      value: 0, child: Text('All Suppliers')),
                  ...settingsProvider.searchSupplier
                      .map((s) => DropdownMenuItem(
                            value: s.supplierId,
                            child: Text(s.supplierName ?? ''),
                          )),
                ],
                onChanged: (val) {
                  if (val != null) {
                    expenseProvider.setSupplier(val);
                    _handleSearch(expenseProvider, expenseProvider.search);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    expenseProvider.getPurchaseDataMaster(context);
                    expenseProvider.toggleFilter();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.surfaceLight,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                  ),
                  child: const Text('Apply'),
                ),
              ),
              const SizedBox(width: 12),
              CommonReportResetButton(
                onReset: () => _resetFilters(expenseProvider),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _resetFilters(ExpenseBloc provider) {
    provider.selectDateFilterOption(null);
    provider.removeSupplier();
    searchController.clear();
    provider.setSearchCriteria('', '', '', '', '');
    provider.getPurchaseDataMaster(context);
  }

  void _showDateDialog(BuildContext context, ExpenseBloc provider) {
    showDialog(
      context: context,
      builder: (contextx) => BlocBuilder<ExpenseBloc, ExpenseState>(builder: (contextx, child) { final reportsProvider = context.watch<ExpenseBloc>();
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Choose Date',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    'Yesterday',
                    'Today',
                    'Tomorrow',
                    'This Week',
                    'This Month'
                  ]
                      .asMap()
                      .entries
                      .map((e) => ActionChip(
                            label: Text(e.value),
                            onPressed: () {
                              reportsProvider.setDateFilter(e.value);
                              reportsProvider.selectDateFilterOption(e.key);
                            },
                            backgroundColor:
                                reportsProvider.selectedDateFilterIndex == e.key
                                    ? AppColors.primaryBlue
                                    : AppColors.surfaceLight,
                            labelStyle: TextStyle(
                                color:
                                    reportsProvider.selectedDateFilterIndex ==
                                            e.key
                                        ? AppColors.surfaceLight
                                        : AppColors.ink),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  readOnly: true,
                  onTap: () => reportsProvider.selectDate(context, true),
                  decoration: InputDecoration(
                    labelText: 'Pick a date',
                    hintText: reportsProvider.fromDate != null
                        ? reportsProvider.formattedFromDate
                        : 'Select',
                    suffixIcon: const Icon(Icons.calendar_month),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      reportsProvider.getPurchaseDataMaster(context);
                    },
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.surfaceLight),
                    child: const Text('Apply'),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobileList(
      ExpenseBloc expenseProvider, SettingsFormBloc settingsProvider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: expenseProvider.purchaseList.length,
      itemBuilder: (context, index) {
        final purchase = expenseProvider.purchaseList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InventoryListItem(
            title: purchase.supplierName ?? 'Unknown Supplier',
            subtitle: 'Inv: ${purchase.invoiceNo} • ${formatSalesDate(purchase.purchaseDate)}',
            description: 'Total Amount: ${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(double.parse(purchase.netTotal ?? '0'))}',
            onEdit: settingsProvider.menuIsEditMap[44] == 1
                ? () => _showPurchaseDialog(context, true, data: purchase)
                : null,
            onDelete: settingsProvider.menuIsDeleteMap[44] == 1
                ? () => _showDeleteDialog(
                    context, expenseProvider, purchase.purchaseMasterId)
                : null,
          ),
        );
      },
    );
  }

  Widget _buildDesktopTable(
      ExpenseBloc provider, SettingsFormBloc settingsProvider) {
    const headerStyle = TextStyle(
      fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.navy);
    const cellStyle = TextStyle(fontSize: 13, color: AppColors.navy);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Column(
            children: [
              // Header
              Container(
                color: AppColors.surfaceLight,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                child: Row(children: [
                  Expanded(flex: 3, child: Text('Supplier Name', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Invoice No', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Purchase Date', style: headerStyle)),
                  Expanded(flex: 3, child: Text('Description', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Total Amount', style: headerStyle)),
                  Expanded(flex: 1, child: Text('Actions', style: headerStyle)),
                ]),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.silver),
              provider.purchaseList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(60),
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.surfaceSubtle),
                          SizedBox(height: 12),
                          Text('No purchase data available',
                              style: TextStyle(color: AppColors.greyMid, fontSize: 14)),
                        ]),
                      ),
                    )
                  : Column(
                      children: provider.purchaseList.asMap().entries.map((entry) {
                        final i = entry.key;
                        final p = entry.value;
                        return Column(children: [
                          Container(
                            color: i.isEven ? AppColors.surfaceLight : AppColors.surfaceLight,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                            child: Row(children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  p.supplierName.isNotEmpty ? p.supplierName : '-',
                                  style: cellStyle.copyWith(fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(p.invoiceNo.isNotEmpty ? p.invoiceNo : '-',
                                    style: cellStyle, overflow: TextOverflow.ellipsis),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(formatSalesDate(p.purchaseDate),
                                    style: cellStyle, overflow: TextOverflow.ellipsis),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  p.descriptions.isNotEmpty ? p.descriptions : '-',
                                  style: cellStyle, maxLines: 2, overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  NumberFormat.currency(symbol: '\u20b9', decimalDigits: 0)
                                      .format(double.tryParse(p.netTotal) ?? 0),
                                  style: cellStyle.copyWith(
                                    fontWeight: FontWeight.w600, color: AppColors.success),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  if (settingsProvider.menuIsEditMap[44] == 1)
                                    Tooltip(
                                      message: 'Edit',
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(4),
                                        onTap: () => _showPurchaseDialog(context, true, data: p),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceLight,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Icon(Icons.edit_outlined,
                                              color: AppColors.primaryBlue, size: 15),
                                        ),
                                      ),
                                    ),
                                  if (settingsProvider.menuIsEditMap[44] == 1 &&
                                      settingsProvider.menuIsDeleteMap[44] == 1)
                                    const SizedBox(width: 6),
                                  if (settingsProvider.menuIsDeleteMap[44] == 1)
                                    Tooltip(
                                      message: 'Delete',
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(4),
                                        onTap: () => _showDeleteDialog(
                                            context, provider, p.purchaseMasterId),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceLight,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Icon(Icons.delete_outline,
                                              color: AppColors.error, size: 15),
                                        ),
                                      ),
                                    ),
                                ]),
                              ),
                            ]),
                          ),
                          if (i < provider.purchaseList.length - 1)
                            const Divider(height: 1, thickness: 1, color: AppColors.silver),
                        ]);
                      }).toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPurchaseDialog(BuildContext context, bool isEdit, {dynamic data}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PurchaseWidget(
          editId: isEdit ? data.purchaseMasterId.toString() : '0',
          isEdit: isEdit,
          data: data,
        ),
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context, ExpenseBloc provider, dynamic id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this purchase?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                await provider.deletePurchaseItem(context, id);
                Navigator.pop(context);
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );
  }

  String formatSalesDate(String? date) {
    if (date == null || date.isEmpty) return '-';
    try {
      DateTime dt = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (e) {
      return date;
    }
  }
}

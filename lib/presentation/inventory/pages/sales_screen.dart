import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/sales_widget.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/inventory_list_item.dart';
import 'package:xeno_crm_flutter/presentation/reports/widgets/common_report_widgets.dart';

import 'package:xeno_crm_flutter/application/inventory/expense_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final expenseProvider = context.read<ExpenseBloc>();
      expenseProvider.getSalesMaster(context);
      await expenseProvider.searchItemListPurchase(context);
      expenseProvider.resetPurchaseItems();
      expenseProvider.clearPurchaseItemFields();
      expenseProvider.resetPurchaseValues();
    });
  }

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
                if (expenseProvider.isFilterSales) _buildFilterPanel(context, expenseProvider, settingsProvider),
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

  Widget _buildHeader(BuildContext context, ExpenseBloc expenseProvider, SettingsFormBloc settingsProvider) {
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                suffixIcon: provider.searchSales.isNotEmpty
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
          onTap: () => provider.toggleFilterSales(),
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: provider.isFilterSales ? AppColors.textBlue800 : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              Icons.tune_rounded,
              color: provider.isFilterSales ? AppColors.surfaceLight : AppColors.navy,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  void _handleSearch(ExpenseBloc provider, String query) {
    provider.setSearchCriteriaSales(query, provider.fromDateS, provider.toDateS, provider.status, provider.enquiryForS);
    provider.getSalesMaster(context);
  }

  Widget _buildFilterPanel(BuildContext context, ExpenseBloc expenseProvider, SettingsFormBloc settingsProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [BoxShadow(color: AppColors.greyMid.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Date Filter', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          CommonReportDateFilter(
            fromDate: expenseProvider.fromDateSales?.toString(),
            toDate: expenseProvider.toDateSales?.toString(),
            formattedFromDate: expenseProvider.formattedFromDateSales,
            formattedToDate: expenseProvider.formattedToDateSales,
            onTap: () => _showDateDialog(context, expenseProvider),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    expenseProvider.getSalesMaster(context);
                    expenseProvider.toggleFilterSales();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.surfaceLight,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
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
    provider.selectDateFilterOptionSales(null);
    searchController.clear();
    provider.setSearchCriteriaSales('', '', '', '', '');
    provider.getSalesMaster(context);
  }

  void _showDateDialog(BuildContext context, ExpenseBloc provider) {
    showDialog(
      context: context,
      builder: (contextx) => BlocBuilder<ExpenseBloc, ExpenseState>(builder: (contextx, child) { final reportsProvider = context.watch<ExpenseBloc>();
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Choose Date', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: ['Yesterday', 'Today', 'Tomorrow', 'This Week', 'This Month']
                      .asMap()
                      .entries
                      .map((e) => ActionChip(
                            label: Text(e.value),
                            onPressed: () {
                              reportsProvider.setDateFilterSales(e.value);
                              reportsProvider.selectDateFilterOptionSales(e.key);
                            },
                            backgroundColor: reportsProvider.selectedDateFilterIndexSales == e.key ? AppColors.primaryBlue : AppColors.surfaceLight,
                            labelStyle: TextStyle(color: reportsProvider.selectedDateFilterIndexSales == e.key ? AppColors.surfaceLight : AppColors.ink),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  readOnly: true,
                  onTap: () => reportsProvider.selectDateSales(context, true),
                  decoration: InputDecoration(
                    labelText: 'Pick a date',
                    hintText: reportsProvider.fromDateSales != null ? reportsProvider.formattedFromDateSales : 'Select',
                    suffixIcon: const Icon(Icons.calendar_month),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      reportsProvider.getSalesMaster(context);
                    },
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), backgroundColor: AppColors.primaryBlue, foregroundColor: AppColors.surfaceLight),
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

  Widget _buildMobileList(ExpenseBloc expenseProvider, SettingsFormBloc settingsProvider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: expenseProvider.salesList.length,
      itemBuilder: (context, index) {
        final sale = expenseProvider.salesList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InventoryListItem(
            title: sale.customerName ?? 'Unknown Customer',
            subtitle: 'Inv: ${sale.invoiceNo} • ${formatSalesDate(sale.salesDate)}',
            description: 'Total Amount: ${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(double.parse(sale.netTotal ?? '0'))}',
            onEdit: settingsProvider.menuIsEditMap[87] == 1
                ? () async {
                    await expenseProvider.searchSalesDetails(
                        sale.salesMasterId.toString(), context);
                    _showSalesDialog(context, true, data: sale);
                  }
                : null,
            onDelete: settingsProvider.menuIsDeleteMap[87] == 1
                ? () => _showDeleteDialog(
                    context, expenseProvider, sale.salesMasterId)
                : null,
          ),
        );
      },
    );
  }

  Widget _buildDesktopTable(ExpenseBloc provider, SettingsFormBloc settingsProvider) {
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
                  Expanded(flex: 3, child: Text('Customer Name', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Invoice No', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Sales Date', style: headerStyle)),
                  Expanded(flex: 3, child: Text('Description', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Total Amount', style: headerStyle)),
                  Expanded(flex: 1, child: Text('Actions', style: headerStyle)),
                ]),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.silver),
              provider.salesList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(60),
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.surfaceSubtle),
                          SizedBox(height: 12),
                          Text('No sales data available',
                              style: TextStyle(color: AppColors.greyMid, fontSize: 14)),
                        ]),
                      ),
                    )
                  : Column(
                      children: provider.salesList.asMap().entries.map((entry) {
                        final i = entry.key;
                        final s = entry.value;
                        return Column(children: [
                          Container(
                            color: i.isEven ? AppColors.surfaceLight : AppColors.surfaceLight,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                            child: Row(children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  s.customerName.isNotEmpty ? s.customerName : '-',
                                  style: cellStyle.copyWith(fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(s.invoiceNo.isNotEmpty ? s.invoiceNo : '-',
                                    style: cellStyle, overflow: TextOverflow.ellipsis),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(formatSalesDate(s.salesDate),
                                    style: cellStyle, overflow: TextOverflow.ellipsis),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  s.description.isNotEmpty ? s.description : '-',
                                  style: cellStyle, maxLines: 2, overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  NumberFormat.currency(symbol: '\u20b9', decimalDigits: 0)
                                      .format(double.tryParse(s.netTotal) ?? 0),
                                  style: cellStyle.copyWith(
                                    fontWeight: FontWeight.w600, color: AppColors.success),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  if (settingsProvider.menuIsEditMap[87] == 1)
                                    Tooltip(
                                      message: 'Edit',
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(4),
                                        onTap: () async {
                                          await provider.searchSalesDetails(
                                              s.salesMasterId.toString(), context);
                                          _showSalesDialog(context, true, data: s);
                                        },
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
                                  if (settingsProvider.menuIsEditMap[87] == 1 &&
                                      settingsProvider.menuIsDeleteMap[87] == 1)
                                    const SizedBox(width: 6),
                                  if (settingsProvider.menuIsDeleteMap[87] == 1)
                                    Tooltip(
                                      message: 'Delete',
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(4),
                                        onTap: () => _showDeleteDialog(
                                            context, provider, s.salesMasterId),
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
                          if (i < provider.salesList.length - 1)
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


  void _showSalesDialog(BuildContext context, bool isEdit, {dynamic data}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SalesWidget(
          editId: isEdit ? data.salesMasterId.toString() : '0',
          isEdit: isEdit,
          data: data,
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, ExpenseBloc provider, dynamic id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this sale?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                await provider.deleteSalesItem(context, id);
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

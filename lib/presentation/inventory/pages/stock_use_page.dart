import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/custom_filter_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/stock_use_bloc.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_stock_use.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/inventory_list_item.dart';
import 'package:xeno_crm_flutter/presentation/reports/widgets/common_report_widgets.dart';

class StockUsePage extends StatefulWidget {
  final int customerId;

  const StockUsePage({super.key, required this.customerId});

  @override
  State<StockUsePage> createState() => _StockUsePageState();
}

class _StockUsePageState extends State<StockUsePage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final stockuseprovider = context.read<StockUseBloc>();
      stockuseprovider.searchItemListStock(context);
      stockuseprovider.searchStockUseList(
          context: context, customerId: widget.customerId.toString());
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final stockuseprovider = context.watch<StockUseBloc>();
    final settingsProvider = context.watch<SettingsFormBloc>();
    final isMobile = !AppStyles.isWebScreen(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, stockuseprovider, settingsProvider, isMobile),
        if (stockuseprovider.isFilter) _buildFilterPanel(context, stockuseprovider),
        const SizedBox(height: 12),
        stockuseprovider.stockUseList.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stockuseprovider.stockUseList.length,
                itemBuilder: (context, index) {
                  final stockUse = stockuseprovider.stockUseList[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InventoryListItem(
                      title: stockUse.description.isNotEmpty ? stockUse.description : 'Stock Use Entry',
                      subtitle: 'Date: ${stockUse.date}',
                      description: 'Entry ID: ${stockUse.stockUseId}',
                      onEdit: settingsProvider.menuIsEditMap[78] == 1 ? () async {
                        stockuseprovider.getStockUseDetails(
                            context: context,
                            masterId: stockUse.stockUseId.toString());
                        showDialog(
                          barrierDismissible: false,
                          context: context,
                          builder: (BuildContext context) {
                            return AddStockUseWidget(
                                customerId: widget.customerId,
                                isEdit: true,
                                editId: stockUse.stockUseId,
                                stockUse: stockUse);
                          },
                        );
                      } : null,
                      onDelete: settingsProvider.menuIsDeleteMap[78] == 1 ? () {
                        _showDeleteDialog(context, stockuseprovider, stockUse.stockUseId);
                      } : null,
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, StockUseBloc provider, SettingsFormBloc settings, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomFilterButton(
            onPressed: () => provider.toggleFilter(),
            isFilter: provider.isFilter,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel(BuildContext context, StockUseBloc provider) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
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
            fromDate: provider.fromDate?.toString(),
            toDate: provider.toDate?.toString(),
            formattedFromDate: provider.formattedFromDate,
            formattedToDate: provider.formattedToDate,
            onTap: () => _showDateDialog(context, provider),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    provider.searchStockUseList(context: context, customerId: widget.customerId.toString());
                    provider.toggleFilter();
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
                onReset: () {
                  provider.selectDateFilterOption(null);
                  provider.setSearchCriteria('', '', '', '', '');
                  provider.searchStockUseList(context: context, customerId: widget.customerId.toString());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDateDialog(BuildContext context, StockUseBloc provider) {
    showDialog(
      context: context,
      builder: (contextx) => BlocBuilder<StockUseBloc, StockUseState>(builder: (contextx, child) { final reportsProvider = context.watch<StockUseBloc>();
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
                              reportsProvider.setDateFilter(e.value);
                              reportsProvider.selectDateFilterOption(e.key);
                            },
                            backgroundColor: reportsProvider.selectedDateFilterIndex == e.key ? AppColors.primaryBlue : AppColors.surfaceLight,
                            labelStyle: TextStyle(color: reportsProvider.selectedDateFilterIndex == e.key ? AppColors.surfaceLight : AppColors.ink),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  readOnly: true,
                  onTap: () => reportsProvider.selectDate(context, true),
                  decoration: InputDecoration(
                    labelText: 'Pick a date',
                    hintText: reportsProvider.fromDate != null ? reportsProvider.formattedFromDate : 'Select',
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
                      reportsProvider.searchStockUseList(context: context, customerId: widget.customerId.toString());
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

  Widget _buildEmptyState() {
    return const CommonEmptyState(message: 'No stock use entries found');
  }

  void _showDeleteDialog(BuildContext context, StockUseBloc provider, int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this stock use entry?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                provider.deleteStockUse(context, id, widget.customerId);
                Navigator.pop(context);
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

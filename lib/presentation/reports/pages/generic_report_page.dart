import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/presentation/reports/widgets/common_report_widgets.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';

class GenericReportPage extends StatefulWidget {
  final String title;
  final ReportsEvent Function(Map<String, dynamic> query) eventBuilder;
  final List<dynamic> Function(ReportsState state) itemsSelector;

  const GenericReportPage({
    super.key,
    required this.title,
    required this.eventBuilder,
    required this.itemsSelector,
  });

  @override
  State<GenericReportPage> createState() => _GenericReportPageState();
}

class _GenericReportPageState extends State<GenericReportPage> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void didUpdateWidget(covariant GenericReportPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title) {
      _searchController.clear();
      _searchText = '';
      _fromDate = null;
      _toDate = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildQuery() {
    final fmt = DateFormat('yyyy-MM-dd');
    return {
      'From_Date': _fromDate != null ? fmt.format(_fromDate!) : '',
      'To_Date': _toDate != null ? fmt.format(_toDate!) : '',
      'Is_Date_Check': (_fromDate != null && _toDate != null) ? 1 : 0,
      'Search_Text': _searchText,
    };
  }

  void _loadData() {
    if (!mounted) return;
    context.read<ReportsBloc>().add(widget.eventBuilder(_buildQuery()));
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: (_fromDate != null && _toDate != null)
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
      _loadData();
    }
  }

  void _resetFilters() {
    setState(() {
      _fromDate = null;
      _toDate = null;
      _searchText = '';
      _searchController.clear();
    });
    _loadData();
  }

  Map<String, dynamic> _extractMap(dynamic item) {
    if (item is Map<String, dynamic>) return item;
    if (item is Map) return Map<String, dynamic>.from(item);
    try {
      final dynamic json = (item as dynamic).toJson();
      if (json is Map<String, dynamic>) return json;
      if (json is Map) return Map<String, dynamic>.from(json);
    } catch (_) {}
    return {'Value': item?.toString() ?? ''};
  }

  String _formatHeader(String key) {
    return key
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppStyles.isWebScreen(context);
    final fmtDisplay = DateFormat('dd MMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: Padding(
        padding: EdgeInsets.all(isWeb ? 20 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & Filters
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  widget.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isWeb ? 22 : 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textBlack,
                  ),
                ),
                SizedBox(
                  width: isWeb ? 260 : double.infinity,
                  height: 38,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchText = v.trim()),
                    onSubmitted: (_) => _loadData(),
                    decoration: InputDecoration(
                      hintText: 'Search ${widget.title}...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      filled: true,
                      fillColor: AppColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: AppColors.surfaceSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: AppColors.surfaceSubtle),
                      ),
                    ),
                  ),
                ),
                CommonReportDateFilter(
                  fromDate: _fromDate?.toIso8601String(),
                  toDate: _toDate?.toIso8601String(),
                  formattedFromDate:
                      _fromDate != null ? fmtDisplay.format(_fromDate!) : '',
                  formattedToDate:
                      _toDate != null ? fmtDisplay.format(_toDate!) : '',
                  onTap: _pickDateRange,
                ),
                CommonReportResetButton(onReset: _resetFilters),
                ElevatedButton.icon(
                  onPressed: _loadData,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Refresh'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.surfaceLight,
                    minimumSize: const Size(0, 38),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Body
            Expanded(
              child: BlocBuilder<ReportsBloc, ReportsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final rawItems = widget.itemsSelector(state);
                  final items = rawItems.map(_extractMap).where((row) {
                    if (_searchText.isEmpty) return true;
                    final q = _searchText.toLowerCase();
                    return row.values
                        .any((v) => (v?.toString() ?? '').toLowerCase().contains(q));
                  }).toList();

                  if (items.isEmpty) {
                    return const CommonEmptyState(
                      message: 'No Records Found',
                    );
                  }

                  final columns = items.first.keys
                      .where((k) =>
                          !k.toLowerCase().endsWith('id') ||
                          items.first.keys.length <= 4)
                      .take(8)
                      .toList();
                  final displayColumns =
                      columns.isEmpty ? items.first.keys.take(6).toList() : columns;

                  if (!isWeb) {
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final row = items[index];
                        return Card(
                          color: AppColors.surfaceLight,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: AppColors.silver),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: displayColumns.map((col) {
                                final val = row[col]?.toString() ?? '-';
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 130,
                                        child: Text(
                                          _formatHeader(col),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textGrey3,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          val.isEmpty ? '-' : val,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textBlack,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    );
                  }

                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.silver),
                    ),
                    child: SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            AppColors.primaryBlue.withValues(alpha: 0.08),
                          ),
                          columns: [
                            const DataColumn(label: Text('#')),
                            ...displayColumns.map(
                              (col) => DataColumn(
                                label: Text(
                                  _formatHeader(col),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          rows: List.generate(items.length, (index) {
                            final row = items[index];
                            return DataRow(
                              cells: [
                                DataCell(Text('${index + 1}')),
                                ...displayColumns.map(
                                  (col) => DataCell(
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 220),
                                      child: Text(
                                        (row[col]?.toString() ?? '').isEmpty
                                            ? '-'
                                            : row[col].toString(),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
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
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/leads/lead_search_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/table_cell.dart';

class LeadSearchPage extends StatefulWidget {
  static const String route = RouteNames.leadSearch;

  const LeadSearchPage({super.key});

  @override
  State<LeadSearchPage> createState() => _LeadSearchPageState();
}

class _LeadSearchPageState extends State<LeadSearchPage> {
  final TextEditingController _contactNoController = TextEditingController();

  @override
  void dispose() {
    _contactNoController.dispose();
    super.dispose();
  }

  void _searchLead() {
    context
        .read<LeadSearchBloc>()
        .add(SearchLeadByContactEvent(_contactNoController.text));
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Scaffold(
        body: Center(
          child: Text('Page Not Found'),
        ),
      );
    }

    return BlocBuilder<LeadSearchBloc, LeadSearchState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.surfaceSubtle,
          body: Column(
            children: [
              _buildWebHeader(context),
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.results.isEmpty
                        ? _buildEmptyState()
                        : _buildWebTable(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const CommonEmptyState(message: 'No Leads Found');
  }

  Widget _buildWebHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          const Spacer(),
          Container(
            width: 280,
            height: 38,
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
              controller: _contactNoController,
              textAlignVertical: TextAlignVertical.center,
              onTap: () {
                Future.microtask(() {
                  if (_contactNoController.text.isNotEmpty &&
                      _contactNoController.selection.baseOffset == 0 &&
                      _contactNoController.selection.extentOffset ==
                          _contactNoController.text.length) {
                    _contactNoController.selection = TextSelection.collapsed(
                        offset: _contactNoController.text.length);
                  }
                });
              },
              onSubmitted: (query) => _searchLead(),
              decoration: InputDecoration(
                hintText: 'Search Contact Number...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: AppColors.greyMid,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                suffixIcon: GestureDetector(
                  onTap: _searchLead,
                  child: const Icon(Icons.search,
                      color: AppColors.navy, size: 18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildWebTable(BuildContext context, LeadSearchState state) {
    const tableHeaderHeight = 40.0;
    const rowHeight = 45.0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            height: tableHeaderHeight,
            decoration: const BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                TableWidget(
                  width: 60,
                  alignment: Alignment.center,
                  title: 'SL',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 80,
                  alignment: Alignment.center,
                  title: 'ID',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  flex: 2,
                  title: 'Name',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 120,
                  title: 'Contact',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 120,
                  title: 'Entry Date',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 150,
                  title: 'Status',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 150,
                  title: 'Department',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 150,
                  title: 'Assigned To',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 150,
                  title: 'Follow-up',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  width: 100,
                  title: 'Branch',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
                TableWidget(
                  flex: 3,
                  title: 'Remark',
                  color: AppColors.surfaceLight,
                  fontSize: 13,
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                border: Border.all(color: AppColors.surfaceSubtle!),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: ListView.builder(
                itemCount: state.results.length,
                itemBuilder: (context, index) {
                  final lead = state.results[index];
                  return Container(
                    height: rowHeight,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.surfaceSubtle!),
                      ),
                      color: index % 2 == 0 ? AppColors.surfaceLight : AppColors.surfaceSubtle,
                    ),
                    child: Row(
                      children: [
                        TableWidget(
                          width: 60,
                          alignment: Alignment.center,
                          data: Text('${index + 1}',
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 80,
                          alignment: Alignment.center,
                          data: Text('${lead.customerId}',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                        TableWidget(
                          flex: 2,
                          data: Text(lead.customerName ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 120,
                          data: Text(lead.contactNumber ?? '',
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 120,
                          data: Text(_formatDate(lead.entryDate),
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 150,
                          data: _buildWebStatusBadge(lead.statusName ?? ''),
                        ),
                        TableWidget(
                          width: 150,
                          data: Text(lead.departmentName ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 150,
                          data: Text(lead.toUserName ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 150,
                          data: Text(lead.nextFollowUpDate ?? '',
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          width: 100,
                          data: Text(lead.branchName ?? '',
                              style: const TextStyle(fontSize: 12)),
                        ),
                        TableWidget(
                          flex: 3,
                          data: Text(lead.remark ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebStatusBadge(String status) {
    Color color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Color _getStatusColor(String? status) {
    if (status == null) return AppColors.greyMid;
    final s = status.toLowerCase();
    if (s.contains('sitevisit')) return AppColors.warning;
    if (s.contains('converted')) return AppColors.success;
    if (s.contains('ready')) return AppColors.success;
    if (s.contains('follow')) return AppColors.navy;
    if (s.contains('pending')) return AppColors.error;
    return AppColors.primaryBlue;
  }
}

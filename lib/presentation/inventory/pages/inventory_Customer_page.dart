import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_customer_page.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final settingsProvider =
          context.read<SettingsFormBloc>();
      settingsProvider.searchInventoryCustomerApi('', context);
      settingsProvider.searchInventoryCustomerController.clear();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsFormBloc>();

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
          child: settingsProvider.searchInventoryCustomer.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: settingsProvider.searchInventoryCustomer
                      .asMap()
                      .entries
                      .map((entry) {
                    final i = entry.key;
                    final customer = entry.value;
                    return Column(
                      children: [
                        _buildRow(
                          context: context,
                          index: i,
                          title: customer.customerName,
                          onEdit: () async {
                            await showDialog(
                              barrierDismissible: false,
                              context: context,
                              builder: (_) => AddCustomer(
                                editId: customer.customerId.toString(),
                                isEdit: true,
                                data: customer,
                              ),
                            );
                            if (mounted) {
                              context.read<SettingsFormBloc>()
                                  .searchInventoryCustomerApi('', context);
                            }
                          },
                          onDelete: () => _showDeleteDialog(
                              context, settingsProvider, customer.customerId),
                        ),
                        if (i <
                            settingsProvider.searchInventoryCustomer.length - 1)
                          const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.silver),
                      ],
                    );
                  }).toList(),
                ),
        ),
      ),
    );
  }

  Widget _buildRow({
    required BuildContext context,
    required int index,
    required String title,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    return Container(
      color: index.isEven ? AppColors.surfaceLight : AppColors.surfaceLight,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.navy,
              ),
            ),
          ),
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Edit',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warning,
                ),
              ),
            ),
          if (onDelete != null)
            TextButton(
              onPressed: onDelete,
              style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Delete',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const CommonEmptyState(message: 'No customers found');
  }

  void _showDeleteDialog(
      BuildContext context, SettingsFormBloc provider, int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: const Text('Confirm Delete'),
          content:
              const Text('Are you sure you want to delete this customer?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                provider.deleteInventoryCustomer(context, id);
                Navigator.pop(context);
              },
              child: const Text('Delete',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }
}

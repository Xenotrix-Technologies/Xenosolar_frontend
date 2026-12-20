import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/get_refund_model.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_refund.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';

class RefundCard extends StatelessWidget {
  final RefundData refundData;
  final String customerId;
  const RefundCard({
    super.key,
    required this.refundData,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    final settingsprovider = context.watch<PermissionBloc>().state;

    final refund = refundData;

    return Container(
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
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Refund ID and Actions
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Refund ID: ${refund.refundId ?? 'N/A'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'By: ${refund.byUserName ?? 'N/A'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.greyMid,
                        ),
                      ),
                    ],
                  ),
                ),
                if (settingsprovider.menuIsEditMap[71] == 1)
                  IconButton(
                    onPressed: () {
                      try {
                        if (context.mounted) {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return RefundCreationWidget(
                                recieptId: refund.refundId?.toString() ?? '0',
                                isEdit: true,
                                customerId: customerId,
                              );
                            },
                          );
                        }
                      } catch (e) {
                        print('Error opening refund edit dialog: $e');
                      }
                    },
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (settingsprovider.menuIsDeleteMap[71] == 1)
                  IconButton(
                    onPressed: () {
                      try {
                        if (context.mounted) {
                          showConfirmationDialog(
                            isLoading: customerDetailsProvider.isActionLoading,
                            context: context,
                            title: 'Confirm Deletion',
                            content:
                                'Are you sure you want to delete this Refund?',
                            onCancel: () {
                              try {
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              } catch (e) {
                                print('Error closing dialog: $e');
                              }
                            },
                            onConfirm: () {
                              try {
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              } catch (e) {
                                print('Error closing dialog: $e');
                              }
                            },
                            confirmButtonText: 'Delete',
                            confirmButtonColor: AppColors.error,
                          );
                        }
                      } catch (e) {
                        print('Error opening confirmation dialog: $e');
                      }
                    },
                    icon: Icon(
                      Icons.delete,
                      color: AppColors.textRed,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            // Basic Details Section
            Text(
              'Basic Details',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            _buildDetailRow('Electrical Section', refund.electricalSection),
            _buildDetailRow('Place', refund.place),
            _buildDetailRow('Consumer Number', refund.consumerNumber),
            _buildDetailRow('KW Capacity', refund.kwCapacity),
            const SizedBox(height: 12),
            // Account Details Section
            Text(
              'Account Details',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            _buildDetailRow('Account Holder', refund.accountHolderName),
            _buildDetailRow('Account Number', refund.accountNumber),
            _buildDetailRow('Bank Name', refund.bankName),
            _buildDetailRow('IFSC Code', refund.ifscCode),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.greyMid,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.ink,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

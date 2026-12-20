import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_model.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';

class PaymentCard extends StatelessWidget {
  final PaymentModel payment;
  final String customerId;

  const PaymentCard({
    super.key,
    required this.payment,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    final permState = context.watch<PermissionBloc>().state;

    // Parse description to extract mode if formatted as "Mode - Description"
    String mode = payment.paymentModeName ?? "Unknown";
    String description = payment.description ?? "";

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: AppColors.greyMid.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM dd, yyyy')
                      .format(DateTime.parse(payment.date.toString())),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  'Rs ${payment.payingAmount}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.appViolet,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.payment, size: 16, color: AppColors.greyMid),
                const SizedBox(width: 4),
                Text(
                  "Mode: $mode",
                  style: const TextStyle(color: AppColors.ink),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.description_outlined,
                    size: 16, color: AppColors.greyMid),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    description,
                    style: const TextStyle(color: AppColors.greyMid),
                  ),
                ),
                if (permState.menuIsDeleteMap[70] ==
                    1) // Assuming same permission as Payment Schedule for now
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      showConfirmationDialog(
                        isLoading: customerDetailsProvider.isActionLoading,
                        context: context,
                        title: 'Confirm Deletion',
                        content:
                            'Are you sure you want to delete this Payment?',
                        onCancel: () {
                          Navigator.of(context).pop();
                        },
                        onConfirm: () {
                          context.read<CustomerDetailsBloc>().add(
                              DeleteCustomerPaymentEvent(
                                  payment.paymentId.toString(), customerId));
                          Navigator.of(context).pop();
                        },
                        confirmButtonText: 'Delete',
                        confirmButtonColor: AppColors.error,
                      );
                    },
                    icon: Icon(
                      Icons.delete,
                      size: 20,
                      color: AppColors.textRed,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_expense.dart';

class ExpenseCard extends StatelessWidget {
  final ExpenseModel expense;
  final String customerId;

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;

    String type = expense.expenseTypeName ?? "Unknown";
    String description = expense.description ?? "";
    String dateStr = expense.entryDate ?? DateTime.now().toString();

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
                  DateFormat('MMM dd, yyyy').format(DateTime.parse(dateStr)),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  'Rs ${expense.amount}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.category_outlined,
                    size: 16, color: AppColors.greyMid),
                const SizedBox(width: 4),
                Text(
                  "Type: $type",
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (context.watch<PermissionBloc>().state.menuIsEditMap[48] == 1)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return AddExpenseWidget(
                                expenseId:
                                    expense.expenseManagementId.toString(),
                                isEdit: true,
                                customerId: customerId,
                              );
                            },
                          );
                        },
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: AppColors.navy,
                        ),
                      ),
                    if (context.watch<PermissionBloc>().state.menuIsDeleteMap[48] == 1)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          showConfirmationDialog(
                            isLoading: customerDetailsProvider.isActionLoading,
                            context: context,
                            title: 'Confirm Deletion',
                            content:
                                'Are you sure you want to delete this Expense?',
                            onCancel: () {
                              Navigator.of(context).pop();
                            },
                            onConfirm: () {
                              context.read<CustomerDetailsBloc>().add(
                                  DeleteCustomerExpenseEvent(
                                      expense.expenseManagementId.toString(),
                                      customerId));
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
          ],
        ),
      ),
    );
  }
}

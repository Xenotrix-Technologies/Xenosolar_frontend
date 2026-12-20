import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/reciept_list_model.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_reciept.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';

class ReceiptCard extends StatelessWidget {
  final ReceiptListModel reciept;
  final String customerId;
  const ReceiptCard({
    super.key,
    required this.reciept,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    final settingsprovider = context.watch<PermissionBloc>().state;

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
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8.0),
            Row(
              children: [
                Image.asset(
                  'assets/images/task-02.png',
                  width: 16,
                  height: 16,
                ),
                const SizedBox(
                  width: 5,
                ),
                Text(reciept.description,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, color: AppColors.greyMid)),
              ],
            ),
            const SizedBox(height: 8.0),
            AppStyles.isWebScreen(context)
                ? Row(
                    children: [
                      Text('Rs ${reciept.amount}'),
                      const SizedBox(
                        width: 15,
                      ),
                      const Spacer(),
                      if (settingsprovider.menuIsEditMap[18] == 1)
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return RecieptCreationWidget(
                                    recieptId: reciept.receiptId.toString(),
                                    isEdit: true,
                                    customerId: customerId);
                              },
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      if (settingsprovider.menuIsDeleteMap[18] == 1)
                        IconButton(
                            onPressed: () {
                              showConfirmationDialog(
                                isLoading:
                                    customerDetailsProvider.isActionLoading,
                                context: context,
                                title: 'Confirm Deletion',
                                content:
                                    'Are you sure you want to delete this Receipt?',
                                onCancel: () {
                                  Navigator.of(context).pop();
                                },
                                onConfirm: () {
                                  context.read<CustomerDetailsBloc>().add(
                                      DeleteCustomerReceiptEvent(
                                          reciept.receiptId.toString(),
                                          customerId));
                                  Navigator.of(context).pop();
                                },
                                confirmButtonText: 'Delete',
                                confirmButtonColor: AppColors.error,
                              );
                            },
                            icon: Icon(
                              Icons.delete,
                              color: AppColors.textRed,
                            )),
                      Text(
                        reciept.entryDate != 'null' &&
                                reciept.entryDate.isNotEmpty
                            ? 'Posted On : ${DateFormat('MMM dd, yyyy').format(DateTime.parse(reciept.entryDate))}'
                            : 'Posted On : ',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      const Icon(
                        Icons.navigate_next_outlined,
                        color: AppColors.greyMid,
                        size: 30,
                      )
                    ],
                  )
                : Wrap(
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Rs ${reciept.amount}'),
                      const SizedBox(
                        width: 15,
                      ),
                      if (settingsprovider.menuIsEditMap[18] == 1)
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return RecieptCreationWidget(
                                    recieptId: reciept.receiptId.toString(),
                                    isEdit: true,
                                    customerId: customerId);
                              },
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      if (settingsprovider.menuIsDeleteMap[18] == 1)
                        IconButton(
                            onPressed: () {
                              showConfirmationDialog(
                                isLoading:
                                    customerDetailsProvider.isActionLoading,
                                context: context,
                                title: 'Confirm Deletion',
                                content:
                                    'Are you sure you want to delete this Receipt?',
                                onCancel: () {
                                  Navigator.of(context).pop();
                                },
                                onConfirm: () {
                                  context.read<CustomerDetailsBloc>().add(
                                      DeleteCustomerReceiptEvent(
                                          reciept.receiptId.toString(),
                                          customerId));
                                  Navigator.of(context).pop();
                                },
                                confirmButtonText: 'Delete',
                                confirmButtonColor: AppColors.error,
                              );
                            },
                            icon: Icon(
                              Icons.delete,
                              color: AppColors.textRed,
                            )),
                      Text(
                        reciept.entryDate != 'null' &&
                                reciept.entryDate.isNotEmpty
                            ? 'Posted On : ${DateFormat('MMM dd, yyyy').format(DateTime.parse(reciept.entryDate))}'
                            : 'Posted On : ',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      const Icon(
                        Icons.navigate_next_outlined,
                        color: AppColors.greyMid,
                        size: 30,
                      )
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

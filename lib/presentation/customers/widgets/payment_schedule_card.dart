import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/payment_schedule_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_schedule_model.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_payment_schedule.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';

class PaymentScheduleCard extends StatelessWidget {
  final PaymentScheduleModel schedule;
  final String customerId;
  const PaymentScheduleCard({
    super.key,
    required this.schedule,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final paymentScheduleProvider =
        context.watch<PaymentScheduleBloc>().state;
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
                const Icon(Icons.description_outlined,
                    size: 16, color: AppColors.greyMid),
                const SizedBox(
                  width: 5,
                ),
                Text(schedule.description,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, color: AppColors.greyMid)),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                Text('Rs ${schedule.amount}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const Spacer(),
                if (settingsprovider.menuIsEditMap[70] == 1)
                  IconButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return AddPaymentScheduleWidget(
                              scheduleId: schedule.paymentScheduleId.toString(),
                              isEdit: true,
                              customerId: customerId);
                        },
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                  ),
                if (settingsprovider.menuIsDeleteMap[70] == 1)
                  IconButton(
                      onPressed: () {
                        showConfirmationDialog(
                          isLoading: paymentScheduleProvider.isLoading,
                          context: context,
                          title: 'Confirm Deletion',
                          content:
                              'Are you sure you want to delete this Payment Schedule?',
                          onCancel: () {
                            Navigator.of(context).pop();
                          },
                          onConfirm: () {
                            context.read<PaymentScheduleBloc>().add(
                                DeletePaymentScheduleEvent(
                                    schedule.paymentScheduleId.toString(),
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
                  schedule.scheduleDate != 'null' &&
                          schedule.scheduleDate.isNotEmpty
                      ? 'Schedule Date : ${DateFormat('MMM dd, yyyy').format(DateTime.parse(schedule.scheduleDate))}'
                      : 'Schedule Date : ',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

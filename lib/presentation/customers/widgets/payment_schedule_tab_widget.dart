import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/payment_schedule_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_payment_schedule.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/payment_schedule_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/common_empty_state.dart';

class PaymentScheduleTabWidget extends StatefulWidget {
  final String customerId;
  const PaymentScheduleTabWidget({super.key, required this.customerId});

  @override
  State<PaymentScheduleTabWidget> createState() =>
      _PaymentScheduleTabWidgetState();
}

class _PaymentScheduleTabWidgetState extends State<PaymentScheduleTabWidget> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<PaymentScheduleBloc>()
          .add(LoadPaymentSchedulesEvent(widget.customerId));
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final paymentScheduleProvider =
        context.watch<PaymentScheduleBloc>().state;
    final settingsProvider = context.watch<PermissionBloc>().state;

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Payment Schedule',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  if (settingsProvider.menuIsSaveMap[70] == 1)
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return AddPaymentScheduleWidget(
                                scheduleId: '0',
                                isEdit: false,
                                customerId: widget.customerId);
                          },
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryBlue,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondaryBlue.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: AppColors.surfaceLight,
                          size: 26,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: paymentScheduleProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : paymentScheduleProvider.schedules.isEmpty
                        ? const CommonEmptyState(message: 'No Payment Schedules found')
                        : ListView.builder(
                            itemCount: paymentScheduleProvider
                                .schedules.length,
                            itemBuilder: (context, index) {
                              var schedule = paymentScheduleProvider
                                  .schedules[index];
                              return PaymentScheduleCard(
                                schedule: schedule,
                                customerId: widget.customerId,
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

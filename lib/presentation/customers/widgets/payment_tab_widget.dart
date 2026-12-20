import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/payment_card.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_payment_widget.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentTabWidget extends StatefulWidget {
  final String customerId;
  const PaymentTabWidget({super.key, required this.customerId});

  @override
  State<PaymentTabWidget> createState() => _PaymentTabWidgetState();
}

class _PaymentTabWidgetState extends State<PaymentTabWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerPaymentsEvent(widget.customerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;

    // Filter logic if needed, but for now we show all "receipts" as payments
    // If we wanted to distinguish between "Receipt" and "Payment" strictly, we might need a dedicated flag in the backend or unique description prefix.
    // For this task, we assume all receipts shown here are payments.

    return Scaffold(
      backgroundColor: AppColors.surfaceSubtle,
      body: customerDetailsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payments',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      if (context.read<PermissionBloc>().state
                              .menuIsSaveMap[81] ==
                          1)
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AddPaymentWidget(
                                customerId: widget.customerId,
                              ),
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
                ),
                Expanded(
                  child: customerDetailsProvider.paymentList.isEmpty
                      ? const Center(
                          child: Text(
                            "No payments found",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.greyMid,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: customerDetailsProvider.paymentList.length,
                          itemBuilder: (context, index) {
                            final payment =
                                customerDetailsProvider.paymentList[index];
                            return PaymentCard(
                              payment: payment,
                              customerId: widget.customerId,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_refund.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/refund_card.dart';

class RefundFormPage extends StatefulWidget {
  String customerId;

  RefundFormPage(this.customerId, {super.key});

  @override
  State<RefundFormPage> createState() => _RefundFormPageState();
}

class _RefundFormPageState extends State<RefundFormPage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerRefundsEvent(widget.customerId.toString()));
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<PermissionBloc>().state;
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  const Spacer(),
                  if (settingsProvider.menuIsSaveMap[71] == 1)
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<CustomerDetailsBloc>().add(
                            SetCustomerDetailsIdEvent(
                                int.tryParse(widget.customerId) ?? 0));
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return RefundCreationWidget(
                                recieptId: '0',
                                isEdit: false,
                                customerId: widget.customerId);
                          },
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Refund Form'),
                      style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), 
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.surfaceLight,
                        padding: AppStyles.isWebScreen(context)
                            ? const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12)
                            : const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 0),
                      ),
                    ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: customerDetailsProvider.refundList.length,
                  itemBuilder: (context, index) {
                    final refundData =
                        customerDetailsProvider.refundList[index];
                    return GestureDetector(
                      onTap: () {},
                      child: RefundCard(
                          refundData: refundData,
                          customerId: widget.customerId),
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

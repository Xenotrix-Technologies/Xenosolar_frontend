import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/custom_app_bar_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_textfield_widget_mobile.dart';

class AddPaymentPhone extends StatefulWidget {
  final bool isEdit;
  final String customerId;
  final String invoiceId;
  const AddPaymentPhone(
      {super.key,
      required this.invoiceId,
      required this.isEdit,
      required this.customerId});

  @override
  State<AddPaymentPhone> createState() => _AddPaymentPhoneState();
}

class _AddPaymentPhoneState extends State<AddPaymentPhone> {
  final TextEditingController _invoiceDescriptionController =
      TextEditingController();
  final TextEditingController _invoiceAmountController =
      TextEditingController();
  late FocusNode _leadNameFocusNode;
  late FocusNode statusNode;
  late FocusNode complaintNode;

  @override
  void initState() {
    _leadNameFocusNode = FocusNode();
    statusNode = FocusNode();
    complaintNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _leadNameFocusNode.requestFocus();
    });
    super.initState();
  }

  // @override
  // void dispose() {
  //   _leadNameFocusNode.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    // final leadProvider = context.watch<LeadsBloc>().state;
    // final dropDownProvider = context.watch<DropdownBloc>().state;
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: CustomAppBarWidget(
        title: widget.isEdit ? 'Edit Invoice' : 'Add Invoice',
        onLeadingPressed: () {
          Navigator.of(context).pop();
        },
        onSavePressed: () async {
          if (_invoiceAmountController.text.isNotEmpty) {
            context.read<CustomerDetailsBloc>().add(
                  SaveCustomerInvoiceEvent(
                    widget.customerId,
                    {
                      'Invoice_Id': int.tryParse(widget.invoiceId) ?? 0,
                      'Customer_Id': int.tryParse(widget.customerId) ?? 0,
                      'Description': _invoiceDescriptionController.text,
                      'Amount':
                          double.tryParse(_invoiceAmountController.text) ?? 0.0,
                    },
                  ),
                );
            if (widget.isEdit) {
              Navigator.pop(context);
            }
          } else {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text(
                    'Cannot save',
                    style: TextStyle(
                      color: AppColors.appViolet,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: const Text(
                    'Missing Details',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 16,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'OK',
                        style: TextStyle(
                          color: AppColors.appViolet,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          }
        },
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ListView(
          shrinkWrap: true,
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     RichText(
            //       text: TextSpan(
            //         style: GoogleFonts.plusJakartaSans(
            //           color: AppColors.textBlack,
            //           fontSize: 14,
            //           fontWeight: FontWeight.w600,
            //         ),
            //         children: [
            //           TextSpan(
            //             text: widget.isEdit ? 'Edit Reciept' : 'Add Reciept',
            //           ),
            //         ],
            //       ),
            //     ),
            //     InkWell(
            //       onTap: () {
            //         Navigator.of(context).pop();
            //       },
            //       child: Icon(
            //         Icons.close,
            //         color: AppColors.textGrey4,
            //         size: 18,
            //       ),
            //     )
            //   ],
            // ),
            // const SizedBox(height: 16.0),
            CustomTextfieldWidgetMobile(
              focusNode: FocusNode(),
              readOnly: false,
              controller: _invoiceDescriptionController,
              labelText: 'Invoice Title',
            ),
            const SizedBox(height: 16.0),
            CustomTextfieldWidgetMobile(
              focusNode: FocusNode(),
              keyBoardType: TextInputType.number,
              readOnly: false,
              controller: _invoiceAmountController,
              labelText: 'Amount',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            // SizedBox(height: 20),
            // SizedBox(
            //   height: 38,
            //   child: CustomElevatedButton(
            //     textSize: 14,
            //     radius: 4,
            //     isLoading: leadProvider.isSavingFollowup,
            //     buttonText: widget.isEdit ? 'Edit Receipt' : 'Add Receipt',
            //     onPressed: () async {
            //       if (customerDetailsProvider
            //           .recieptAmountController.text.isNotEmpty) {
            //         await customerDetailsProvider.saveReciept(
            //             widget.recieptId, widget.customerId, context);
            //         if (widget.isEdit) {
            //           Navigator.pop(context);
            //         }
            //       } else {
            //         showDialog(
            //           context: context,
            //           builder: (BuildContext context) {
            //             return AlertDialog(
            //               title: Text(
            //                 'Cannot save',
            //                 style: TextStyle(
            //                   color: AppColors.appViolet,
            //                   fontWeight: FontWeight.bold,
            //                 ),
            //               ),
            //               content: const Text(
            //                 'Missing Details',
            //                 style: TextStyle(
            //                   color: AppColors.ink,
            //                   fontSize: 16,
            //                 ),
            //               ),
            //               shape: RoundedRectangleBorder(
            //                 borderRadius: BorderRadius.circular(4),
            //               ),
            //               actions: [
            //                 TextButton(
            //                   onPressed: () {
            //                     Navigator.pop(context);
            //                   },
            //                   child: Text(
            //                     'OK',
            //                     style: TextStyle(
            //                       color: AppColors.appViolet,
            //                       fontWeight: FontWeight.bold,
            //                       fontSize: 16,
            //                     ),
            //                   ),
            //                 ),
            //               ],
            //             );
            //           },
            //         );
            //       }
            //     },
            //     backgroundColor: AppColors.appViolet,
            //     borderColor: AppColors.appViolet,
            //     textColor: AppColors.whiteColor,
            //   ),
            // ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

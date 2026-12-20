import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class RefundCreationWidget extends StatefulWidget {
  final bool isEdit;
  final String customerId;
  final String recieptId;
  const RefundCreationWidget(
      {super.key,
      required this.recieptId,
      required this.isEdit,
      required this.customerId});

  @override
  State<RefundCreationWidget> createState() => _RefundCreationWidgetState();
}

class _RefundCreationWidgetState extends State<RefundCreationWidget> {
  final TextEditingController _electricalSectionController =
      TextEditingController();
  final TextEditingController _electricalSectionPlaceController =
      TextEditingController();
  final TextEditingController _consumerNumberController =
      TextEditingController();
  final TextEditingController _kwCapacityController = TextEditingController();
  final TextEditingController _accountNameController = TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();

  @override
  void dispose() {
    _electricalSectionController.dispose();
    _electricalSectionPlaceController.dispose();
    _consumerNumberController.dispose();
    _kwCapacityController.dispose();
    _accountNameController.dispose();
    _accountNumberController.dispose();
    _bankNameController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      backgroundColor: AppColors.surfaceLight,
      title: Row(
        children: [
          Text(
            widget.isEdit ? 'Edit Refund Form' : 'Add Refund Form',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
          const Spacer(),
          IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.close))
        ],
      ),
      content: Container(
        color: AppColors.surfaceLight,
        width: AppStyles.isWebScreen(context)
            ? MediaQuery.of(context).size.width / 2
            : MediaQuery.of(context).size.width,
        // height: MediaQuery.sizeOf(context).height / 1.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Basic details',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey1,
              ),
            ),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _electricalSectionController,
                hintText: 'Electrical section*',
                labelText: '',
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _electricalSectionPlaceController,
                hintText: 'Place*',
                labelText: '',
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _consumerNumberController,
                hintText: 'Consumer Number*',
                labelText: '',
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _kwCapacityController,
                hintText: 'KW Capacity*',
                labelText: '',
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            Text(
              'Account details',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey1,
              ),
            ),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _accountNameController,
                hintText: 'Account Holds Name*',
                labelText: '',
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _accountNumberController,
                hintText: 'Acoount Number*',
                labelText: '',
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _bankNameController,
                hintText: 'Bank Name*',
                labelText: '',
                keyboardType: TextInputType.number),
            const SizedBox(height: 16.0),
            CustomTextField(
                readOnly: false,
                height: 54,
                controller: _ifscController,
                hintText: 'IFSC Code*',
                labelText: '',
                keyboardType: TextInputType.text),
          ],
        ),
      ),
      actions: [
        CustomElevatedButton(
          buttonText: 'Cancel',
          onPressed: () {
            Navigator.of(context).pop();
          },
          backgroundColor: AppColors.whiteColor,
          borderColor: AppColors.appViolet,
          textColor: AppColors.appViolet,
        ),
        CustomElevatedButton(
          buttonText: 'Save11',
          onPressed: () async {
            if (_ifscController.text.isNotEmpty &&
                _electricalSectionController.text.isNotEmpty &&
                _electricalSectionPlaceController.text.isNotEmpty &&
                _consumerNumberController.text.isNotEmpty &&
                _kwCapacityController.text.isNotEmpty &&
                _accountNameController.text.isNotEmpty &&
                _accountNumberController.text.isNotEmpty &&
                _bankNameController.text.isNotEmpty) {
              context.read<CustomerDetailsBloc>().add(
                    SaveCustomerRefundEvent(
                      widget.customerId,
                      {
                        'Refund_Id': int.tryParse(widget.recieptId) ?? 0,
                        'Customer_Id': int.tryParse(widget.customerId) ?? 0,
                        'Electrical_Section': _electricalSectionController.text,
                        'Place': _electricalSectionPlaceController.text,
                        'Consumer_Number': _consumerNumberController.text,
                        'KW_Capacity': _kwCapacityController.text,
                        'Account_Holder_Name': _accountNameController.text,
                        'Account_Number': _accountNumberController.text,
                        'Bank_Name': _bankNameController.text,
                        'IFSC_Code': _ifscController.text,
                      },
                    ),
                  );
              Navigator.of(context).pop();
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
          backgroundColor: AppColors.appViolet,
          borderColor: AppColors.appViolet,
          textColor: AppColors.whiteColor,
        ),
      ],
    );
  }
}

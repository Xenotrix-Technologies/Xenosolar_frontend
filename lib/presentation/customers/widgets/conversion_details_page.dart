import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/models/conversion_model.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/task_label_widget.dart';

class ConversionDetailsPage extends StatelessWidget {
  final String customerId;
  final ConversionModel conversionModel;
  bool showEdit;
  ConversionDetailsPage({
    super.key,
    required this.customerId,
    this.showEdit = true,
    required this.conversionModel,
  });

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    return AlertDialog(
      backgroundColor: AppColors.surfaceLight,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Conversion Details',
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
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
          const SizedBox(height: 8),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            color: AppColors.surfaceLight,
            width: AppStyles.isWebScreen(context)
                ? MediaQuery.of(context).size.width / 2
                : MediaQuery.of(context).size.width,
            height: MediaQuery.sizeOf(context).height / 1.5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const SizedBox(height: 5),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExpansionTile(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        title: Text(
                          'Conversion Details',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textGrey3,
                          ),
                        ),
                        tilePadding: EdgeInsets.zero,
                        initiallyExpanded: true,
                        children: [
                          // TaskLabelValue(
                          //   colorUser: AppColors.grey,
                          //   isAssignee: true,
                          //   label: 'Customer',
                          //   value: customerDetailsProvider
                          //       .serviceDetails[0].serviceDate
                          //       .toString(),
                          // ),
                          // const SizedBox(height: 16),
                          Row(
                            children: [
                              SizedBox(
                                  width: 120,
                                  child: Text(
                                    'Status',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.textGrey4,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  )),
                              const SizedBox(width: 12),
                              Text(
                                conversionModel.statusName,
                                style: TextStyle(
                                    color: conversionModel.statusName ==
                                            "Converted"
                                        ? AppColors.success
                                        : conversionModel.statusName ==
                                                "Pending"
                                            ? AppColors.warning
                                            : AppColors.error),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TaskLabelValue(
                            colorUser: AppColors.grey,
                            label: 'Creation Date',
                            value: DateFormat('MMM dd, yyyy').format(
                                DateTime.parse(
                                    conversionModel.creationDate.toString())),
                          ),
                          const SizedBox(height: 16),

                          TaskLabelValue(
                            colorUser: AppColors.grey,
                            label: 'Customer Name',
                            // value: customerDetailsProvider
                            //     .serviceDetails[0].createDate
                            //     .toString(),
                            value: conversionModel.customerName,
                          ),
                          const SizedBox(height: 16),
                          TaskLabelValue(
                            colorUser: AppColors.grey,
                            label: 'Enquiry For',
                            value: conversionModel.enquiryForName,
                          ),
                          const SizedBox(height: 16),
                          TaskLabelValue(
                            colorUser: AppColors.grey,
                            label: 'Conversion by',
                            value: conversionModel.registerdBy,
                          ),
                          const SizedBox(height: 16),
                          TaskLabelValue(
                            colorUser: AppColors.grey,
                            label: 'Conversion date',
                            value: DateFormat('MMM dd, yyyy').format(
                                DateTime.parse(
                                    conversionModel.registeredDate.toString())),
                          ),
                          const SizedBox(height: 16),
                          // TaskLabelValue(
                          //   colorUser: AppColors.grey,
                          //   label: 'Description',
                          //   value: conversionModel.customerName,
                          // ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      // If the date is not empty and valid
      if (date.isNotEmpty) {
        DateTime parsedDate =
            DateTime.parse(date); // Parse the string into DateTime
        return DateFormat('dd MMM yyyy')
            .format(parsedDate); // Format into dd MMM yyyy format
      } else {
        return ''; // Return empty string if no date is provided
      }
    } catch (e) {
      return ''; // Return empty string in case of invalid date format
    }
  }
}

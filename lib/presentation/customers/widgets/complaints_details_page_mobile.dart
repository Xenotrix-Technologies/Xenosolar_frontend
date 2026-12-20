import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/serive_report_model.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_complaint_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/expanded_text_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/pop_menu_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_widget.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';

class ComplaintsDetailsPageMobile extends StatefulWidget {
  static String route = '/complaintsDetailsPage/';
  ServiceReportModel service;
  ComplaintsDetailsPageMobile({super.key, required this.service});

  @override
  State<ComplaintsDetailsPageMobile> createState() =>
      _ComplaintsDetailsPageMobileState();
}

class _ComplaintsDetailsPageMobileState
    extends State<ComplaintsDetailsPageMobile> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<CustomerDetailsBloc>()
          .add(LoadServiceDetailsEvent(widget.service.serviceId.toString()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    final settingsprovider = context.watch<SettingsBloc>().state;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        leadingWidth: 40,
        leading: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            onPressed: () {
              context.pop();
            },
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.textGrey4,
            ),
            iconSize: 24,
          ),
        ),
        title: Text(
          'Complaint details',
          style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textBlack),
        ),
        actions: [
          if (context.read<PermissionBloc>().state.menuIsDeleteMap[14] == 1)
            CustomPopMenuButtonWidget(
              onOptionSelected: (PopupMenuOptions option) async {
                // Add async keyword here
                switch (option) {
                  case PopupMenuOptions.edit:
                    context.read<CustomerDetailsBloc>().add(
                        SetCustomerDetailsIdEvent(int.tryParse(
                                widget.service.customerId.toString()) ??
                            0));
                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) {
                        return AddComplaintMobile(
                            taskId: widget.service.serviceId.toString(),
                            isEdit: true,
                            customerId: widget.service.customerId.toString());
                      },
                    ));
                    // showModalBottomSheet(
                    //   context: context,
                    //   isScrollControlled: true,
                    //   showDragHandle: false,
                    //   isDismissible: false,
                    //   backgroundColor: AppColors.transparent,
                    //   builder: (BuildContext context) {
                    //     return Padding(
                    //       padding: EdgeInsets.only(
                    //           bottom: MediaQuery.of(context).viewInsets.bottom),
                    //       child: Wrap(
                    //         children: [
                    //           AddComplaintMobile(
                    //               taskId: widget.service.serviceId.toString(),
                    //               isEdit: true,
                    //               customerId:
                    //                   widget.service.customerId.toString()),
                    //         ],
                    //       ),
                    //     );
                    //   },
                    // );
                    break;
                  case PopupMenuOptions.delete:
                    showConfirmationDialog(
                      isLoading: customerDetailsProvider.isActionLoading,
                      context: context,
                      title: 'Confirm Deletion',
                      content:
                          'Are you sure you want to delete this complaint?',
                      onCancel: () {
                        Navigator.of(context).pop();
                      },
                      onConfirm: () {
                        context.read<CustomerDetailsBloc>().add(
                            DeleteCustomerServiceEvent(
                                widget.service.serviceId.toString(),
                                widget.service.customerId.toString()));
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                      confirmButtonText: 'Delete',
                      confirmButtonColor: AppColors.error,
                    );
                    break;
                }
              },
            ),
        ],
      ),
      body: customerDetailsProvider.serviceDetails.isEmpty
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                            height: 22,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: StatusUtils.getStatusMobileColor(
                                      customerDetailsProvider
                                          .serviceDetails[0].serviceStatusName)
                                  .withValues(alpha: .1),
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 2),
                                child: Text(
                                  customerDetailsProvider
                                      .serviceDetails[0].serviceStatusName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: StatusUtils.getStatusMobileColor(
                                        customerDetailsProvider
                                            .serviceDetails[0]
                                            .serviceStatusName),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      width: MediaQuery.sizeOf(context).width,
                      decoration: BoxDecoration(color: AppColors.whiteColor),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                  height: 34,
                                  width: 3,
                                  decoration: BoxDecoration(
                                      color: StatusUtils.getStatusMobileColor(
                                          customerDetailsProvider
                                              .serviceDetails[0]
                                              .serviceStatusName),
                                      borderRadius: BorderRadius.circular(4))),
                              const SizedBox(
                                width: 8,
                              ),
                              const SizedBox(
                                width: 4,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customerDetailsProvider
                                        .serviceDetails[0].serviceTypeName,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textGrey4),
                                  ),
                                  Text(
                                    customerDetailsProvider
                                        .serviceDetails[0].serviceName,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textBlack),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 12,
                          ),
                          customerDetailsProvider
                                  .serviceDetails[0].description.isNotEmpty
                              ? Align(
                                  alignment: Alignment.topLeft,
                                  child: ExpandableText(
                                    text: customerDetailsProvider
                                        .serviceDetails[0].description,
                                    maxLines: 2,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textGrey3),
                                  ),
                                )
                              : const SizedBox(),
                          customerDetailsProvider
                                  .serviceDetails[0].description.isNotEmpty
                              ? const SizedBox(
                                  height: 12,
                                )
                              : const SizedBox(),
                          CustomText(
                            "Total Amount",
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            color: AppColors.textGrey4,
                          ),
                          CustomText(
                            "₹${customerDetailsProvider.serviceDetails[0].amount}",
                            fontWeight: FontWeight.w600,
                            color: AppColors.textBlack,
                            fontSize: 16,
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textGrey3.withValues(alpha: .7)),
                              children: [
                                const TextSpan(
                                  text: "Created by ",
                                ),
                                TextSpan(
                                  text:
                                      "${customerDetailsProvider.serviceDetails[0].createdBy}",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textGrey3),
                                ),
                                const TextSpan(
                                  text: " on ",
                                ),
                                TextSpan(
                                  text: customerDetailsProvider
                                      .serviceDetails[0].createDate
                                      .toMonthDayYearFormat(),
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textGrey3),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

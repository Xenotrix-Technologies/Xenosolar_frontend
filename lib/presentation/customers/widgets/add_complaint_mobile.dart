import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/custom_app_bar_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/auto_complete_textfield.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_textfield_widget_mobile.dart';

class AddComplaintMobile extends StatefulWidget {
  bool isEdit;
  String customerId;
  String taskId;
  AddComplaintMobile(
      {super.key,
      required this.taskId,
      required this.isEdit,
      required this.customerId});

  @override
  State<AddComplaintMobile> createState() => _AddComplaintMobileState();
}

class _AddComplaintMobileState extends State<AddComplaintMobile> {
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _serviceController = TextEditingController();
  final TextEditingController _serviceAmountController =
      TextEditingController();
  final TextEditingController _taskDescriptionController =
      TextEditingController();
  final TextEditingController _serviceStatusNameController =
      TextEditingController();
  int? _selectedServiceStatus = 1;
  int? _selectedServiceTypeId = 1;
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
    final leadProvider = context.watch<LeadsBloc>().state;
    final dropDownProvider = context.watch<DropDownBloc>().state;
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: CustomAppBarWidget(
        title: widget.isEdit ? 'Edit Complaint' : 'Add Complaint',
        isEdit: widget.isEdit,
        onLeadingPressed: () {
          Navigator.pop(context);
        },
        onSavePressed: () async {
          if (_serviceTypeController.text.isNotEmpty &&
              _serviceController.text.isNotEmpty) {
            context.read<CustomerDetailsBloc>().add(
                  SaveCustomerServiceEvent(
                    widget.customerId,
                    {
                      'Service_Id': int.tryParse(widget.taskId) ?? 0,
                      'Customer_Id': int.tryParse(widget.customerId) ?? 0,
                      'Service_Type_Id': _selectedServiceTypeId ?? 1,
                      'Service_Type_Name': _serviceTypeController.text,
                      'Service_Status_Id': _selectedServiceStatus ?? 1,
                      'Service_Status_Name':
                          _selectedServiceStatus == 2 ? 'Completed' : 'Pending',
                      'Service_Name': _serviceController.text,
                      'Amount': _serviceAmountController.text,
                      'Description': _taskDescriptionController.text,
                    },
                  ),
                );
            Navigator.pop(context);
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: ListView(
          shrinkWrap: true,
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isEdit)
              CustomAutocomplete<int>(
                focusNode: statusNode,
                showOptionsOnTap: true,
                optionsViewOpenDirection: OptionsViewOpenDirection.down,
                items: const [1, 2],
                displayStringFunction: (model) =>
                    model == 1 ? 'Pending' : 'Completed',
                defaultText: _selectedServiceStatus == 1
                    ? 'Pending'
                    : 'Completed',
                labelText: 'Choose Status',
                controller: _serviceStatusNameController,
                onSelected: (int selectedStatus) {
                  setState(() {
                    _selectedServiceStatus = selectedStatus;
                    _serviceStatusNameController.text =
                        selectedStatus == 1 ? 'Pending' : 'Completed';
                  });
                },
                onChanged: (value) {},
              ),
            if (widget.isEdit) const SizedBox(height: 16.0),
            CustomAutocomplete<int>(
              focusNode: complaintNode,
              showOptionsOnTap: true,
              optionsViewOpenDirection: OptionsViewOpenDirection.down,
              items: const [1, 2],
              displayStringFunction: (model) => model == 1 ? 'Paid' : 'Free',
              defaultText: _selectedServiceTypeId == 1
                  ? 'Paid'
                  : 'Free',
              labelText: 'Complaint Type',
              controller: _serviceTypeController,
              onSelected: (int selectedType) {
                setState(() {
                  _selectedServiceTypeId = selectedType;
                  _serviceTypeController.text =
                      selectedType == 1 ? 'Paid' : 'Free';
                });
              },
              onChanged: (value) {},
            ),
            const SizedBox(height: 16.0),
            CustomTextfieldWidgetMobile(
              focusNode: FocusNode(),
              readOnly: false,
              controller: _serviceController,
              labelText: 'Complaint',
            ),
            const SizedBox(height: 16.0),
            CustomTextfieldWidgetMobile(
              focusNode: FocusNode(),
              readOnly: false,
              controller: _serviceAmountController,
              keyBoardType: TextInputType.number,
              labelText: 'Amount',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 16.0),
            Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.grey)),
              child: CustomTextfieldWidgetMobile(
                focusNode: FocusNode(),
                readOnly: false,
                controller: _taskDescriptionController,
                labelText: 'Description',
                minLines: 3,
                maxLines: 6,
              ),
            ),
            // SizedBox(height: 20),
            // SizedBox(
            //   height: 38,
            //   child: CustomElevatedButton(
            //     textSize: 14,
            //     radius: 4,
            //     isLoading: leadProvider.isSavingFollowup,
            //     buttonText: widget.isEdit ? 'Edit Complaint' : 'Add Complaint',
            //     onPressed: () async {
            //       if (customerDetailsProvider
            //               .serviceTypeController.text.isNotEmpty &&
            //           customerDetailsProvider
            //               .serviceController.text.isNotEmpty) {
            //         customerDetailsProvider.saveService(
            //             widget.taskId,
            //             widget.customerId,
            //             customerDetailsProvider.taskDescriptionController.text
            //                 .toString(),
            //             customerDetailsProvider.serviceTypeController.text
            //                 .toString(),
            //             customerDetailsProvider.serviceController.text
            //                 .toString(),
            //             context,
            //             widget.isEdit);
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

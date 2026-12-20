import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/customers/quotation_form_bloc.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';

class EditBomItemDialog extends StatefulWidget {
  final int index;
  final bool isEdit;

  const EditBomItemDialog({
    super.key,
    required this.index,
    this.isEdit = true,
  });

  @override
  State<EditBomItemDialog> createState() => _EditBomItemDialogState();
}

class _EditBomItemDialogState extends State<EditBomItemDialog> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuotationFormBloc>();
    final settingsProvider = context.watch<SettingsBloc>().state;
    final companyQuotationItems =
        settingsProvider.companyDetails.first.quotationItemValue == 1;

    // Find the selected unit ID based on the text in the controller
    int? selectedUnitId;
    if (provider.billuomController.text.isNotEmpty) {
      try {
        selectedUnitId = settingsProvider.units
            .firstWhere(
              (u) => u.unitName == provider.billuomController.text,
            )
            .unitId;
      } catch (e) {
        // Unit not found in the list
      }
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isEdit ? 'Edit Material' : 'Add Material',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textBlack,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const Divider(height: 24),
              CustomTextField(
                controller: provider.billdescriptionController,
                labelText: provider.getQuotationFieldName(10, 'Equipment'),
                hintText: provider.getQuotationFieldName(10, 'Equipment'),
                height: 54,
                borderRadius: 12,
                borderColor: AppColors.surfaceSubtle,
                focusedBorderColor: AppColors.bluebutton,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: provider.billmakeController,
                labelText: provider.getQuotationFieldName(11, 'Specification'),
                hintText: provider.getQuotationFieldName(11, 'Specification'),
                height: 54,
                borderRadius: 12,
                borderColor: AppColors.surfaceSubtle,
                focusedBorderColor: AppColors.bluebutton,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: provider.billquantityController,
                      labelText: provider.getQuotationFieldName(12, 'Quantity'),
                      hintText: provider.getQuotationFieldName(12, 'Quantity'),
                      height: 54,
                      borderRadius: 12,
                      borderColor: AppColors.surfaceSubtle,
                      focusedBorderColor: AppColors.bluebutton,
                      onChanged: (value) {
                        if (companyQuotationItems) {
                          provider.companyQuotationItemsCalulate(context);
                        }
                      },
                    ),
                  ),
                  // const SizedBox(width: 16),
                  // Expanded(
                  //   child: CommonDropdown<int>(
                  //     hintText: 'UOM',
                  //     borderRadius: 12,
                  //     borderColor: AppColors.surfaceSubtle,
                  //     focusedBorderColor: AppColors.bluebutton,
                  //     items: settingsProvider.searchUnit
                  //         .map((unit) => DropdownItem<int>(
                  //               id: unit.unitId,
                  //               name: unit.unitName,
                  //             ))
                  //         .toList(),
                  //     onItemSelected: (value) {
                  //       setState(() {
                  //         provider.billuomController.text = settingsProvider
                  //             .searchUnit
                  //             .firstWhere((u) => u.unitId == value)
                  //             .unitName;
                  //       });
                  //     },
                  //     selectedValue: selectedUnitId,
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: provider.billdistributorController,
                labelText: provider.getQuotationFieldName(13, 'Manufacturer'),
                hintText: provider.getQuotationFieldName(13, 'Manufacturer'),
                height: 54,
                borderRadius: 12,
                borderColor: AppColors.surfaceSubtle,
                focusedBorderColor: AppColors.bluebutton,
              ),
              const SizedBox(height: 16),
              if (companyQuotationItems) ...[
                CustomTextField(
                  controller: provider.billuomController,
                  labelText: provider.getQuotationFieldName(17, 'Unit'),
                  hintText: provider.getQuotationFieldName(17, 'Unit'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: AppColors.surfaceSubtle,
                  focusedBorderColor: AppColors.bluebutton,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: provider.billpriceController,
                  labelText: provider.getQuotationFieldName(15, 'Price'),
                  hintText: provider.getQuotationFieldName(15, 'Price'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: AppColors.surfaceSubtle,
                  focusedBorderColor: AppColors.bluebutton,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  onChanged: (value) {
                    if (companyQuotationItems) {
                      provider.companyQuotationItemsCalulate(context);
                    }
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: provider.billamountController,
                  labelText: provider.getQuotationFieldName(16, 'Amount'),
                  hintText: provider.getQuotationFieldName(16, 'Amount'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: AppColors.surfaceSubtle,
                  focusedBorderColor: AppColors.bluebutton,
                  readOnly: true,
                ),
              ] else ...[
                CustomTextField(
                  controller: provider.billinvoiceController,
                  labelText: provider.getQuotationFieldName(14, 'Comments'),
                  hintText: provider.getQuotationFieldName(14, 'Comments'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: AppColors.surfaceSubtle,
                  focusedBorderColor: AppColors.bluebutton,
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  if (widget.isEdit) ...[
                    Expanded(
                      child: CustomElevatedButton(
                        buttonText: 'Delete',
                        onPressed: () =>
                            _showDeleteConfirmation(context, provider),
                        backgroundColor: AppColors.surfaceLight,
                        borderColor: AppColors.error!,
                        textColor: AppColors.error!,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: CustomElevatedButton(
                      buttonText: 'Save',
                      onPressed: () {
                        provider.addOrEditBillOfMaterialsItem();
                        if (companyQuotationItems) {
                          provider.companyQuotationItemsCalulate(context);
                        }
                        Navigator.pop(context);
                      },
                      backgroundColor: AppColors.appViolet,
                      borderColor: AppColors.appViolet,
                      textColor: AppColors.surfaceLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, QuotationFormBloc provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
            'Confirm Delete',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Are you sure you want to delete this material?',
            style: GoogleFonts.plusJakartaSans(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(color: AppColors.greyMid),
              ),
            ),
            TextButton(
              onPressed: () {
                provider.deleteBillOfMaterialsItem(widget.index);
                Navigator.pop(context); // Close confirm
                Navigator.pop(context); // Close dialog
              },
              child: Text(
                'Delete',
                style: GoogleFonts.plusJakartaSans(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}

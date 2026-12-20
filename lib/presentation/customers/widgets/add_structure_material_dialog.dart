import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/customers/quotation_form_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';

class AddStructureMaterialDialog extends StatefulWidget {
  final int index;
  final bool isEdit;

  const AddStructureMaterialDialog({
    super.key,
    required this.index,
    this.isEdit = true,
  });

  @override
  State<AddStructureMaterialDialog> createState() => _AddStructureMaterialDialogState();
}

class _AddStructureMaterialDialogState extends State<AddStructureMaterialDialog> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuotationFormBloc>();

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
                    widget.isEdit ? 'Edit Structure Material' : 'Add Structure Material',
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
                controller: provider.structureItemsController,
                labelText: 'Items',
                hintText: 'Items',
                height: 54,
                borderRadius: 12,
                borderColor: AppColors.surfaceSubtle,
                focusedBorderColor: AppColors.bluebutton,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: provider.structureQtyController,
                labelText: 'Quantity',
                hintText: 'Quantity',
                height: 54,
                borderRadius: 12,
                borderColor: AppColors.surfaceSubtle,
                focusedBorderColor: AppColors.bluebutton,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: provider.structureBrandController,
                labelText: 'Brand',
                hintText: 'Brand',
                height: 54,
                borderRadius: 12,
                borderColor: AppColors.surfaceSubtle,
                focusedBorderColor: AppColors.bluebutton,
              ),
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
                        provider.addOrEditStructureMaterial();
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
            'Are you sure you want to delete this structural material?',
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
                provider.deleteStructureMaterial(widget.index);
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

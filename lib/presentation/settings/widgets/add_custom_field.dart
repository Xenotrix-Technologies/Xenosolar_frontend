import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/quotation_form_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/custom_field_dropdown.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

import '../../../constants/app_styles.dart';

class AddCustomField extends StatefulWidget {
  final bool isEdit;
  final String status;
  final String editId;
  final CustomFieldModel? customFieldTypeModel;
  const AddCustomField({
    super.key,
    required this.isEdit,
    required this.status,
    required this.editId,
    this.customFieldTypeModel,
  });

  @override
  State<AddCustomField> createState() => _AddCustomFieldState();
}

class _AddCustomFieldState extends State<AddCustomField> {
  // String? validateInputs(
  //     BuildContext context, SettingsFormBloc settingsProvider) {
  //   if (settingsProvider.fieldNameController.text.trim().isEmpty) {
  //     return 'Please enter field Name';
  //   }
  //   if (settingsProvider.fieldTypeController.text.trim().isEmpty) {
  //     return 'Please enter Field Type';
  //   }
  //
  //
  //   return null;
  // }
  String? validateInputs(
      BuildContext context, SettingsFormBloc settingsProvider) {
    if (settingsProvider.fieldNameController.text.trim().isEmpty) {
      return 'Please enter field name';
    }
    if (settingsProvider.fieldTypeController.text.trim().isEmpty) {
      return 'Please select field type';
    }

    final bool requiresFieldList =
        settingsProvider.fieldNameid == 3 || settingsProvider.fieldNameid == 5;
    if (requiresFieldList && settingsProvider.fieldListItems.isEmpty) {
      return 'Please add at least one item in the Field List';
    }

    return null;
  }

  void showErrorDialog(BuildContext context, String message) {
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
          content: Text(
            message,
            style: const TextStyle(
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

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final settingsProvider =
          context.read<SettingsFormBloc>();
      final quotationCubit =
          context.read<QuotationFormBloc>();
      await settingsProvider.getCustomFieldDropDown(context);
      quotationCubit.getQuotationTypes(context);
      if (widget.isEdit) {
        settingsProvider.fieldNameController.text =
            widget.customFieldTypeModel?.customFieldName ?? "";
        settingsProvider.setFieldId(
          settingsProvider.customFieldTypeModelList.firstWhere(
              orElse: () => CustomFieldTypeModel(customFieldId: 0),
              (e) =>
                  e.customFieldTypeId ==
                  widget.customFieldTypeModel?.customFieldTypeId),
        );

        if (widget.customFieldTypeModel?.customFieldTypeId == 3) {
          settingsProvider.fieldListItems =
              widget.customFieldTypeModel?.dropDownValues ?? [];
        }

        if (widget.customFieldTypeModel?.customFieldTypeId == 5) {
          settingsProvider.fieldListItems =
              widget.customFieldTypeModel?.checkBoxValues ?? [];
        }
        settingsProvider.toggleQuotationCustom(
            widget.customFieldTypeModel?.isQuotationCustom == 1);
        settingsProvider.toggleViewInQuotation(
            widget.customFieldTypeModel?.isViewInQuotation == 1);
        quotationCubit.selectedQuotationType =
            widget.customFieldTypeModel?.quotationTypeId ?? 0;
      } else {
        settingsProvider.fieldNameController.clear();
        settingsProvider.fieldTypeController.clear();
        settingsProvider.fieldListItems.clear();
        settingsProvider.toggleQuotationCustom(false);
        settingsProvider.toggleViewInQuotation(false);
        quotationCubit.selectedQuotationType = 0;
        quotationCubit.quotationTypeController.clear();
        // settingsProvider.setFieldId(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsFormBloc>();
    final quotationCubit =
        context.watch<QuotationFormBloc>();

    Widget buildContent() {
      return Container(
        color: AppColors.surfaceLight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        width: AppStyles.isWebScreen(context)
            ? MediaQuery.sizeOf(context).width / 2
            : MediaQuery.sizeOf(context).width,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              CustomTextField(
                readOnly: false,
                height: 54,
                controller: settingsProvider.fieldNameController,
                hintText: 'Field Name*',
                labelText: '',
              ),
              const SizedBox(height: 16),
              CommonDropdown<CustomFieldTypeModel>(
                hintText: 'Field type*',
                selectedValue: widget.isEdit
                    ? settingsProvider.selectedCustomFieldType
                    : null,
                items: settingsProvider.customFieldTypeModelList
                    .map(
                      (e) => DropdownItem<CustomFieldTypeModel>(
                          id: e, name: e.customFieldTypeName ?? ""),
                    )
                    .toList(),
                controller: settingsProvider.fieldTypeController,
                onItemSelected: (selectedId) {
                  settingsProvider.setFieldId(selectedId);
                },
              ),
              const SizedBox(height: 16),
              if (!AppStyles.isWebScreen(context)) ...[
                CheckboxListTile(
                  title: const Text("Quotation Custom"),
                  value: settingsProvider.isQuotationCustom,
                  onChanged: (value) {
                    settingsProvider.toggleQuotationCustom(value!);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text("View In Quotation"),
                  value: settingsProvider.isViewInQuotation,
                  onChanged: (value) {
                    settingsProvider.toggleViewInQuotation(value!);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text("Quotation Custom"),
                        value: settingsProvider.isQuotationCustom,
                        onChanged: (value) {
                          settingsProvider.toggleQuotationCustom(value!);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text("View In Quotation"),
                        value: settingsProvider.isViewInQuotation,
                        onChanged: (value) {
                          settingsProvider.toggleViewInQuotation(value!);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              if (settingsProvider.isViewInQuotation)
                CommonDropdown(
                  hintText: 'Quotation Type*',
                  items: [
                    DropdownItem<int>(
                      id: 0,
                      name: 'All',
                    ),
                    ...quotationCubit.quotationTypeData.map(
                      (status) => DropdownItem<int>(
                        id: status.quotationTypeId,
                        name: status.quotationTypeName,
                      ),
                    ),
                  ],
                  onItemSelected: (value) {
                    quotationCubit.selectedQuotationType = value;
                    // final selectedItem =
                    //     quotationCubit.quotationTypeData.firstWhere(
                    //   (status) => status.quotationTypeId == value,
                    // );
                    // quotationCubit.quotationTypeController.text =
                    //     selectedItem.quotationTypeName;
                  },
                  selectedValue: quotationCubit.selectedQuotationType,
                ),
              const SizedBox(height: 16),
              if ((settingsProvider.fieldNameid == 3 ||
                      settingsProvider.fieldNameid == 5) &&
                  settingsProvider.fieldTypeController.text.isNotEmpty)
                Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Field List ',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textGrey1,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '*',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                readOnly: false,
                                height: 54,
                                controller:
                                    settingsProvider.fieldListController,
                                hintText: '',
                                labelText: '',
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: () {
                                  final text = settingsProvider
                                      .fieldListController.text
                                      .trim();
                                  if (text.isEmpty) return;

                                  if (settingsProvider.editingIndex != null) {
                                    settingsProvider.saveEditedItem(text);
                                  } else {
                                    settingsProvider.addFieldItem(text);
                                  }
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Add '),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors
                                      .primaryBlue, // Change foreground color
                                  backgroundColor:
                                      AppColors.surfaceLight, // Change background color
                                  side: BorderSide(
                                      color: AppColors
                                          .primaryBlue), // Change border color
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 0,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        8), // Add border radius
                                  ),
                                ),
                              ),
                            ]),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: settingsProvider.fieldListItems.length,
                        itemBuilder: (context, index) {
                          final item = settingsProvider.fieldListItems[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.greyMid.withValues(alpha: 0.1),
                                  spreadRadius: 1,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    settingsProvider.startEditingItem(index);
                                  },
                                  icon: Icon(Icons.edit,
                                      size: 20, color: AppColors.navy),
                                  visualDensity: VisualDensity.compact,
                                ),
                                IconButton(
                                  onPressed: () {
                                    settingsProvider.removeFieldItem(index);
                                  },
                                  icon: Icon(Icons.delete,
                                      size: 20, color: AppColors.error),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ]),
              const SizedBox(height: 24.0),
              if (!AppStyles.isWebScreen(context)) ...[
                Row(
                  children: [
                    Expanded(
                      child: CustomElevatedButton(
                        buttonText: 'Cancel',
                        onPressed: () {
                          settingsProvider.fieldNameController.clear();
                          settingsProvider.fieldTypeController.clear();
                          Navigator.pop(context);
                        },
                        radius: 4,
                        backgroundColor: AppColors.whiteColor,
                        borderColor: AppColors.silver,
                        textColor: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomElevatedButton(
                        buttonText: 'Save',
                        onPressed: () async {
                          final error =
                              validateInputs(context, settingsProvider);
                          if (error != null) {
                            showErrorDialog(context, error);
                            return;
                          }

                          CustomFieldModel customFieldTypeModel =
                              CustomFieldModel();
                          customFieldTypeModel.customFieldId = widget.isEdit
                              ? widget.customFieldTypeModel!.customFieldId
                              : 0;
                          customFieldTypeModel.customFieldName =
                              settingsProvider.fieldNameController.text;
                          customFieldTypeModel.customFieldTypeId =
                              settingsProvider.fieldNameid;
                          customFieldTypeModel.isQuotationCustom =
                              settingsProvider.isQuotationCustom ? 1 : 0;
                          customFieldTypeModel.isViewInQuotation =
                              settingsProvider.isViewInQuotation ? 1 : 0;

                          final navigator = Navigator.of(context);
                          await settingsProvider.saveCustomField(
                              context, customFieldTypeModel);
                          navigator.pop(true);
                        },
                        radius: 4,
                        backgroundColor: AppColors.secondaryBlue,
                        borderColor: AppColors.secondaryBlue,
                        textColor: AppColors.whiteColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      );
    }

    if (!AppStyles.isWebScreen(context)) {
      return Scaffold(
        backgroundColor: AppColors.surfaceLight,
        appBar: AppBar(
          backgroundColor: AppColors.surfaceLight,
          elevation: 0,
          title: Text(
            widget.isEdit ? 'Edit Custom Field' : 'Add Custom Field',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: AppColors.ink),
            onPressed: () {
              settingsProvider.fieldNameController.clear();
              Navigator.pop(context);
            },
          ),
        ),
        body: buildContent(),
      );
    }

    return AlertDialog(
      backgroundColor: AppColors.surfaceLight,
      title: Row(
        children: [
          Text(
            widget.isEdit ? 'Edit Custom Field' : 'Add Custom Field',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              settingsProvider.fieldNameController.clear();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.close),
          )
        ],
      ),
      content: buildContent(),
      actions: [
        CustomElevatedButton(
          buttonText: 'Cancel',
          onPressed: () {
            settingsProvider.fieldNameController.clear();
            settingsProvider.fieldTypeController.clear();
            Navigator.pop(context);
          },
          radius: 4,
          backgroundColor: AppColors.whiteColor,
          borderColor: AppColors.silver,
          textColor: AppColors.navy,
        ),
        CustomElevatedButton(
          buttonText: 'Save',
          onPressed: () async {
            final error = validateInputs(context, settingsProvider);
            if (error != null) {
              showErrorDialog(context, error);
              return;
            }

            CustomFieldModel customFieldTypeModel = CustomFieldModel();
            customFieldTypeModel.customFieldId =
                widget.isEdit ? widget.customFieldTypeModel!.customFieldId : 0;
            customFieldTypeModel.customFieldName =
                settingsProvider.fieldNameController.text;
            customFieldTypeModel.customFieldTypeId =
                settingsProvider.fieldNameid;
            customFieldTypeModel.isQuotationCustom =
                settingsProvider.isQuotationCustom ? 1 : 0;
            customFieldTypeModel.isViewInQuotation =
                settingsProvider.isViewInQuotation ? 1 : 0;
            customFieldTypeModel.quotationTypeId =
                quotationCubit.selectedQuotationType;

            final navigator = Navigator.of(context);
            await settingsProvider.saveCustomField(
                context, customFieldTypeModel);
            navigator.pop(true);
          },
          radius: 4,
          backgroundColor: AppColors.secondaryBlue,
          borderColor: AppColors.secondaryBlue,
          textColor: AppColors.whiteColor,
        ),
      ],
    );
  }
}

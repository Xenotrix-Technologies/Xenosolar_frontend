import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/forms/form_settings_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class AddFormSettingsWidget extends StatefulWidget {
  final FormModel? existingForm;

  const AddFormSettingsWidget({super.key, this.existingForm});

  @override
  State<AddFormSettingsWidget> createState() => _AddFormSettingsWidgetState();
}

class _AddFormSettingsWidgetState extends State<AddFormSettingsWidget> {
  final TextEditingController _formNameController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _taskTypeController = TextEditingController();

  String _selectedDepartment = '';
  int? _selectedDepartmentId;
  String _selectedTaskType = '';
  int? _selectedTaskTypeId;
  final String _selectedCustomerName = '';
  int? _selectedCustomerId;

  List<FieldModel> _selectedFields = [];

  bool get isEdit => widget.existingForm != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FormSettingsBloc>().add(const FetchAvailableFieldsEvent());
      context.read<DropDownBloc>().add(const LoadTaskTypesEvent());
    });
    if (isEdit) {
      _formNameController.text = widget.existingForm!.name;
      _departmentController.text = widget.existingForm!.department;
      _taskTypeController.text = widget.existingForm!.taskType;
      _selectedDepartment = widget.existingForm!.department;
      _selectedDepartmentId = widget.existingForm!.departmentId;
      _selectedTaskType = widget.existingForm!.taskType;
      _selectedTaskTypeId = widget.existingForm!.taskTypeId;
      _selectedCustomerId = widget.existingForm!.customerId;

      // Deep copy fields so edits don't affect existing state until save
      _selectedFields = widget.existingForm!.fields
          .map((f) => FieldModel(
              id: f.id,
              label: f.label,
              type: f.type,
              options: f.options,
              isMandatory: f.isMandatory,
              orderBy: f.orderBy))
          .toList();
    }
  }

  @override
  void dispose() {
    _formNameController.dispose();
    _departmentController.dispose();
    _taskTypeController.dispose();
    super.dispose();
  }

  String? _validateInputs() {
    if (_formNameController.text.trim().isEmpty) {
      return 'Please enter Form Name';
    }
    if (_selectedDepartment.isEmpty) {
      return 'Please select a Department';
    }
    if (_selectedTaskType.isEmpty) {
      return 'Please select a Task Type';
    }
    if (_selectedFields.isEmpty) {
      return 'Please select at least 1 Custom Field';
    }
    return null;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Validation Error',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.appViolet,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  FieldModel _toFieldModel(CustomFieldModel cf) {
    final idx = ((cf.customFieldTypeId ?? 1) - 1).clamp(0, FieldType.values.length - 1);
    return FieldModel(
      id: (cf.customFieldId ?? 0).toString(),
      label: cf.customFieldName ?? '',
      type: FieldType.values[idx],
      options: cf.dropDownValues,
      checkBoxOptions: cf.checkBoxValues,
    );
  }

  void _showSelectFieldsDialog(FormSettingsState formProvider) {
    // Keep local selection state until dialog is saved
    List<FieldModel> tempSelected = List.from(_selectedFields);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select Custom Fields'),
              content: SizedBox(
                width: 400,
                child: BlocBuilder<FormSettingsBloc, FormSettingsState>(builder: (context, provider) {
                    if (provider.isLoading) {
                      return const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (provider.availableFields.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(32.0),
                        child:
                            Center(child: Text("No custom fields available")),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: provider.availableFields.length,
                      itemBuilder: (context, index) {
                        final field = _toFieldModel(provider.availableFields[index]);
                        final selectedIndex =
                            tempSelected.indexWhere((f) => f.id == field.id);
                        final isSelected = selectedIndex != -1;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: isSelected
                                ? AppColors.secondaryBlue.withValues(alpha: 0.05)
                                : AppColors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.secondaryBlue.withValues(alpha: 0.3)
                                  : AppColors.transparent,
                            ),
                          ),
                          child: Column(
                            children: [
                              CheckboxListTile(
                                title: Text(
                                  field.label,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Text(
                                  field.type.name.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.greyMid,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                value: isSelected,
                                activeColor: AppColors.secondaryBlue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                onChanged: (bool? value) {
                                  setDialogState(() {
                                    if (value == true) {
                                      tempSelected.add(FieldModel(
                                          id: field.id,
                                          label: field.label,
                                          type: field.type,
                                          options: field.options,
                                          isMandatory: false,
                                          orderBy: 0));
                                    } else {
                                      tempSelected.removeAt(selectedIndex);
                                    }
                                  });
                                },
                              ),
                              if (isSelected)
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                  child: Row(
                                    children: [
                                      // Mandatory Toggle
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Mandatory',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              color: AppColors.slate,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Transform.scale(
                                            scale: 0.75,
                                            child: Switch(
                                              value: tempSelected[selectedIndex]
                                                  .isMandatory,
                                              activeThumbColor: AppColors.surfaceLight,
                                              activeTrackColor:
                                                  AppColors.secondaryBlue,
                                              onChanged: (bool val) {
                                                setDialogState(() {
                                                  tempSelected[selectedIndex]
                                                      .isMandatory = val;
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      // Order By input
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Order By',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              color: AppColors.slate,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          SizedBox(
                                            width: 60,
                                            height: 32,
                                            child: TextField(
                                              controller: TextEditingController(
                                                  text: tempSelected[
                                                          selectedIndex]
                                                      .orderBy
                                                      .toString()),
                                              keyboardType:
                                                  TextInputType.number,
                                              style:
                                                  const TextStyle(fontSize: 13),
                                              textAlign: TextAlign.center,
                                              decoration: InputDecoration(
                                                hintText: '0',
                                                isDense: true,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 6),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                              ),
                                              onChanged: (val) {
                                                tempSelected[selectedIndex]
                                                        .orderBy =
                                                    int.tryParse(val) ?? 0;
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedFields = List.from(tempSelected);
                    });
                    Navigator.pop(context);
                  },
                  child: Text('Save',
                      style: TextStyle(color: AppColors.secondaryBlue)),
                ),
              ],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            );
          },
        );
      },
    );
  }

  void _saveForm(FormSettingsState formProvider) {
    final validationError = _validateInputs();
    if (validationError != null) {
      _showErrorDialog(validationError);
      return;
    }

    final newForm = FormModel(
      id: isEdit ? widget.existingForm!.id : '0',
      name: _formNameController.text.trim(),
      department: _selectedDepartment,
      departmentId: _selectedDepartmentId,
      taskType: _selectedTaskType,
      taskTypeId: _selectedTaskTypeId,
      customerId: _selectedCustomerId,
      fields: _selectedFields,
    );

    // Close dialog immediately
    Navigator.pop(context);

    // Save in background
    context.read<FormSettingsBloc>().add(SaveFormEvent({
          'Form_Id': isEdit ? widget.existingForm!.id : '0',
          'Form_Name': newForm.name,
          'Department_Id': newForm.departmentId,
          'Task_Type_Id': newForm.taskTypeId,
          'Fields': newForm.fields
              .map((f) => {
                    'Custom_Field_Id': int.tryParse(f.id) ?? 0,
                    'Is_Mandatory': f.isMandatory ? 1 : 0,
                    'Order_By': f.orderBy,
                  })
              .toList(),
        }));
  }

  @override
  Widget build(BuildContext context) {
    final formProvider = context.read<FormSettingsBloc>().state;

    final isWeb = AppStyles.isWebScreen(context);
    final dialogWidth = isWeb
        ? MediaQuery.of(context).size.width * 0.5
        : MediaQuery.of(context).size.width * 0.95;

    return Dialog(
      backgroundColor: AppColors.surfaceLight,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Form' : 'Add New Form',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textBlack,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form Name
              CustomTextField(
                readOnly: false,
                height: 54,
                controller: _formNameController,
                hintText: 'Form Name*',
                labelText: '',
              ),
              const SizedBox(height: 16),

              // Department Dropdown
              BlocBuilder<FormSettingsBloc, FormSettingsState>(builder: (context, provider) {
                  return provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : CommonDropdown<int>(
                          hintText: 'Department*',
                          selectedValue: _selectedDepartmentId,
                          items: provider.departments
                              .map((dept) => DropdownItem<int>(
                                    id: dept.departmentId,
                                    name: dept.departmentName,
                                  ))
                              .toList(),
                          controller: _departmentController,
                          onItemSelected: (selectedId) {
                            setState(() {
                              _selectedDepartmentId = selectedId;
                              _selectedDepartment = provider.departments
                                  .firstWhere(
                                      (d) => d.departmentId == selectedId)
                                  .departmentName;
                            });
                          },
                        );
                },
              ),
              const SizedBox(height: 16),

              // Task Type Dropdown
              BlocBuilder<DropDownBloc, DropDownState>(builder: (context, ddState) {
                  return CommonDropdown<int>(
                          hintText: 'Task Type*',
                          selectedValue: _selectedTaskTypeId,
                          items: ddState.taskType
                              .map((type) => DropdownItem<int>(
                                    id: type.taskTypeId,
                                    name: type.taskTypeName,
                                  ))
                              .toList(),
                          controller: _taskTypeController,
                          onItemSelected: (selectedId) {
                            setState(() {
                              _selectedTaskTypeId = selectedId;
                              _selectedTaskType = ddState.taskType
                                  .firstWhere((t) => t.taskTypeId == selectedId)
                                  .taskTypeName;
                            });
                          },
                        );
                },
              ),
              // const SizedBox(height: 16),

              // // Customer Dropdown
              // Consumer<FormSettingsState>(
              //   builder: (context, provider, child) {
              //     return provider.isLoadingCustomers
              //         ? const Center(child: CircularProgressIndicator())
              //         : CommonDropdown<int>(
              //             hintText: 'Customer (optional)',
              //             selectedValue: _selectedCustomerId,
              //             items: provider.customers
              //                 .map((c) => DropdownItem<int>(
              //                       id: c['id'],
              //                       name: c['name'],
              //                     ))
              //                 .toList(),
              //             controller: TextEditingController(
              //                 text: _selectedCustomerName),
              //             onItemSelected: (selectedId) {
              //               setState(() {
              //                 _selectedCustomerId = selectedId;
              //                 _selectedCustomerName = provider.customers
              //                     .firstWhere(
              //                         (c) => c['id'] == selectedId)['name'];
              //               });
              //             },
              //           );
              //   },
              // ),
              const SizedBox(height: 24),

              // Custom Fields Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Custom Fields',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showSelectFieldsDialog(formProvider),
                    icon: const Icon(Icons.add),
                    label: const Text('Select Fields'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Selected Fields List
              if (_selectedFields.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Center(
                    child: Text(
                        'No fields selected. Please select at least 1 field.'),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _selectedFields.length,
                  itemBuilder: (context, index) {
                    final field = _selectedFields[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        border: Border.all(color: AppColors.surfaceSubtle!),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ink.withValues(alpha: 0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      field.label,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        color: AppColors.textBlack,
                                      ),
                                    ),
                                    Text(
                                      field.type.name.toUpperCase(),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.greyMid,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.error, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _selectedFields.removeAt(index);
                                  });
                                },
                                tooltip: 'Remove field',
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Divider(height: 1, thickness: 0.5),
                          ),
                          // Options Row (Responsive)
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              // Mandatory toggle
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Mandatory',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.slate,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Transform.scale(
                                    scale: 0.8,
                                    child: Switch(
                                      value: field.isMandatory,
                                      activeThumbColor: AppColors.surfaceLight,
                                      activeTrackColor: AppColors.secondaryBlue,
                                      onChanged: (bool value) {
                                        setState(() {
                                          field.isMandatory = value;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              // Order By input
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Order By',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.slate,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 70,
                                    height: 38,
                                    child: TextField(
                                      controller: TextEditingController(
                                          text: field.orderBy.toString()),
                                      keyboardType: TextInputType.number,
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14),
                                      decoration: InputDecoration(
                                        hintText: '0',
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 8),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: BorderSide(
                                              color: AppColors.surfaceMuted!),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: BorderSide(
                                              color: AppColors.surfaceSubtle!),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          borderSide: BorderSide(
                                              color: AppColors.secondaryBlue),
                                        ),
                                      ),
                                      onChanged: (value) {
                                        field.orderBy =
                                            int.tryParse(value) ?? 0;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 32),

              // Bottom Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    buttonText: 'Cancel',
                    radius: 4,
                    backgroundColor: AppColors.surfaceLight,
                    textColor: AppColors.navy,
                    borderColor: AppColors.silver,
                  ),
                  const SizedBox(width: 16),
                  CustomElevatedButton(
                    onPressed: () => _saveForm(formProvider),
                    buttonText: 'Save',
                    radius: 4,
                    backgroundColor: AppColors.secondaryBlue,
                    textColor: AppColors.surfaceLight,
                    borderColor: AppColors.secondaryBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

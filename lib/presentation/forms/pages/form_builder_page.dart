import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';
import '../../widgets/home/custom_button_widget.dart';
import '../../widgets/home/custom_text_field.dart';
import '../../../constants/app_colors.dart';
import '../../widgets/home/custom_dropdown_widget.dart';

class FormBuilderPage extends StatefulWidget {
  const FormBuilderPage({super.key});

  @override
  State<FormBuilderPage> createState() => _FormBuilderPageState();
}

class _FormBuilderPageState extends State<FormBuilderPage> {
  final TextEditingController _formNameController = TextEditingController();
  final TextEditingController _fieldNameController = TextEditingController();
  final TextEditingController _dropdownValueController =
      TextEditingController();

  String _formName = '';
  FieldType? _selectedType;
  int? _editingIndex;
  final List<String> _dropdownValues = [];
  final List<FieldModel> _fields = [];

  @override
  void dispose() {
    _formNameController.dispose();
    _fieldNameController.dispose();
    _dropdownValueController.dispose();
    super.dispose();
  }

  void _setFormName(String value) {
    setState(() => _formName = value);
  }

  void _setSelectedType(FieldType? type) {
    setState(() {
      _selectedType = type;
      if (type != FieldType.dropdown) {
        _dropdownValues.clear();
        _dropdownValueController.clear();
      }
    });
  }

  void _addDropdownValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _dropdownValues.add(trimmed);
      _dropdownValueController.clear();
    });
  }

  void _removeDropdownValue(String value) {
    setState(() => _dropdownValues.remove(value));
  }

  void _addOrEditField() {
    final label = _fieldNameController.text.trim();
    final type = _selectedType;
    if (label.isEmpty || type == null) return;

    final field = FieldModel(
      id: _editingIndex != null
          ? _fields[_editingIndex!].id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      label: label,
      type: type,
      options: type == FieldType.dropdown
          ? List<String>.from(_dropdownValues)
          : null,
    );

    setState(() {
      if (_editingIndex != null) {
        _fields[_editingIndex!] = field;
        _editingIndex = null;
      } else {
        _fields.add(field);
      }
      _fieldNameController.clear();
      _selectedType = null;
      _dropdownValues.clear();
      _dropdownValueController.clear();
    });
  }

  void _deleteFieldAt(int index) {
    setState(() {
      _fields.removeAt(index);
      if (_editingIndex == index) {
        _editingIndex = null;
        _fieldNameController.clear();
        _selectedType = null;
        _dropdownValues.clear();
      } else if (_editingIndex != null && _editingIndex! > index) {
        _editingIndex = _editingIndex! - 1;
      }
    });
  }

  void _startEditingField(int index) {
    final field = _fields[index];
    setState(() {
      _editingIndex = index;
      _fieldNameController.text = field.label;
      _selectedType = field.type;
      _dropdownValues
        ..clear()
        ..addAll(field.options ?? const []);
    });
  }

  void _clearAll() {
    setState(() {
      _formName = '';
      _formNameController.clear();
      _fieldNameController.clear();
      _dropdownValueController.clear();
      _selectedType = null;
      _editingIndex = null;
      _dropdownValues.clear();
      _fields.clear();
    });
  }

  Widget _buildFormNameField() {
    return Row(
      children: [
        Expanded(
          child: CustomTextField(
            controller: _formNameController,
            hintText: 'Form Name',
            labelText: 'Form Name',
            height: 48,
            onChanged: _setFormName,
          ),
        ),
      ],
    );
  }

  Widget _buildAddFieldSection() {
    return Row(
      children: [
        Expanded(
          child: CustomTextField(
            controller: _fieldNameController,
            hintText: 'Field Name',
            labelText: 'Field Name',
            height: 48,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CommonDropdown<FieldType>(
            hintText: 'Field Type',
            items: FieldType.values
                .map((type) => DropdownItem<FieldType>(
                      id: type,
                      name: type.name[0].toUpperCase() + type.name.substring(1),
                    ))
                .toList(),
            selectedValue: _selectedType,
            onItemSelected: _setSelectedType,
          ),
        ),
        const SizedBox(width: 16),
        CustomElevatedButton(
          buttonText: _editingIndex == null ? 'Add' : 'Update',
          prefixIcon: Icons.add,
          backgroundColor: AppColors.bluebutton,
          borderColor: AppColors.bluebutton,
          textColor: AppColors.whiteColor,
          radius: 16,
          onPressed: _addOrEditField,
        ),
      ],
    );
  }

  Widget _buildDropdownValueSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _dropdownValueController,
                hintText: 'Dropdown Value',
                labelText: 'Dropdown Value',
                height: 48,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (_dropdownValueController.text.isNotEmpty) {
                  _addDropdownValue(_dropdownValueController.text);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _dropdownValues
              .map((val) => Chip(
                    label: Text(val),
                    onDeleted: () => _removeDropdownValue(val),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildFieldTable() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: DataTable(
          headingRowColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              return AppColors.bluebutton.withValues(alpha: 0.1);
            },
          ),
          dataRowMinHeight: 48,
          dataRowMaxHeight: 56,
          columnSpacing: 24,
          columns: const [
            DataColumn(
                label: Text('Field',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('Type',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('Delete',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('Edit',
                    style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: List.generate(
              _fields.length,
              (i) => DataRow(
                    color: WidgetStateProperty.resolveWith<Color?>(
                      (Set<WidgetState> states) {
                        if (states.contains(WidgetState.hovered)) {
                          return AppColors.bluebutton.withValues(alpha: 0.08);
                        }
                        return null;
                      },
                    ),
                    cells: [
                      DataCell(Text(_fields[i].label)),
                      DataCell(Text(
                          _fields[i].type.name[0].toUpperCase() +
                              _fields[i].type.name.substring(1))),
                      DataCell(IconButton(
                        icon: const Icon(Icons.delete_forever_rounded,
                            color: AppColors.error),
                        tooltip: 'Delete',
                        onPressed: () => _deleteFieldAt(i),
                      )),
                      DataCell(IconButton(
                        icon: const Icon(Icons.edit_note_rounded,
                            color: AppColors.navy),
                        tooltip: 'Edit',
                        onPressed: () => _startEditingField(i),
                      )),
                    ],
                  )),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return CustomElevatedButton(
      buttonText: 'Save',
      prefixIcon: Icons.save,
      backgroundColor: AppColors.bluebutton,
      borderColor: AppColors.bluebutton,
      textColor: AppColors.whiteColor,
      radius: 16,
      onPressed: () {
        if (_formName.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter a form name')),
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Form Saved!')),
        );
        _clearAll();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forms')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFormNameField(),
              const SizedBox(height: 24),
              _buildAddFieldSection(),
              if (_selectedType == FieldType.dropdown)
                _buildDropdownValueSection(),
              const SizedBox(height: 24),
              if (_fields.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Field List',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 8),
                _buildFieldTable(),
              ],
              const SizedBox(height: 32),
              Center(child: _buildSaveButton()),
            ],
          ),
        ),
      ),
    );
  }
}

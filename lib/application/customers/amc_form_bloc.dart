import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/maintenance_model.dart';

part 'amc_form_bloc.freezed.dart';

@freezed
sealed class AmcFormEvent with _$AmcFormEvent {
  const factory AmcFormEvent.refresh() = _Refresh;
}

@freezed
abstract class AmcFormState with _$AmcFormState {
  const factory AmcFormState({
    @Default(0) int revision,
  }) = _AmcFormState;
}

class AmcFormBloc extends Bloc<AmcFormEvent, AmcFormState> {
  AmcFormBloc() : super(const AmcFormState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
  }

  void notifyListeners() {
    if (!isClosed) {
      add(const AmcFormEvent.refresh());
    }
  }

  final TextEditingController amcProductNameController =
      TextEditingController();
  final TextEditingController amcServiceController = TextEditingController();
  final TextEditingController amcDescriptionController =
      TextEditingController();
  final TextEditingController amcAmountController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController amcTotalDurationController =
      TextEditingController();
  final TextEditingController amcPeriodIntervalController =
      TextEditingController();
  final TextEditingController amcCategoryController = TextEditingController();
  final TextEditingController statusController = TextEditingController();

  int? _selectedAMCStatus;
  int? get selectedAMCStatus => _selectedAMCStatus;
  set selectedAMCStatus(int? value) {
    _selectedAMCStatus = value;
    notifyListeners();
  }

  int? _selectedAMCCategory;
  int? get selectedAMCCategory => _selectedAMCCategory;
  set selectedAMCCategory(int? value) {
    _selectedAMCCategory = value;
    notifyListeners();
  }

  String? _selectedAMCStatusName;
  String? get selectedAMCStatusName => _selectedAMCStatusName;
  set selectedAMCStatusName(String? value) {
    _selectedAMCStatusName = value;
    notifyListeners();
  }

  int yearInterval = 0;
  int monthInterval = 0;

  List<MaintenanceDate> _maintenanceDates = [];
  List<MaintenanceDate> get maintenanceDates => _maintenanceDates;
  set maintenanceDates(List<MaintenanceDate> value) {
    _maintenanceDates = List.from(value);
    notifyListeners();
  }

  void updateAMCStatus(int value, String name) {
    _selectedAMCStatus = value;
    _selectedAMCStatusName = name;
    notifyListeners();
  }

  void updateAMCCategory(int? value, [String? name]) {
    _selectedAMCCategory = value;
    if (name != null) {
      amcCategoryController.text = name;
    }
    notifyListeners();
  }

  void clearAmcControllers() {
    amcProductNameController.clear();
    amcServiceController.clear();
    amcDescriptionController.clear();
    amcAmountController.clear();
    fromDateController.clear();
    toDateController.clear();
    amcTotalDurationController.clear();
    amcPeriodIntervalController.clear();
    amcCategoryController.clear();
    statusController.clear();
    _selectedAMCStatus = null;
    _selectedAMCCategory = null;
    _selectedAMCStatusName = null;
    yearInterval = 0;
    monthInterval = 0;
    _maintenanceDates.clear();
    notifyListeners();
  }

  void calculateMaintenanceDates({
    required String installationDate,
    required int totalDuration,
    required int monthInterval,
    required BuildContext context,
  }) {
    _maintenanceDates = [];

    if (installationDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Installation date is required'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (monthInterval <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select Periodic Interval'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (totalDuration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select Total Duration'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    DateTime installDate;
    try {
      installDate = DateTime.parse(installationDate);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid date format'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final DateTime expDate = DateTime(
        installDate.year + totalDuration, installDate.month, installDate.day);

    final formattedExpiry = '${expDate.year.toString().padLeft(4, '0')}-'
        '${expDate.month.toString().padLeft(2, '0')}-'
        '${expDate.day.toString().padLeft(2, '0')}';
    toDateController.text = formattedExpiry.toDDMMYYYY();

    _maintenanceDates.add(MaintenanceDate(
      date: '${installDate.year.toString().padLeft(4, '0')}-'
          '${installDate.month.toString().padLeft(2, '0')}-'
          '${installDate.day.toString().padLeft(2, '0')}',
    ));

    DateTime currentDate = installDate;

    while (true) {
      int newYear = currentDate.year;
      int newMonth = currentDate.month + monthInterval;

      newYear += (newMonth - 1) ~/ 12;
      newMonth = ((newMonth - 1) % 12) + 1;

      final int lastDayOfMonth = DateTime(newYear, newMonth + 1, 0).day;
      final int newDay = math.min(currentDate.day, lastDayOfMonth);

      final DateTime nextDate = DateTime(newYear, newMonth, newDay);

      if (nextDate.isAfter(expDate)) break;

      _maintenanceDates.add(MaintenanceDate(
        date: '${nextDate.year.toString().padLeft(4, '0')}-'
            '${nextDate.month.toString().padLeft(2, '0')}-'
            '${nextDate.day.toString().padLeft(2, '0')}',
      ));

      currentDate = nextDate;
    }

    if (_maintenanceDates.isEmpty ||
        !_datesEqual(_maintenanceDates.last.date, formattedExpiry)) {
      _maintenanceDates.add(MaintenanceDate(date: formattedExpiry));
    }

    notifyListeners();
  }

  bool _datesEqual(String date1, String date2) {
    try {
      final d1 = DateTime.parse(date1);
      final d2 = DateTime.parse(date2);
      return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveAmc({
    required String amcId,
    required String toDate,
    required String cusId,
    required String amount,
    required BuildContext context,
    required String description,
    required String fromDate,
    required String productName,
    required String serviceName,
    VoidCallback? onSuccess,
  }) async {
    final dropDownState = context.read<DropDownBloc>().state;
    final payload = {
      'AMC_Id': int.tryParse(amcId) ?? 0,
      'Customer_Id': int.tryParse(cusId) ?? 0,
      'AMC_Status_Id': _selectedAMCStatus ?? 1,
      'AMC_Status_Name': _selectedAMCStatusName ?? '',
      'Category_Id': _selectedAMCCategory ?? 0,
      'Category_Name': amcCategoryController.text,
      'Product_Name': productName,
      'Service_Name': serviceName,
      'Description': description,
      'Amount': amount,
      'From_Date': fromDate,
      'To_Date': toDate,
      'Period_Interval_Id': dropDownState.amcPeriodIntervalId ?? 0,
      'Period_Interval_Name': amcPeriodIntervalController.text,
      'Period_Interval_No': monthInterval,
      'Total_Duration_Id': dropDownState.amcTotalDurationId ?? 0,
      'Total_Duration_Name': amcTotalDurationController.text,
      'Total_Duration_No': yearInterval,
      'Maintenance_Date': _maintenanceDates.map((e) => e.toJson()).toList(),
    };
    context.read<CustomerDetailsBloc>().add(SaveCustomerAmcEvent(cusId, payload));
    if (onSuccess != null) onSuccess();
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Future<void> close() {
    amcProductNameController.dispose();
    amcServiceController.dispose();
    amcDescriptionController.dispose();
    amcAmountController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    amcTotalDurationController.dispose();
    amcPeriodIntervalController.dispose();
    amcCategoryController.dispose();
    statusController.dispose();
    return super.close();
  }
}

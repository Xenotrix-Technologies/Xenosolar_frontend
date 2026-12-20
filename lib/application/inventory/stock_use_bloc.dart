import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/item_lists_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_return_model.dart';
import 'package:xeno_crm_flutter/infrastructure/core/cloudflare_upload.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';

part 'stock_use_bloc.freezed.dart';

@freezed
sealed class StockUseEvent with _$StockUseEvent {
  const factory StockUseEvent.refresh() = _Refresh;
}

@freezed
abstract class StockUseState with _$StockUseState {
  const factory StockUseState({
    @Default(0) int revision,
  }) = _StockUseState;
}

class StockUseBloc extends Bloc<StockUseEvent, StockUseState> {
  final ApiClient _apiClient;

  StockUseBloc(this._apiClient) : super(const StockUseState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
  }

  void _notify() {
    if (!isClosed) {
      add(const StockUseEvent.refresh());
    }
  }
  String _selectedMenu = 'Item';
  String get selectedMenu => _selectedMenu;
  final TextEditingController customerController = TextEditingController();
  final TextEditingController paymentAmountController = TextEditingController();
  final TextEditingController paymentNetTotalController =
      TextEditingController();
  final TextEditingController paymentTaxPercentageController =
      TextEditingController();
  //expense management
  final TextEditingController leadController = TextEditingController();

  final TextEditingController expenseTypeController = TextEditingController();
  final TextEditingController paymentDateController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController projectController = TextEditingController();
  final TextEditingController searchExpenseController = TextEditingController();
  final TextEditingController projectTypeController = TextEditingController();
  final TextEditingController commentController = TextEditingController();
  final TextEditingController expenseHeadController = TextEditingController();
  final TextEditingController taxSlabController = TextEditingController();
  final TextEditingController amountWithTaxController = TextEditingController();
  final TextEditingController amountWithoutTaxController =
      TextEditingController();
  final TextEditingController taxPercentageController = TextEditingController();

  final TextEditingController taskController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController itemUnitPriceController = TextEditingController();
  final TextEditingController itemHSNController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
//suspense entry
  final TextEditingController suspenseTypeController = TextEditingController();

  final TextEditingController suspenseAmountController =
      TextEditingController();
  final TextEditingController suspensePayedToController =
      TextEditingController();
  final TextEditingController suspensePaymentModeController =
      TextEditingController();
  final TextEditingController suspenseDateController = TextEditingController();
  final TextEditingController suspenseUserMailController =
      TextEditingController();
  final TextEditingController suspensePercentageController =
      TextEditingController();
  final TextEditingController suspenseAmountWithoutTaxController =
      TextEditingController();
  final TextEditingController suspenseHeadController = TextEditingController();
  final TextEditingController suspenseCommentController =
      TextEditingController();

  final TextEditingController paymentAmountGstController =
      TextEditingController();
  final TextEditingController paymentCommentController =
      TextEditingController();
  final TextEditingController paymenttaxSlabController =
      TextEditingController();
  final TextEditingController paymenttaxIncludedController =
      TextEditingController();
  final TextEditingController paymentModeController = TextEditingController();
  final TextEditingController paymentProjectController =
      TextEditingController();
  final TextEditingController receiptDateController = TextEditingController();
  final TextEditingController paymentEntryDateController =
      TextEditingController();
  final List<Uint8List> _images = []; // List to store images
  final List<Uint8List> _pdfs = [];
  List<Uint8List> get images => _images;
  List<Uint8List> get pdfs => _pdfs;
  List<Map<String, String>> uploadedFilePaths = [];
  ScrollController scrollController = ScrollController();
  final TextEditingController suDateController = TextEditingController();
  final TextEditingController suStockIdController = TextEditingController();
  final TextEditingController suDescriptionController = TextEditingController();
  final TextEditingController suQuantityController = TextEditingController();
  final TextEditingController suUnitPriceController = TextEditingController();
  final TextEditingController suItemNameController = TextEditingController();
  final TextEditingController suTaxAmountController = TextEditingController();
  final TextEditingController suAmountController = TextEditingController();

  final TextEditingController suInvoiceNoController = TextEditingController();

  //stock return controllers
  final TextEditingController returnStockIdController = TextEditingController();

  final TextEditingController returnDateController = TextEditingController();
  final TextEditingController returnItemController = TextEditingController();
  final TextEditingController returnQuantityController =
      TextEditingController();
  final TextEditingController returnSaleRateController =
      TextEditingController();

  final TextEditingController returnCategoryController =
      TextEditingController();
  final TextEditingController returnDescriptionController =
      TextEditingController();

  final TextEditingController searchSuspenseController =
      TextEditingController();
  final TextEditingController searchPaymentController = TextEditingController();
  int? _selectedItemStockUseId;
  int? get selectedItemStockUseId => _selectedItemStockUseId;
  int? _selectedItemReturnId;
  int? get selectedItemReturnId => _selectedItemReturnId;
  List<StockUseModel> _stockUseList = [];
  List<StockUseModel> get stockUseList => _stockUseList;
  List<StockUseItems> _stockUseItems = [];
  List<StockUseItems> get stockUseItems => _stockUseItems;
  List<StockReturnModel> _stockReturnList = [];
  List<StockReturnModel> get stockReturnList => _stockReturnList;
  List<StockReturnItems> _stockReturnItems = [];
  List<StockReturnItems> get stockReturnItems => _stockReturnItems;
  ExpenseHeaderModel _expenseHeaderModel = ExpenseHeaderModel();
  ExpenseHeaderModel get expenseHeaderModel => _expenseHeaderModel;
  List<ExpenseModel> _expenseModelList = [];
  List<ExpenseModel> get expenseModelList => _expenseModelList;

  // List<ReceiptModel> _paymentModelList = [];
  // List<ReceiptModel> get paymentModelList => _paymentModelList;
  //item add
  final TextEditingController searchitemNameController =
      TextEditingController();
  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController itemCategoryController = TextEditingController();
  final TextEditingController itemUnitController = TextEditingController();
  int _selectedItemCategory = 0;
  int get selectedItemCategory => _selectedItemCategory;
  int _selectedItemUnit = 0;
  int get selectedItemUnit => _selectedItemUnit;
  final TextEditingController cgstController = TextEditingController();
  final TextEditingController sgstController = TextEditingController();
  final TextEditingController igstController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController itemMaterialController = TextEditingController();
  final TextEditingController itemQuantityController = TextEditingController();

  int? _editIndex;
  int? get editIndex => _editIndex;
  List<ItemListModel> _itemList = [];
  List<ItemListModel> get itemList => _itemList;

  //stock
  List<StockEntry> _stockList = [];
  List<StockEntry> get stockList => _stockList;
  int? _selectedCustomerId;
  int? get selectedCustomerId => _selectedCustomerId;

  int? _selectedExpenseTypeId;
  int? get selectedExpenseTypeId => _selectedExpenseTypeId;

  int? _selectedItemStockId;
  int? get selectedItemId => _selectedItemStockId;
  String _totalStockAmount = "";
  String get totalStockAmount => _totalStockAmount;
  int? selectedUnitId;
  int? selectedCategoryId;
  int _isChecked = 0;
  int get isChecked => _isChecked;

  int _isPrimaryItem = 0;
  int get isPrimaryItem => _isPrimaryItem;
  int? _editStockIndex;
  int? _editReturnIndex;

  String _search = '';
  String _fromDateS = '';
  String _supplier = '';
  String _enquiryForS = '';

  String get search => _search;
  String get fromDateS => _fromDateS;
  String get toDateS => _toDateS;
  String get status => _supplier;
  String get enquiryForS => _enquiryForS;
  String _toDateS = '';
  final TextEditingController customerNameStockController =
      TextEditingController();
  final TextEditingController itemNameStockController = TextEditingController();
  final TextEditingController itemUnitStockController = TextEditingController();
  final TextEditingController itemCategoryStockController =
      TextEditingController();
  final TextEditingController itemRateStockController = TextEditingController();
  final TextEditingController itemGstStockontroller = TextEditingController();
  final TextEditingController itemQuantityStockController =
      TextEditingController(text: '1');
  final TextEditingController categoryPurchaseController =
      TextEditingController();

  final TextEditingController addressPurchaseController =
      TextEditingController();
  final TextEditingController invoiceNoPurchaseController =
      TextEditingController();
  final TextEditingController invoiceDatePurchaseController =
      TextEditingController();

  final TextEditingController itemNamePurchaseController =
      TextEditingController();
  final TextEditingController unitPurchaseController = TextEditingController();
  final TextEditingController hsnPurchaseController = TextEditingController();
  final TextEditingController quantityPurchaseController =
      TextEditingController();
  final TextEditingController pricePurchaseController = TextEditingController();
  final TextEditingController amountPurchaseController =
      TextEditingController();
  final TextEditingController discountPurchaseController =
      TextEditingController();
  final TextEditingController discountAmountPurchaseController =
      TextEditingController();
  final TextEditingController netValuePurchaseController =
      TextEditingController();
  final TextEditingController descriptionPurchaseController =
      TextEditingController();
  final TextEditingController cgstPurchaseController = TextEditingController();
  final TextEditingController sgstPurchaseController = TextEditingController();
  final TextEditingController gstPurchaseController = TextEditingController();
  final TextEditingController igstPurchaseController = TextEditingController();
  final TextEditingController cgstPerPurchaseController =
      TextEditingController();
  final TextEditingController sgstPerPurchaseController =
      TextEditingController();
  final TextEditingController gstPerPurchaseController =
      TextEditingController();
  final TextEditingController igstPerPurchaseController =
      TextEditingController();
  final TextEditingController totalAmountPurchaseController =
      TextEditingController();
  List<ItemListModel> _itemListPurchase = [];
  List<ItemListModel> get itemListPurchase => _itemListPurchase;
  List<ItemListStock> _itemListStock = [];
  List<ItemListStock> get itemListStock => _itemListStock;
//purchase
  final List<PurchaseModel> _purchaseList = [];
  List<PurchaseModel> get purchaseList => _purchaseList;
  List<PurchaseItemModel> purchaseItems = [];
  List<PurchaseItemModel> _purchaseDetails = [];
  List<PurchaseItemModel> get purchaseDetails => _purchaseDetails;
  double grandTotal = 0.0;
  double totalCGST = 0.0;
  double totalSGST = 0.0;
  double totalGST = 0.0;
  double totalDiscount = 0.0;
  double totalTaxableAmount = 0.0;
  double finalGrandTotal = 0.0;
  int? _selectedSupplierId;
  int? get selectedSupplierId => _selectedSupplierId;
  int? _itemDrop;
  int? get itemDrop => _itemDrop;

  int? _editItemIndex;
  bool _isFilter = false;
  bool get isFilter => _isFilter;

  bool isLoading = false;

  List<ItemListModel> _filteredItemList = [];
  //item type dropdown
  String get selectedType => _selectedType;
  final String _selectedType = 'service';
//expense
  String _formattedFromDate = '';
  String _formattedToDate = '';
  String get formattedFromDate => _formattedFromDate;
  String get formattedToDate => _formattedToDate;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;
  DateTime? _fromDate;
  DateTime? _toDate;
  int? _selectedSupplier;
  int? get selectedSupplier => _selectedSupplier;
  int? _subItemId;
  int? get subItemId => _subItemId;

  int? _itemMaterialId;
  int? get itemMaterialId => _itemMaterialId;
  List<ExpenseTypeModel> _expenseTypeList = [];
  List<ExpenseTypeModel> get expenseTypeList => _expenseTypeList;
  int? _selectedDateFilterIndex;
  int? get selectedDateFilterIndex => _selectedDateFilterIndex;
  void setSelectedCustomerId(int id) {
    _selectedCustomerId = id;
    _notify();
  }

  void setSubId(int id) {
    _subItemId = id;
    _notify();
  }

  void setMaterialId(int id) {
    _itemMaterialId = id;
    _notify();
  }

  void setSupplier(int newSupplier) {
    _selectedSupplier = newSupplier;
    print(_selectedSupplier.toString());
    _notify(); // Notify listeners about the change
  }

  void selectDateFilterOption(int? index) {
    if (index == null) {
      // Clear all date filters
      _selectedDateFilterIndex = null;
      _fromDate = null;
      _toDate = null;
      _formattedFromDate = '';
      _formattedToDate = '';
    } else {
      _selectedDateFilterIndex = index;
      // Date filtering will be handled by setDateFilter method
    }
    _notify();
  }
  // void selectDateFilterOption(int? index) {
  //   if (index == null) {
  //     // If the index is null, we are clearing the filter
  //     _selectedDateFilterIndex = null; // Reset to the default "no filter" state
  //     _fromDate = null;
  //     _toDate = null;
  //     _formattedFromDate = '';
  //     _formattedToDate = '';
  //   } else {
  //     _selectedDateFilterIndex = index; // Set the new selected filter index
  //     formatDate();
  //   }
  //   _notify();
  // }

  void formatDate() {
    if (_fromDate != null) {
      _formattedFromDate = DateFormat('yyyy-MM-dd').format(_fromDate!);
    } else {
      _formattedFromDate = '';
    }

    if (_toDate != null) {
      _formattedToDate = DateFormat('yyyy-MM-dd').format(_toDate!);
    } else {
      _formattedToDate = '';
    }

    print('Formatted dates - From: $_formattedFromDate, To: $_formattedToDate');
  }

  // void formatDate() {
  //   if (fromDate != null) {
  //     _formattedFromDate = DateFormat('yyyy-MM-dd').format(fromDate!);
  //   } else {
  //     _formattedFromDate = '';
  //   }
  //
  //   if (toDate != null) {
  //     _formattedToDate = DateFormat('yyyy-MM-dd').format(toDate!);
  //   } else {
  //     _formattedToDate = '';
  //   }
  // }

  void removeSupplier() {
    _selectedSupplier = null;
    _notify();
  }

  void toggleFilter() {
    _isFilter = !_isFilter;
    // selectDateFilterOption(null);
    // removeSupplier();
    _notify();
  }

  void setSelectedSupplierId(int id) {
    _selectedSupplierId = id;
    _notify();
  }

  void _showAlertDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            content,
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.primaryBlue,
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

  // Set selected purchase item ID
  void setSelectedPurchaseItemId(int id) {
    _itemDrop = id;
    _notify();
  }

  void _filterItems() {
    _filteredItemList = _itemList
        .where((item) => _selectedType == 'service'
            ? item.serviceCheckbox == 1
            : item.serviceCheckbox == 0)
        .toList();
  }

  Future<void> searchItemList(
      {required BuildContext context, required bool isFilter}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getItemList);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemList = (dataitem as List<dynamic>)
              .map((item) => ItemListModel.fromJson(item))
              .toList();
          if (isFilter) {
            _filterItems();
          }
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchPurchaseDetails(
      String purchaseMasterId, BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: "${ApiEndpoints.getPurchaseDetails}/$purchaseMasterId");

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final rawDataList = data['data'];

          // Handle nested list safely
          final purchaseMasterList = rawDataList[0];
          if (purchaseMasterList != null && purchaseMasterList.isNotEmpty) {
            final purchaseMaster = purchaseMasterList[0];
            final dataitem = purchaseMaster['item_details'] ?? [];

            print('-------- $dataitem');

            _purchaseDetails = (dataitem as List<dynamic>)
                .map((item) => PurchaseItemModel.fromJson(item))
                .toList();

            _notify();
          } else {
            print('No purchase master data found');
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void setFromDate(DateTime date) {
    _fromDate = DateTime(date.year, date.month, date.day);
    _selectedDateFilterIndex =
        null; // Clear preset filter when custom date is selected
    formatDate();
    _notify();
  }

  void setToDate(DateTime date) {
    _toDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    _selectedDateFilterIndex =
        null; // Clear preset filter when custom date is selected
    formatDate();
    _notify();
  }

  Future<void> selectDate(BuildContext context, bool isFromDate) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_fromDate ?? DateTime.now())
          : (_toDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      if (isFromDate) {
        setFromDate(pickedDate);
      } else {
        setToDate(pickedDate);
      }
    }
  }
  // void setFromDate(DateTime date) {
  //   _fromDate = date;
  //   _selectedDateFilterIndex = -1;
  //   formatDate();
  //   _notify();
  // }

  // void setToDate(DateTime date) {
  //   _toDate = date;
  //   _selectedDateFilterIndex = -1;
  //   formatDate();
  //   _notify();
  // }
  //
  // Future<void> selectDate(BuildContext context, bool isFromDate) async {
  //   DateTime? pickedDate = await showDatePicker(
  //     context: context,
  //     initialDate: isFromDate
  //         ? (_fromDate ?? DateTime.now())
  //         : (_toDate ?? DateTime.now()),
  //     firstDate: DateTime(2000), // Minimum date
  //     lastDate: DateTime(2101), // Maximum date
  //   );
  //
  //   if (pickedDate != null) {
  //     if (isFromDate) {
  //       setFromDate(pickedDate); // Set the 'from' date in provider
  //     } else {
  //       setToDate(pickedDate); // Set the 'to' date in provider
  //     }
  //   }
  //   _notify();
  // }

  // Fixed date filtering methods for StockUseProvider class

  void setDateFilter(String title) {
    final now = DateTime.now();

    switch (title) {
      case 'Yesterday':
        final yesterday = now.subtract(const Duration(days: 1));
        _fromDate = DateTime(yesterday.year, yesterday.month, yesterday.day);
        _toDate = DateTime(
            yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
        break;
      case 'Today':
        _fromDate = DateTime(now.year, now.month, now.day);
        _toDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case 'Tomorrow':
        final tomorrow = now.add(const Duration(days: 1));
        _fromDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
        _toDate =
            DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 23, 59, 59);
        break;
      case 'This Week':
        // Calculate start of week (Monday)
        final weekday = now.weekday;
        final startOfWeek = now.subtract(Duration(days: weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));

        _fromDate =
            DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
        _toDate = DateTime(
            endOfWeek.year, endOfWeek.month, endOfWeek.day, 23, 59, 59);
        break;
      case 'This Month':
        _fromDate = DateTime(now.year, now.month, 1);
        _toDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      default:
        _fromDate = null;
        _toDate = null;
        break;
    }

    formatDate(); // Ensure formatted dates are updated
    _notify();
  }

  // void setDateFilter(String title) {
  //   final now = DateTime.now();
  //
  //   switch (title) {
  //     case 'Yesterday':
  //       _fromDate = now.subtract(const Duration(days: 1));
  //       _toDate = now.subtract(const Duration(days: 1));
  //       break;
  //     case 'Today':
  //       _fromDate = now;
  //       _toDate = now;
  //       break;
  //     case 'Tomorrow':
  //       _fromDate = now.add(const Duration(days: 1));
  //       _toDate = now.add(const Duration(days: 1));
  //       break;
  //     case 'This Week':
  //       _fromDate = now.subtract(Duration(days: now.weekday - 1));
  //       _toDate = now.add(Duration(days: 7 - now.weekday));
  //       break;
  //     case 'This Month':
  //       _fromDate = DateTime(now.year, now.month, 1);
  //       _toDate = DateTime(now.year, now.month + 1, 0);
  //       break;
  //     default:
  //       _fromDate = null;
  //       _toDate = null;
  //       break;
  //   }
  //
  //   _notify(); // Notify listeners to rebuild the UI
  // }

  void updateCalculations() {
    double quantity = double.tryParse(quantityPurchaseController.text) ?? 0;
    double price = double.tryParse(pricePurchaseController.text) ?? 0;
    double discountPer = double.tryParse(discountPurchaseController.text) ?? 0;

    double amount = quantity * price;
    amountPurchaseController.text = amount.toStringAsFixed(2);

    double discount = (discountPer * amount) / 100;
    discountAmountPurchaseController.text = discount.toStringAsFixed(2);

    double netValue = amount - discount;
    netValuePurchaseController.text = netValue.toStringAsFixed(2);
    double cgstPer = double.tryParse(cgstPerPurchaseController.text) ?? 0.0;
    double sgstPer = double.tryParse(sgstPerPurchaseController.text) ?? 0.0;
    double cgst = (netValue * cgstPer) / 100;
    double sgst = (netValue * sgstPer) / 100;
    cgstPurchaseController.text = cgst.toStringAsFixed(2);
    sgstPurchaseController.text = sgst.toStringAsFixed(2);

    double totalGst = cgst + sgst;
    gstPurchaseController.text = totalGst.toStringAsFixed(2);

    totalAmountPurchaseController.text =
        (netValue + totalGst).toStringAsFixed(2);
  }

  void addOrUpdatePurchaseItem(PurchaseItemModel item) {
    if (_editItemIndex != null &&
        _editItemIndex! >= 0 &&
        _editItemIndex! < purchaseItems.length) {
      // Edit existing item
      purchaseItems[_editItemIndex!] = item;
    } else {
      // Add new item
      purchaseItems.add(item);
    }

    // Reset edit index
    _editItemIndex = null;

    // Recalculate totals
    calculateGrandTotal();
    _notify();
  }

  void calculateGrandTotal() {
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;

    for (var item in purchaseItems) {
      grandTotal += item.amount;
      totalCGST += item.cgstAmount;
      totalSGST += item.sgstAmount;
      totalGST += item.gstAmount;
      totalTaxableAmount += item.netValue;
      totalDiscount += item.discount;
      finalGrandTotal += item.totalAmount;
    }

    _notify();
  }

  void editPurchaseItem(int index) {
    if (index >= 0 && index < purchaseItems.length) {
      PurchaseItemModel item = purchaseItems[index];
      _editItemIndex = index;

      // Populate fields with existing data
      itemNamePurchaseController.text = item.itemName;
      categoryPurchaseController.text = item.categoryName;
      unitPurchaseController.text = item.unitName;
      cgstPurchaseController.text = item.cgstAmount.toString();
      sgstPurchaseController.text = item.sgstAmount.toString();
      gstPurchaseController.text = item.gstAmount.toString();
      pricePurchaseController.text = item.price.toString();
      quantityPurchaseController.text = item.quantity.toString();
      amountPurchaseController.text = item.amount.toString();
      discountPurchaseController.text = item.discountPercentage.toString();
      discountAmountPurchaseController.text = item.discount.toString();
      netValuePurchaseController.text = item.netValue.toString();
      totalAmountPurchaseController.text = item.totalAmount.toString();
      selectedCategoryId = int.tryParse(item.categoryId) ?? 0;
      selectedUnitId = int.tryParse(item.unitId) ?? 0;
      hsnPurchaseController.text = item.hsnCode;

      // Ensure the selected item ID is updated
      setSelectedPurchaseItemId(int.tryParse(item.itemId) ?? 0);
      _notify();
    }
  }

  void removePurchaseItem(int index) {
    if (index >= 0 && index < purchaseItems.length) {
      purchaseItems.removeAt(index);
      calculateGrandTotal();
      _notify();
    }
  }

  void resetPurchaseItems() {
    purchaseItems.clear();
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;
    _selectedSupplierId = null;
    _notify();
  }

  void clearPurchaseItemFields() {
    itemNamePurchaseController.clear();
    categoryPurchaseController.clear();
    unitPurchaseController.clear();
    cgstPurchaseController.clear();
    sgstPurchaseController.clear();
    gstPurchaseController.clear();
    pricePurchaseController.clear();
    quantityPurchaseController.clear();
    amountPurchaseController.clear();
    discountPurchaseController.clear();
    discountAmountPurchaseController.clear();
    netValuePurchaseController.clear();
    totalAmountPurchaseController.clear();
    hsnPurchaseController.clear();
    _itemDrop = null;
    selectedCategoryId = null;
    selectedUnitId = null;
  }

  void resetEditState() {
    _editItemIndex = null;
    clearPurchaseItemFields();
    _notify();
  }

  void resetPurchaseValues() {
    addressPurchaseController.clear();
    invoiceNoPurchaseController.clear();
    invoiceDatePurchaseController.clear();
    descriptionPurchaseController.clear();
    resetEditState();
    _notify();
  }

  Future<void> searchItemListPurchase(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.get(
          endPoint: ApiEndpoints.getItemListPurchase);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _itemListPurchase = (dataitem as List<dynamic>)
              .map((item) => ItemListModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void addOrEditStockUseItem(BuildContext context) {
    if (suItemNameController.text.trim().isEmpty ||
        suQuantityController.text.trim().isEmpty ||
        suUnitPriceController.text.trim().isEmpty) {
      _showAlertDialog(
          context, 'Cannot Save', 'Please fill in all required fields.');
      return;
    }

    final quantity = double.tryParse(suQuantityController.text.trim()) ?? 0.0;
    final unitPrice = double.tryParse(suUnitPriceController.text.trim()) ?? 0.0;
    final amount = unitPrice * quantity;

    final newItem = StockUseItems(
      stockId: int.tryParse(suStockIdController.text) ?? 0,
      itemId: selectedItemStockUseId ?? 0,
      itemName: suItemNameController.text.trim(),
      categoryId: selectedCategoryId ?? 0,
      categoryName: categoryPurchaseController.text.trim(),
      quantity: quantity,
      unitPrice: unitPrice,
      amount: amount,
    );

    if (_editStockIndex != null &&
        _editStockIndex! >= 0 &&
        _editStockIndex! < stockUseItems.length) {
      stockUseItems[_editStockIndex!] = newItem;
    } else {
      stockUseItems.add(newItem);
    }

    resetStockUseForm();
    _notify();
  }

  void addOrEditStockReturnItem(BuildContext context) {
    if (returnItemController.text.trim().isEmpty ||
        returnQuantityController.text.trim().isEmpty ||
        returnSaleRateController.text.trim().isEmpty) {
      _showAlertDialog(
          context, 'Cannot Save', 'Please fill in all required fields.');
      return;
    }

    final quantity =
        double.tryParse(returnQuantityController.text.trim()) ?? 0.0;
    final unitPrice =
        double.tryParse(returnSaleRateController.text.trim()) ?? 0.0;
    final amount = unitPrice * quantity;

    final newItem = StockReturnItems(
      stockReturnId: int.tryParse(returnStockIdController.text) ?? 0,
      itemId: selectedItemReturnId ?? 0,
      itemName: returnItemController.text.trim(),
      categoryId: selectedCategoryId ?? 0,
      categoryName: returnCategoryController.text.trim(),
      quantity: quantity,
      unitPrice: unitPrice,
      amount: amount,
    );

    if (_editReturnIndex != null &&
        _editReturnIndex! >= 0 &&
        _editReturnIndex! < stockReturnItems.length) {
      stockReturnItems[_editReturnIndex!] = newItem;
    } else {
      stockReturnItems.add(newItem);
      print('list/////$stockReturnItems');
    }

    resetStockReturnForm();
    _notify();
  }

  set stockUseItems(List<StockUseItems> items) {
    _stockUseItems = items;
    _notify();
  }

  set stockReturnItems(List<StockReturnItems> items) {
    _stockReturnItems = items;
    _notify();
  }

  void setSelectedStockUseItemId(int id) {
    _selectedItemStockUseId = id;
    _notify();
  }

  void setSelectedStockReturnItemId(int id) {
    _selectedItemReturnId = id;
    _notify();
  }

  void resetStockUseForm() {
    _editStockIndex = null;
    suItemNameController.clear();
    suQuantityController.clear();
    suUnitPriceController.clear();
    categoryPurchaseController.clear();
    selectedCategoryId = null;
    _selectedItemStockUseId = null;
  }

  void resetStockReturnForm() {
    _editReturnIndex = null;
    returnItemController.clear();
    returnQuantityController.clear();
    returnCategoryController.clear();
    returnSaleRateController.clear();
    _selectedItemReturnId = null;
  }

  void populateStockUseFieldsForEditing(int index) {
    if (index < 0 || index >= stockUseItems.length) return;

    final item = stockUseItems[index];
    _editStockIndex = index;
    suItemNameController.text = item.itemName;
    suQuantityController.text = item.quantity.toStringAsFixed(2);
    suUnitPriceController.text = item.unitPrice.toStringAsFixed(2);
    _selectedItemStockUseId = item.itemId;
    selectedCategoryId = item.categoryId;
    suStockIdController.text = item.stockId.toString();
    categoryPurchaseController.text = item.categoryName;
    _notify();
  }

  void populateStockReturnForm(int index) {
    if (index < 0 || index >= stockReturnItems.length) return;
    final item = stockReturnItems[index];
    returnItemController.text = item.itemName;
    returnSaleRateController.text = item.unitPrice.toStringAsFixed(2);
    returnCategoryController.text = item.categoryName;
    returnStockIdController.text = item.stockReturnId.toString();
    returnQuantityController.text = item.quantity.toStringAsFixed(2);
    _selectedItemReturnId = item.itemId;
    _editReturnIndex = index;
    selectedCategoryId = item.categoryId;
    _notify();
  }

  void toggleItemCheck(int index, bool isChecked) {
    if (index >= 0 && index < stockUseItems.length) {
      stockUseItems[index].isChecked = isChecked;
      _notify();
    }
  }

  void updateItemQuantity(int index, String quantityStr) {
    if (index >= 0 && index < stockUseItems.length) {
      final quantity = double.tryParse(quantityStr) ?? 1.0;
      stockUseItems[index].quantity = quantity;
      stockUseItems[index].amount = stockUseItems[index].unitPrice * quantity;
      _notify();
    }
  }

  void deleteStockUseItem(int index) {
    if (index >= 0 && index < stockUseItems.length) {
      stockUseItems.removeAt(index);
      _notify();
    }
  }

  void deleteStockReturnItem(int index) {
    if (index >= 0 && index < stockReturnItems.length) {
      stockReturnItems.removeAt(index);
      _notify();
    }
  }

  void toggleCheckbox(bool value) {
    _isChecked = value ? 1 : 0;
    _notify();
  }

  void togglePrimaryCheckbox(bool value) {
    _isPrimaryItem = value ? 1 : 0;
    _notify();
  }

  void setSelectedExpenseTypeId(int id) {
    _selectedExpenseTypeId = id;
    _notify();
  }

  void setSelectedStockItemId(int id) {
    _selectedItemStockId = id;
    _notify();
  }

  void getTotalAmount({required String rate, required String quantity}) {
    try {
      double parsedRate = double.tryParse(rate) ?? 0.0;
      double parsedQuantity = double.tryParse(quantity) ?? 0.0;

      _totalStockAmount = (parsedRate * parsedQuantity).toStringAsFixed(2);
      print(_totalStockAmount);
      _notify();
    } catch (e) {
      print('Error calculating total amount: $e');
    }
  }

  void setSelectedMenu(String menu) {
    _selectedMenu = menu;
    _notify();
  }

  //item-----------------------------------
  void setItemCategory(int value) {
    _selectedItemCategory = value;
    _notify();
  }

  void setItemUnit(int value) {
    _selectedItemUnit = value;
    _notify();
  }

  Future<void> searchItemListStock(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getItemListStock);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          print('---- ITEM LIST STOCK FROM BACKEND: $dataitem');
          _itemListStock = (dataitem as List<dynamic>)
              .map((item) => ItemListStock.fromJson(item))
              .toList();

          // Reset and Pre-populate stockUseItems
          _stockUseItems = _itemListStock.map((stockItem) {
            return StockUseItems(
              stockId: stockItem.stockId,
              itemId: stockItem.itemId,
              itemName: stockItem.itemName,
              categoryId: stockItem.categoryId,
              categoryName: stockItem.categoryName,
              quantity: 1.0, // Default quantity
              unitPrice: double.tryParse(stockItem.unitPrice) ?? 0.0,
              amount: double.tryParse(stockItem.unitPrice) ?? 0.0,
              isChecked: false,
            );
          }).toList();

          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  //-----------------------------------------
  //Expense Management

  //File Upload
  Future<void> addFile() async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result != null) {
      for (var platformFile in result.files) {
        Uint8List? fileData;

        // Handle Web and Mobile/Platform paths
        if (platformFile.bytes != null) {
          // For Web
          fileData = platformFile.bytes;
        } else if (platformFile.path != null) {
          // For Android/iOS
          fileData = await File(platformFile.path!).readAsBytes();
        }

        if (fileData != null) {
          // Determine the file type using its content (byte data)
          String fileType = '';
          if (platformFile.bytes != null) {
            fileType = determineFileType(fileData);
          } else if (platformFile.path != null) {
            fileType =
                lookupMimeType(platformFile.path!, headerBytes: fileData) ?? '';
          }
          print(fileType);

          if (fileType == 'application/pdf') {
            _pdfs.add(fileData);
            print('PDF file added: ${platformFile.name}');
          } else if (fileType.startsWith('image/')) {
            _images.add(fileData);
            print('Image file added: ${platformFile.name}');
          } else {
            print('Unsupported file type: ${platformFile.name}');
          }

          // Notify listeners if applicable
          _notify();
        } else {
          print('Unable to read file data for ${platformFile.name}');
        }
      }
    } else {
      print('No file selected.');
    }
  }

  void saveStockUse(int editId, int customerId, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveStockUse,
          data: {
            'Customer_Id': customerId,
            'Stock_Use_Master_Id': editId,
            'EntryDate': suDateController.text.toyyyymmdd(),
            "Amount": suAmountController.text,
            "Invoice_No": suInvoiceNoController.text,
            'User_Id': userId,
            'Description': suDescriptionController.text,
            "Tax_amount": suTaxAmountController.text,
            'stock_use_details': stockUseItems.map((e) => e.toJson()).toList(),
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        print(data);
        searchStockUseList(context: context, customerId: customerId.toString());
        _notify();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      GlobalLoader.stopLoader(context);
    }
  }

  void saveStockReturn(int editId, int customerId, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveStockReturn,
          data: {
            "Customer_Id": customerId,
            'Stock_Return_Master_Id': editId,
            'ReturnDate': returnDateController.text.toyyyymmdd(),
            'User_Id': userId,
            'Description': returnDescriptionController.text,
            'stock_return_details':
                stockReturnItems.map((e) => e.toJson()).toList(),
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        print(data);
        searchStockReturnList(
            context: context, customerId: customerId.toString());
        _notify();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      GlobalLoader.stopLoader(context);
    }
  }

  Future<void> searchStockUseList(
      {required BuildContext context, required String customerId}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        _fromDateS = "";
        _toDateS = "";
      } else {
        isDate = "1";
      }

      final response = await _apiClient.get(
        endPoint:
            "${ApiEndpoints.getStockUse}?s_EntryDate_From=$_fromDateS&s_EntryDate_To=$_toDateS&Is_Date_Check=$isDate&Customer_Id=$customerId",
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'][0] ?? [];

          _stockUseList = (dataitem as List<dynamic>)
              .map((item) => StockUseModel.fromJson(item))
              .toList();

          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> searchStockReturnList(
      {required BuildContext context, required String customerId}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        _fromDateS = "";
        _toDateS = "";
      } else {
        isDate = "1";
      }

      final response = await _apiClient.get(
        endPoint:
            "${ApiEndpoints.getStockReturn}?s_ReturnDate_From=$_fromDateS&s_RetrunDate_To=$_toDateS&Is_Date_Check=$isDate&Customer_Id=$customerId",
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data['data'] != null && data['data'] is List) {
          final dataArray = data['data'] as List<dynamic>;
          print('Data array length: ${dataArray.length}');

          if (dataArray.isNotEmpty && dataArray[0] is List) {
            final stockReturnData = dataArray[0] as List<dynamic>;
            print('Stock return data length: ${stockReturnData.length}');
            print(
                'First item: ${stockReturnData.isNotEmpty ? stockReturnData[0] : 'No data'}');

            _stockReturnList = stockReturnData.map((item) {
              print('Processing item: $item');
              return StockReturnModel.fromJson(item as Map<String, dynamic>);
            }).toList();

            print('Final stockReturnList length: ${_stockReturnList.length}');
          } else {
            print('Data array is empty or first element is not a List');
            _stockReturnList = [];
          }

          _notify();
        } else {
          print('Data is null or doesn\'t have expected structure');
          _stockReturnList = [];
          _notify();
        }
      } else {
        print('HTTP Error: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      print('Stack trace: ${StackTrace.current}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      _stockReturnList = [];
      _notify();
    }
  }

  String determineFileType(Uint8List data) {
    if (data.length >= 4) {
      if (data[0] == 0x25 &&
          data[1] == 0x50 &&
          data[2] == 0x44 &&
          data[3] == 0x46) {
        return 'application/pdf'; // PDF
      } else if (data[0] == 0xFF &&
          data[1] == 0xD8 &&
          data[data.length - 2] == 0xFF &&
          data[data.length - 1] == 0xD9) {
        return 'image/jpeg'; // JPEG
      } else if (data[0] == 0x89 &&
          data[1] == 0x50 &&
          data[2] == 0x4E &&
          data[3] == 0x47) {
        return 'image/png'; // PNG
      }
    }
    return 'unknown';
  }

  void removeImage(Uint8List image) {
    _images.remove(image);
    _notify();
  }

  void removePdf(Uint8List pdf) {
    _pdfs.remove(pdf);
    _notify();
  }

  void clearStockFormFields() {
    customerNameStockController.clear();
    itemNameStockController.clear();
    itemUnitStockController.clear();
    itemCategoryStockController.clear();
    itemRateStockController.clear();
    itemGstStockontroller.clear();
    itemQuantityStockController.clear();

    // Reset selected IDs and calculated values
    _selectedCustomerId = 0;
    _selectedItemStockId = 0;
    selectedUnitId = 0;
    selectedCategoryId = 0;
    _totalStockAmount = '';
  }

  void clearStockUseForm() {
    suDateController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
    suDescriptionController.clear();
    suAmountController.clear();
    suInvoiceNoController.clear();
    suTaxAmountController.clear();
    _notify();
  }

  // Upload images to AWS
  Future<void> uploadImagesToAws(String taskId, BuildContext context) async {
    await _uploadFilesToAws(_images, 'image/jpeg', taskId, context);
  }

  // Upload PDFs to AWS
  Future<void> uploadPdfsToAws(String taskId, BuildContext context) async {
    await _uploadFilesToAws(_pdfs, 'application/pdf', taskId, context);
  }

  // Common method to upload files to AWS
  Future<void> _uploadFilesToAws(List<Uint8List> files, String fileType,
      String taskId, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);
      for (var fileData in files) {
        String? uploadedFilePath =
            await saveToAws(fileData, fileType, taskId, context);
        if (uploadedFilePath != null) {
          print('$fileType uploaded: $uploadedFilePath');
          uploadedFilePaths.add({'File_Path': uploadedFilePath});
        } else {
          print('Upload failed for $fileType');
          return;
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All Documents uploaded successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading $fileType')),
      );
      print('Error uploading $fileType: $e');
    } finally {
      GlobalLoader.stopLoader(context);
    }
  }

  // Save a single file to AWS
  Future<String?> saveToAws(Uint8List fileData, String fileType, String taskId,
      BuildContext context) async {
    try {
      final String? uploadedFilePath =
          await CloudflareUpload.uploadToCloudflare(
              fileData, fileType, taskId, context);
      return uploadedFilePath;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload Failed')),
      );
      print('Error uploading to AWS: $e');

      return null;
    }
  }

  // Helper method to reset all filters
  void resetAllFilters() {
    _search = '';
    _fromDateS = '';
    _toDateS = '';
    _supplier = '0';
    _enquiryForS = '';
    _selectedSupplier = null;
    _fromDate = null;
    _toDate = null;
    _formattedFromDate = '';
    _formattedToDate = '';
    _selectedDateFilterIndex = null;
    _notify();
  }

  Future<void> getExpenseType(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getExpenseTypes);

      if (response.statusCode == 200) {
        if (response.data != null) {
          final Map<String, dynamic> responseMap = response.data;

          if (responseMap['success'] == true && responseMap['data'] != null) {
            final List<dynamic> dataArray = responseMap['data'];

            if (dataArray.isNotEmpty && dataArray[0] is List) {
              _expenseTypeList = (dataArray[0] as List)
                  .map((item) =>
                      ExpenseTypeModel.fromJson(item as Map<String, dynamic>))
                  .toList();
              _notify();
            }
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void clearItemAdd() {
    searchitemNameController.clear();
    itemNameController.clear();
    itemCategoryController.clear();
    itemUnitController.clear();
    itemUnitPriceController.clear();
    itemHSNController.clear();
    cgstController.clear();
    sgstController.clear();
    igstController.clear();
    gstController.clear();
  }

  void saveExpense(ExpenseModel expenseModel, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);

      var data = expenseModel.toJson();
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveExpense, data: data);

      if (response!.statusCode == 200) {
        final data = response.data;
        searchExpense('', context);
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void saveStock(int editId, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveStock,
          data: {
            "Stock_Id": editId,
            "Customer_Id": _selectedCustomerId,
            "Customer_Name": customerNameStockController.text,
            "Entry_Date": DateFormat('dd/MM/yyyy').format(DateTime.now()),
            "Item_Id": _selectedItemStockId,
            "Item_Name": itemNameStockController.text,
            "Unit_Id": selectedUnitId,
            "Unit_Name": itemUnitStockController.text,
            "Category_Id": selectedCategoryId,
            "Category_Name": itemCategoryStockController.text,
            "Rate": itemRateStockController.text.toString(),
            "GST": itemGstStockontroller.text.toString(),
            "Quantity": itemQuantityStockController.text.toString(),
            "Amount": totalStockAmount.toString()
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        searchStockList(context);
        clearStockFormFields();
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

  void deleteItemApi(BuildContext context, int userId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.get(
        endPoint: '${ApiEndpoints.deleteItem}/$userId',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Item \n that is currently in use on the Purchase page!");
        } else {
          searchItemList(context: context, isFilter: false);

          _notify();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Item')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> deleteStockUse(
      BuildContext context, int userId, int customerId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteStockUse}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Stock_Use_Master_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Stock use \n that is currently in use on the Stock use page!");
        } else {
          searchStockUseList(
              context: context, customerId: customerId.toString());
          _notify();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Stock use deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete stock use')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> deleteStockReturn(
      BuildContext context, int userId, int customerId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteStockReturn}/$userId',
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        if (data['Stock_Return_Master_Id_'] == -1) {
          GlobalLoader.stopLoader(context);
          alert(context,
              "You are attempting to delete an Stock return \n that is currently in use on the Stock return page!");
        } else {
          searchStockReturnList(
              context: context, customerId: customerId.toString());
          _notify();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Stock return deleted successfully')),
          );
          GlobalLoader.stopLoader(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete stock use')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  // Fixed search criteria setter
  void setSearchCriteria(String search, String fromDate, String toDate,
      String status, String enquiryFor) {
    _search = search;

    // Only update internal date strings if they're provided
    // if (fromDate.isNotEmpty) {
    _fromDateS = fromDate;
    // }
    // if (toDate.isNotEmpty) {
    _toDateS = toDate;
    // }

    // Update supplier filter
    if (status.isNotEmpty && status != '0' && status != 'null') {
      _supplier = status;
    } else {
      _supplier = '0';
    }

    _enquiryForS = enquiryFor;

    print(
        'Search criteria updated - Search: $_search, FromDate: $_fromDateS, ToDate: $_toDateS, Supplier: $_supplier');
    _notify();
  }
  // void setSearchCriteria(String search, String fromDate, String toDate,
  //     String status, String enquiryFor) {
  //   _search = search;
  //   _fromDateS = fromDate;
  //   _toDateS = toDate;
  //   _supplier = status;
  //   _notify(); // Notify listeners so that UI can rebuild
  // }

  void alert(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Unable to Delete:',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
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

  Future<void> searchStockList(BuildContext context) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getStockList);

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'];
          _stockList = (dataitem as List<dynamic>)
              .map((item) => StockEntry.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> getStockUseDetails(
      {required BuildContext context, required String masterId}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        _fromDateS = "";
        _toDateS = "";
      } else {
        isDate = "1";
      }

      final response = await _apiClient.get(
        endPoint: "${ApiEndpoints.getStockUseDetails}/$masterId",
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'][0][0]['stock_use_details'] ?? [];
          print('---- STOCK USE DETAILS FROM BACKEND: $dataitem');
          final List<StockUseItems> savedItems = (dataitem as List<dynamic>)
              .map((item) => StockUseItems.fromJson(item))
              .toList();

          // Merge saved items into the full list (_stockUseItems already has all stock items from searchItemListStock)
          for (var i = 0; i < _stockUseItems.length; i++) {
            final matchingSavedItem = savedItems.firstWhere(
              (item) => item.itemId == _stockUseItems[i].itemId,
              orElse: () => StockUseItems(
                itemId: -1,
                itemName: '',
                categoryId: 0,
                categoryName: '',
                quantity: 0,
                unitPrice: 0,
                amount: 0,
              ),
            );

            if (matchingSavedItem.itemId != -1) {
              print(
                  '---- MATCH FOUND for Item ID: ${matchingSavedItem.itemId}, isChecked: ${matchingSavedItem.isChecked}');
              _stockUseItems[i].isChecked = matchingSavedItem.isChecked;
              _stockUseItems[i].quantity = matchingSavedItem.quantity;
              _stockUseItems[i].amount = matchingSavedItem.amount;
              // Also update other fields if needed, like unitPrice
              _stockUseItems[i].unitPrice = matchingSavedItem.unitPrice;
              _stockUseItems[i].stockId = matchingSavedItem.stockId;
            } else {
              _stockUseItems[i].isChecked = false;
            }
          }

          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<void> getStockReturnDetails(
      {required BuildContext context, required String masterId}) async {
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "";

      String isDate = "0";
      if (_fromDateS.isEmpty && _toDateS.isEmpty) {
        isDate = "0";
        _fromDateS = "";
        _toDateS = "";
      } else {
        isDate = "1";
      }

      final response = await _apiClient.get(
        endPoint: "${ApiEndpoints.getStockreturnDetails}/$masterId",
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null) {
          final dataitem = data['data'][0][0]['stock_return_details'] ?? [];
          final List<StockReturnItems> savedItems = (dataitem as List<dynamic>)
              .map((item) => StockReturnItems.fromJson(item))
              .toList();

          // Merge saved items into the full list (_stockReturnItems already has all stock items from searchItemListStock)
          for (var i = 0; i < _stockReturnItems.length; i++) {
            final matchingSavedItem = savedItems.firstWhere(
              (item) => item.itemId == _stockReturnItems[i].itemId,
              orElse: () => StockReturnItems(
                itemId: -1,
                itemName: '',
                categoryId: 0,
                categoryName: '',
                quantity: 0,
                unitPrice: 0,
                amount: 0,
              ),
            );

            if (matchingSavedItem.itemId != -1) {
              _stockReturnItems[i].isChecked = matchingSavedItem.isChecked;
              _stockReturnItems[i].quantity = matchingSavedItem.quantity;
              _stockReturnItems[i].amount = matchingSavedItem.amount;
              _stockReturnItems[i].unitPrice = matchingSavedItem.unitPrice;
              _stockReturnItems[i].stockReturnId =
                  matchingSavedItem.stockReturnId;
            } else {
              _stockReturnItems[i].isChecked = false;
            }
          }

          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future deleteExpense(BuildContext context, int id) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
        endPoint: "${ApiEndpoints.deleteExpenseManagement}/$id",
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        searchExpense('', context);
        searchExpenseController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense deleted successfully')),
        );
        GlobalLoader.stopLoader(context);

        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete expense')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<List<ExpenseModel>> searchExpense(
      String query, BuildContext context) async {
    _expenseModelList = [];
    // isLoading = true;
    GlobalLoader.showLoader(context);
    _notify();

    try {
      final response = await _apiClient.get(
          endPoint: '${ApiEndpoints.getExpenseManagement}?Expense_Head=$query');

      if (response.statusCode == 200) {
        final data = response.data["data"];

        if (data != null) {
          _expenseModelList = (data as List<dynamic>)
              .map((item) => ExpenseModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    } finally {
      GlobalLoader.stopLoader(context);
      _notify();
    }
    return _expenseModelList;
  }

  Future<List<ExpenseModel>> getExpenseReport(BuildContext context) async {
    _expenseModelList = [];
    _expenseHeaderModel = ExpenseHeaderModel();
    _notify();
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String userId = preferences.getString('userId') ?? "";

    try {
      final response = await _apiClient.get(
          endPoint:
              "${ApiEndpoints.getExpenseReport}?reference_id=$userId&from_date=$_fromDateS&to_date=$_toDateS");

      if (response.statusCode == 200) {
        final data = response.data["expense_data"];
        final headerData = response.data["header_data"] as List<dynamic>?;

        if (data != null) {
          _expenseModelList = (data as List<dynamic>)
              .map((item) => ExpenseModel.fromJson(item))
              .toList();
          _notify();
        }
        if (headerData != null) {
          _expenseHeaderModel = ExpenseHeaderModel.fromJson(headerData[0]);
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return _expenseModelList;
  }

  void savePayment(PaymentModel paymentModel, BuildContext context) async {
    try {
      GlobalLoader.showLoader(context);

      var data = paymentModel.toJson();
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.savePayment, data: data);

      if (response!.statusCode == 200) {
        final data = response.data;
        context
            .read<CustomerDetailsBloc>()
            .add(const LoadCustomerPaymentsEvent(''));
        Navigator.pop(context);
        GlobalLoader.stopLoader(context);
        print(data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        GlobalLoader.stopLoader(context);
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      GlobalLoader.stopLoader(context);
    }
  }

// void savePayment(ReceiptModel paymentModel, BuildContext context) async {
//   try {
//     GlobalLoader.showLoader(context);
//
//     var data = paymentModel.toJson();
//     final response = await _apiClient.post(
//         endPoint: ApiEndpoints.saveReceiptUrl, data: data);
//
//     if (response!.statusCode == 200) {
//       final data = response.data;
//       searchPayment('', context);
//       Navigator.pop(context);
//       GlobalLoader.stopLoader(context);
//       print(data);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Server Error')),
//       );
//       GlobalLoader.stopLoader(context);
//     }
//   } catch (e) {
//     print('Exception occurred: $e');
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('An error occurred')),
//     );
//     GlobalLoader.stopLoader(context);
//   }
// }

// Future<List<ReceiptModel>> searchPayment(
//     String query, BuildContext context) async {
//   _paymentModelList = [];
//   _notify();
//
//   // try {
//     final response = await _apiClient.get(
//         endPoint: '${ApiEndpoints.getReceiptList}?Customer_Name=$query');
//
//     if (response.statusCode == 200) {
//       final data = response.data["data"];
//
//       if (data != null) {
//         _paymentModelList = (data as List<dynamic>)
//             .map((item) => ReceiptModel.fromJson(item))
//             .toList();
//         _notify();
//       }
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Server Error')),
//       );
//     }
//   // } catch (e) {
//   //   print('Exception occurred: $e');
//   //   ScaffoldMessenger.of(context).showSnackBar(
//   //     const SnackBar(content: Text('An error occurred')),
//   //   );
//   // }
//   return _paymentModelList;
// }

// Future deletePayment(BuildContext context, int id) async {
//   try {
//     GlobalLoader.showLoader(context);
//     final response = await _apiClient.post(
//       endPoint: "${ApiEndpoints.deletePaymentManagement}/$id",
//     );
//
//     if (response != null && response.statusCode == 200) {
//       final data = response.data;
//
//       searchPayment('', context);
//       searchPaymentController.clear();
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Payment deleted successfully')),
//       );
//       GlobalLoader.stopLoader(context);
//
//       _notify();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Failed to delete Payment')),
//       );
//     }
//   } catch (e) {
//     print('Exception occurred: $e');
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('An error occurred')),
//     );
//   }
// }
}

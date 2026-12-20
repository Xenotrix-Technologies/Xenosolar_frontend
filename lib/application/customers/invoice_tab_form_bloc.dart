import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/get_quotation_master_id_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/hsn_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/invoice_print_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/invoice_tab_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';

part 'invoice_tab_form_bloc.freezed.dart';

@freezed
sealed class InvoiceTabFormEvent with _$InvoiceTabFormEvent {
  const factory InvoiceTabFormEvent.refresh() = _Refresh;
}

@freezed
abstract class InvoiceTabFormState with _$InvoiceTabFormState {
  const factory InvoiceTabFormState({
    @Default(0) int revision,
  }) = _InvoiceTabFormState;
}

class InvoiceTabFormBloc
    extends Bloc<InvoiceTabFormEvent, InvoiceTabFormState> {
  final ApiClient _apiClient;

  InvoiceTabFormBloc(this._apiClient) : super(const InvoiceTabFormState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
  }

  void _notify() {
    if (!isClosed) {
      add(const InvoiceTabFormEvent.refresh());
    }
  }

  // invoice master
  final TextEditingController invoiceNoInvoiceController =
      TextEditingController();
  final TextEditingController invoiceDateInvoiceController =
      TextEditingController();
  final TextEditingController addressInvoiceController =
      TextEditingController();

  // invoice details
  final TextEditingController itemNameInvoiceController =
      TextEditingController();
  final TextEditingController hsnInvoiceController = TextEditingController();
  final TextEditingController quantityInvoiceController =
      TextEditingController();
  final TextEditingController priceInvoiceController = TextEditingController();
  final TextEditingController amountInvoiceController = TextEditingController();
  final TextEditingController discountInvoiceController =
      TextEditingController();
  final TextEditingController discountAmountInvoiceController =
      TextEditingController();
  final TextEditingController netValueInvoiceController =
      TextEditingController();
  final TextEditingController descriptionInvoiceController =
      TextEditingController();
  final TextEditingController cgstInvoiceController = TextEditingController();
  final TextEditingController sgstInvoiceController = TextEditingController();
  final TextEditingController gstInvoiceController = TextEditingController();
  final TextEditingController igstInvoiceController = TextEditingController();
  final TextEditingController cgstPerInvoiceController =
      TextEditingController();
  final TextEditingController sgstPerInvoiceController =
      TextEditingController();
  final TextEditingController gstPerInvoiceController = TextEditingController();
  final TextEditingController igstPerInvoiceController =
      TextEditingController();
  final TextEditingController totalAmountInvoiceController =
      TextEditingController();
  final TextEditingController quotationNoController = TextEditingController();

  final TextEditingController ewayInvoiceNoController = TextEditingController();
  final TextEditingController modeOfPaymentController = TextEditingController();
  final TextEditingController referenceNoController = TextEditingController();
  final TextEditingController buyerOrderNoController = TextEditingController();
  final TextEditingController dispatchedDocumentNoController =
      TextEditingController();
  final TextEditingController otherReferenceController =
      TextEditingController();
  final TextEditingController deliveryNoteDateController =
      TextEditingController();
  final TextEditingController datedController = TextEditingController();
  final TextEditingController dispatchedThroughController =
      TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final TextEditingController billOfLadingController = TextEditingController();
  final TextEditingController motorVehicleNoController =
      TextEditingController();
  final TextEditingController referenceDateController = TextEditingController();
  final TextEditingController termsOfDeliveryController =
      TextEditingController();

  int? _editItemIndex;
  final List<InvoiceItemModel> _invoiceItem = [];
  List<InvoiceItemModel> get invoiceItem => _invoiceItem;
  set invoiceItem(List<InvoiceItemModel> items) {
    _invoiceItem
      ..clear()
      ..addAll(items);
  }

  List<InvoiceTabModel> _invoiceList = [];
  List<InvoiceTabModel> get invoiceList => _invoiceList;
  List<InvoiceTabModel> _invoiceDetails = [];
  List<InvoiceTabModel> get invoiceDetails => _invoiceDetails;
  double grandTotal = 0.0;
  double totalCGST = 0.0;
  double totalSGST = 0.0;
  double totalGST = 0.0;
  double totalDiscount = 0.0;
  double totalTaxableAmount = 0.0;
  double finalGrandTotal = 0.0;
  HSNResponse? _hsnDetails;
  HSNResponse? get hsnDetails => _hsnDetails;

  List<ItemListModel> _itemListPurchase = [];
  List<ItemListModel> get itemListPurchase => _itemListPurchase;
  int? _itemId;
  int? get itemId => _itemId;
  int? _stockId;
  int? get stockId => _stockId;
  int? _invoiceDetailsId;
  int? get invoiceDetailsId => _invoiceDetailsId;
  int? _quotationNoId;
  int? get quotationNoId => _quotationNoId;

  List<InvoicePrintItemModel> _invoicePrintItems = [];
  List<InvoicePrintItemModel> get invoicePrintItems => _invoicePrintItems;

  List<GetQuotationbyMasterIdmodel> _quotaionNoData = [];
  List<GetQuotationbyMasterIdmodel> get quotaionNoData => _quotaionNoData;

  void setSelectedQuotationNoId(int id) {
    _quotationNoId = id;
    _notify();
  }

  void setSelectedPurchaseItemId(int id) {
    _itemId = id;
    _notify();
  }

  void setSelectedStockId(int id) {
    _stockId = id;
    _notify();
  }

  void setSelectedInvoiceDetailsId(int id) {
    _invoiceDetailsId = id;
    _notify();
  }

  void updateCalculations() {
    double quantity = double.tryParse(quantityInvoiceController.text) ?? 0;
    double price = double.tryParse(priceInvoiceController.text) ?? 0;
    double discountAmount =
        double.tryParse(discountInvoiceController.text) ?? 0;

    double amount = quantity * price;
    amountInvoiceController.text = amount.toStringAsFixed(2);

    double netValue = amount - discountAmount;
    netValueInvoiceController.text = netValue.toStringAsFixed(2);

    double cgstPer = (double.tryParse(gstPerInvoiceController.text) ?? 0.0) / 2;
    double sgstPer = (double.tryParse(gstPerInvoiceController.text) ?? 0.0) / 2;
    sgstPerInvoiceController.text = sgstPer.toStringAsFixed(2);
    cgstPerInvoiceController.text = cgstPer.toStringAsFixed(2);

    double cgst = (netValue * cgstPer) / 100;
    double sgst = (netValue * sgstPer) / 100;
    cgstInvoiceController.text = cgst.toStringAsFixed(2);
    sgstInvoiceController.text = sgst.toStringAsFixed(2);

    double totalGst = cgst + sgst;
    gstInvoiceController.text = totalGst.toStringAsFixed(2);

    totalAmountInvoiceController.text =
        (netValue + totalGst).toStringAsFixed(2);
  }

  void addOrUpdateInvoiceItem(InvoiceItemModel item) {
    if (_editItemIndex != null &&
        _editItemIndex! >= 0 &&
        _editItemIndex! < _invoiceItem.length) {
      _invoiceItem[_editItemIndex!] = item;
      setSelectedInvoiceDetailsId(item.invoiceDetailsId);
    } else {
      _invoiceItem.add(item);
      setSelectedInvoiceDetailsId(item.invoiceDetailsId);
    }
    _editItemIndex = null;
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

    for (var item in _invoiceItem) {
      grandTotal += double.tryParse(item.amount) ?? 0.0;
      totalCGST += double.tryParse(item.cgstAmount) ?? 0.0;
      totalSGST += double.tryParse(item.sgstAmount) ?? 0.0;
      totalGST += double.tryParse(item.gstAmount) ?? 0.0;
      totalTaxableAmount += double.tryParse(item.taxableAmount) ?? 0.0;
      totalDiscount += double.tryParse(item.discount) ?? 0.0;
      finalGrandTotal += double.tryParse(item.totalAmount) ?? 0.0;
    }

    _notify();
  }

  void editInvoiceItem(int index) {
    if (index >= 0 && index < _invoiceItem.length) {
      InvoiceItemModel item = _invoiceItem[index];
      _editItemIndex = index;

      itemNameInvoiceController.text = item.itemName;
      hsnInvoiceController.text = item.hsnCode;
      gstInvoiceController.text = item.gstAmount;
      cgstInvoiceController.text = item.cgstAmount;
      sgstInvoiceController.text = item.sgstAmount;
      priceInvoiceController.text = item.rate;
      quantityInvoiceController.text = item.quantity;
      amountInvoiceController.text = item.amount;
      discountInvoiceController.text = item.discount;
      discountAmountInvoiceController.text = item.discount;
      netValueInvoiceController.text = item.taxableAmount;
      totalAmountInvoiceController.text = item.totalAmount;
      _invoiceDetailsId = item.invoiceDetailsId;

      _notify();
    }
  }

  void removeInvoiceItem(int index) {
    if (index >= 0 && index < _invoiceItem.length) {
      _invoiceItem.removeAt(index);
      calculateGrandTotal();
      _notify();
    }
  }

  void resetInvoiceItems() {
    _invoiceItem.clear();
    grandTotal = 0.0;
    totalCGST = 0.0;
    totalSGST = 0.0;
    totalGST = 0.0;
    totalDiscount = 0.0;
    totalTaxableAmount = 0.0;
    finalGrandTotal = 0.0;
    _notify();
  }

  void clearInvoiceItemFields() {
    itemNameInvoiceController.clear();
    cgstInvoiceController.clear();
    sgstInvoiceController.clear();
    gstInvoiceController.clear();
    priceInvoiceController.clear();
    quantityInvoiceController.clear();
    amountInvoiceController.clear();
    discountInvoiceController.clear();
    discountAmountInvoiceController.clear();
    netValueInvoiceController.clear();
    totalAmountInvoiceController.clear();
    hsnInvoiceController.clear();

    _itemId = null;
    _invoiceDetailsId = null;
    _stockId = null;
  }

  void resetInvoiceValues() {
    addressInvoiceController.clear();
    invoiceNoInvoiceController.clear();
    invoiceDateInvoiceController.clear();
    descriptionInvoiceController.clear();
    quotationNoController.clear();
    ewayInvoiceNoController.clear();
    modeOfPaymentController.clear();
    referenceNoController.clear();
    buyerOrderNoController.clear();
    dispatchedDocumentNoController.clear();
    otherReferenceController.clear();
    deliveryNoteDateController.clear();
    datedController.clear();
    dispatchedThroughController.clear();
    destinationController.clear();
    billOfLadingController.clear();
    motorVehicleNoController.clear();
    referenceDateController.clear();
    termsOfDeliveryController.clear();

    _quotationNoId = null;
    resetEditState();
    _notify();
  }

  void resetEditState() {
    _editItemIndex = null;
    clearInvoiceItemFields();
    _notify();
  }

  Future<void> saveInvoiceTab({
    required String customerId,
    required BuildContext context,
    required dynamic data,
  }) async {
    try {
      await GlobalLoader.showLoader(context);

      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveInvoiceTab,
        data: data,
      );

      if (response != null && response.statusCode == 200) {
        final resData = response.data;
        if (resData != null) {
          final message = resData['message']?.toString() ?? "";
          final error = resData['error']?.toString() ?? "";
          if (error == 'true') {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message)),
              );
            }
          } else {
            if (context.mounted) {
              await getInvoiceByCustomer(customerId, context);
              if (context.mounted) Navigator.pop(context);
            }
          }
        }
        GlobalLoader.stopLoader(context);
      } else {
        GlobalLoader.stopLoader(context);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
      }
    } catch (e) {
      GlobalLoader.stopLoader(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
    }
  }

  Future<void> getInvoiceByCustomer(
      String customerId, BuildContext context) async {
    try {
      final response = await _apiClient.get(
        endPoint:
            '${ApiEndpoints.getInvoiceByCustomer}?Customer_Id=$customerId',
      );
      if (response.statusCode == 200 && response.data != null) {
        _invoiceList = (response.data as List<dynamic>)
            .map((item) => InvoiceTabModel.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching invoices: $e');
    } finally {
      _notify();
    }
  }

  Future<void> getInvoiceDetails(
      String invoiceMasterId, BuildContext context) async {
    try {
      final response = await _apiClient.get(
        endPoint:
            '${ApiEndpoints.getInvoiceDetails}?invoice_master_id=$invoiceMasterId',
      );
      if (response.statusCode == 200 && response.data != null) {
        final newData = response.data[0];
        _invoiceDetails = (newData as List<dynamic>)
            .map((item) => InvoiceTabModel.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching invoice details: $e');
    } finally {
      _notify();
    }
  }

  Future<void> deleteInvoice(
      String invoiceId, String customerId, BuildContext context) async {
    try {
      final response = await _apiClient.delete(
        endPoint: '${ApiEndpoints.deleteInvoiceTab}/$invoiceId',
      );
      if (response != null && response.statusCode == 200 && context.mounted) {
        await getInvoiceByCustomer(customerId, context);
      }
    } catch (e) {
      debugPrint('Error deleting invoice: $e');
    } finally {
      _notify();
    }
  }

  Future<void> getHSNDetails(
      String invoiceMasterId, BuildContext context) async {
    try {
      final response = await _apiClient.get(
        endPoint: '${ApiEndpoints.getHSNDetails}/$invoiceMasterId',
      );
      if (response.statusCode == 200 && response.data != null) {
        _hsnDetails = HSNResponse.fromJson(response.data);
      }
    } catch (e) {
      debugPrint('Error fetching HSN details: $e');
    } finally {
      _notify();
    }
  }

  Future<void> getInvoicePrintItems(
      String invoiceMasterId, BuildContext context) async {
    try {
      final response = await _apiClient.get(
        endPoint:
            '${ApiEndpoints.getInvoicePrintItems}?invoice_master_id=$invoiceMasterId',
      );
      if (response.statusCode == 200 && response.data != null) {
        _invoicePrintItems = (response.data as List<dynamic>)
            .map((item) => InvoicePrintItemModel.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching invoice print items: $e');
    } finally {
      _notify();
    }
  }

  Future<void> searchItemListPurchase(BuildContext context) async {
    try {
      final response =
          await _apiClient.get(endPoint: ApiEndpoints.getAllItemsInvoice);
      if (response.statusCode == 200 && response.data != null) {
        final dataitem = response.data['data'];
        _itemListPurchase = (dataitem as List<dynamic>)
            .map((item) => ItemListModel.fromJson(item))
            .toList();
        _notify();
      }
    } catch (e) {
      debugPrint('Error fetching invoice items: $e');
    }
  }

  Future<void> searchQutationNo(BuildContext context, String customerId) async {
    try {
      final response = await _apiClient.get(
        endPoint: '${ApiEndpoints.getQuotationDropDown}/$customerId',
      );
      if (response.statusCode == 200 && response.data != null) {
        final dataitem = response.data['data'][0];
        _quotaionNoData = (dataitem as List<dynamic>)
            .map((item) => GetQuotationbyMasterIdmodel.fromJson(item))
            .toList();
        _notify();
      }
    } catch (e) {
      debugPrint('Error fetching quotation numbers: $e');
    }
  }

  Future<void> getItemsFromQuotation(String id) async {
    try {
      final response = await _apiClient.get(
        endPoint: '${ApiEndpoints.getQuotationItems}/$id',
      );
      if (response.statusCode == 200 && response.data != null) {
        final dataitem = response.data['data'][0]['invoice_details'] ?? [];
        List<InvoiceItemModel> itemFromQuotation = (dataitem as List<dynamic>)
            .map((item) => InvoiceItemModel.fromJson(item))
            .toList();
        for (var item in itemFromQuotation) {
          addOrUpdateInvoiceItem(item);
        }
        calculateGrandTotal();
        _notify();
      }
    } catch (e) {
      debugPrint('Error fetching items from quotation: $e');
    }
  }

  @override
  Future<void> close() {
    invoiceNoInvoiceController.dispose();
    invoiceDateInvoiceController.dispose();
    addressInvoiceController.dispose();
    itemNameInvoiceController.dispose();
    hsnInvoiceController.dispose();
    quantityInvoiceController.dispose();
    priceInvoiceController.dispose();
    amountInvoiceController.dispose();
    discountInvoiceController.dispose();
    discountAmountInvoiceController.dispose();
    netValueInvoiceController.dispose();
    descriptionInvoiceController.dispose();
    cgstInvoiceController.dispose();
    sgstInvoiceController.dispose();
    gstInvoiceController.dispose();
    igstInvoiceController.dispose();
    cgstPerInvoiceController.dispose();
    sgstPerInvoiceController.dispose();
    gstPerInvoiceController.dispose();
    igstPerInvoiceController.dispose();
    totalAmountInvoiceController.dispose();
    quotationNoController.dispose();
    ewayInvoiceNoController.dispose();
    modeOfPaymentController.dispose();
    referenceNoController.dispose();
    buyerOrderNoController.dispose();
    dispatchedDocumentNoController.dispose();
    otherReferenceController.dispose();
    deliveryNoteDateController.dispose();
    datedController.dispose();
    dispatchedThroughController.dispose();
    destinationController.dispose();
    billOfLadingController.dispose();
    motorVehicleNoController.dispose();
    referenceDateController.dispose();
    termsOfDeliveryController.dispose();
    return super.close();
  }
}

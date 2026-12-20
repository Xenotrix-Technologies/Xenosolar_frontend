import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/hsn_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/invoice_print_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/invoice_tab_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_model.dart';

abstract class InvoiceTabEvent extends Equatable {
  const InvoiceTabEvent();
  @override
  List<Object?> get props => [];
}

class LoadCustomerInvoicesEvent extends InvoiceTabEvent {
  final String customerId;
  const LoadCustomerInvoicesEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadInvoiceDetailsEvent extends InvoiceTabEvent {
  final String invoiceMasterId;
  const LoadInvoiceDetailsEvent(this.invoiceMasterId);
  @override
  List<Object?> get props => [invoiceMasterId];
}

class SaveInvoiceTabEvent extends InvoiceTabEvent {
  final String customerId;
  final Map<String, dynamic> data;
  const SaveInvoiceTabEvent({required this.customerId, required this.data});
  @override
  List<Object?> get props => [customerId, data];
}

class DeleteInvoiceTabEvent extends InvoiceTabEvent {
  final String invoiceId;
  final String customerId;
  const DeleteInvoiceTabEvent(this.invoiceId, this.customerId);
  @override
  List<Object?> get props => [invoiceId, customerId];
}

class LoadHsnAndPrintItemsEvent extends InvoiceTabEvent {
  final String invoiceMasterId;
  const LoadHsnAndPrintItemsEvent(this.invoiceMasterId);
  @override
  List<Object?> get props => [invoiceMasterId];
}

class LoadInvoicePurchaseItemsEvent extends InvoiceTabEvent {
  const LoadInvoicePurchaseItemsEvent();
}

class LoadItemsFromQuotationEvent extends InvoiceTabEvent {
  final String quotationId;
  const LoadItemsFromQuotationEvent(this.quotationId);
  @override
  List<Object?> get props => [quotationId];
}

class InvoiceTabState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final List<InvoiceTabModel> invoiceList;
  final List<InvoiceTabModel> invoiceDetails;
  final List<HSNModel> hsnList;
  final List<InvoicePrintItemModel> printItems;
  final List<ItemListModel> itemListPurchase;
  final List<Item> quotationItems;
  final String? errorMessage;
  final bool saveSuccess;

  const InvoiceTabState({
    this.isLoading = false,
    this.isSaving = false,
    this.invoiceList = const [],
    this.invoiceDetails = const [],
    this.hsnList = const [],
    this.printItems = const [],
    this.itemListPurchase = const [],
    this.quotationItems = const [],
    this.errorMessage,
    this.saveSuccess = false,
  });

  InvoiceTabState copyWith({
    bool? isLoading,
    bool? isSaving,
    List<InvoiceTabModel>? invoiceList,
    List<InvoiceTabModel>? invoiceDetails,
    List<HSNModel>? hsnList,
    List<InvoicePrintItemModel>? printItems,
    List<ItemListModel>? itemListPurchase,
    List<Item>? quotationItems,
    String? errorMessage,
    bool clearError = false,
    bool? saveSuccess,
  }) {
    return InvoiceTabState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      invoiceList: invoiceList ?? this.invoiceList,
      invoiceDetails: invoiceDetails ?? this.invoiceDetails,
      hsnList: hsnList ?? this.hsnList,
      printItems: printItems ?? this.printItems,
      itemListPurchase: itemListPurchase ?? this.itemListPurchase,
      quotationItems: quotationItems ?? this.quotationItems,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      saveSuccess: saveSuccess ?? this.saveSuccess,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        invoiceList,
        invoiceDetails,
        hsnList,
        printItems,
        itemListPurchase,
        quotationItems,
        errorMessage,
        saveSuccess,
      ];
}

class InvoiceTabBloc extends Bloc<InvoiceTabEvent, InvoiceTabState> {
  final CustomerRepository _repository;

  InvoiceTabBloc(this._repository) : super(const InvoiceTabState()) {
    on<LoadCustomerInvoicesEvent>(_onLoadInvoices);
    on<LoadInvoiceDetailsEvent>(_onLoadDetails);
    on<SaveInvoiceTabEvent>(_onSave);
    on<DeleteInvoiceTabEvent>(_onDelete);
    on<LoadHsnAndPrintItemsEvent>(_onLoadHsnAndPrint);
    on<LoadInvoicePurchaseItemsEvent>(_onLoadPurchaseItems);
    on<LoadItemsFromQuotationEvent>(_onLoadQuotationItems);
  }

  Future<void> _onLoadInvoices(
    LoadCustomerInvoicesEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, saveSuccess: false));
    try {
      final list = await _repository.getInvoiceByCustomer(event.customerId);
      emit(state.copyWith(isLoading: false, invoiceList: list));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadDetails(
    LoadInvoiceDetailsEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final list = await _repository.getInvoiceDetails(event.invoiceMasterId);
      emit(state.copyWith(isLoading: false, invoiceDetails: list));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSave(
    SaveInvoiceTabEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true, saveSuccess: false));
    try {
      final result = await _repository.saveInvoiceTab(event.data);
      if (result.success) {
        final list = await _repository.getInvoiceByCustomer(event.customerId);
        emit(state.copyWith(
          isSaving: false,
          invoiceList: list,
          saveSuccess: true,
        ));
      } else {
        emit(state.copyWith(
          isSaving: false,
          errorMessage: result.message,
        ));
      }
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteInvoiceTabEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    try {
      final ok = await _repository.deleteInvoiceTab(event.invoiceId);
      if (ok) {
        final list = await _repository.getInvoiceByCustomer(event.customerId);
        emit(state.copyWith(invoiceList: list));
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadHsnAndPrint(
    LoadHsnAndPrintItemsEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    try {
      final hsn = await _repository.getHSNDetails(event.invoiceMasterId);
      final items =
          await _repository.getInvoicePrintItems(event.invoiceMasterId);
      emit(state.copyWith(hsnList: hsn, printItems: items));
    } catch (_) {}
  }

  Future<void> _onLoadPurchaseItems(
    LoadInvoicePurchaseItemsEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    try {
      final items = await _repository.searchItemListPurchase();
      emit(state.copyWith(itemListPurchase: items));
    } catch (_) {}
  }

  Future<void> _onLoadQuotationItems(
    LoadItemsFromQuotationEvent event,
    Emitter<InvoiceTabState> emit,
  ) async {
    try {
      final items = await _repository.getItemsFromQuotation(event.quotationId);
      emit(state.copyWith(quotationItems: items));
    } catch (_) {}
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/inventory/repositories/inventory_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/Sales_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_return_model.dart';

abstract class InventoryEvent extends Equatable {
  const InventoryEvent();
  @override
  List<Object?> get props => [];
}

class LoadItemsEvent extends InventoryEvent {
  final String search;
  const LoadItemsEvent({this.search = ''});
  @override
  List<Object?> get props => [search];
}

class SaveItemEvent extends InventoryEvent {
  final Map<String, dynamic> payload;
  const SaveItemEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteItemEvent extends InventoryEvent {
  final String itemId;
  const DeleteItemEvent(this.itemId);
  @override
  List<Object?> get props => [itemId];
}

class LoadStockListEvent extends InventoryEvent {
  const LoadStockListEvent();
}

class LoadStockUseEvent extends InventoryEvent {
  final String customerId;
  const LoadStockUseEvent({this.customerId = '0'});
  @override
  List<Object?> get props => [customerId];
}

class SaveStockUseEvent extends InventoryEvent {
  final Map<String, dynamic> payload;
  const SaveStockUseEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteStockUseEvent extends InventoryEvent {
  final String masterId;
  const DeleteStockUseEvent(this.masterId);
  @override
  List<Object?> get props => [masterId];
}

class LoadStockReturnEvent extends InventoryEvent {
  final String customerId;
  const LoadStockReturnEvent({this.customerId = '0'});
  @override
  List<Object?> get props => [customerId];
}

class SaveStockReturnEvent extends InventoryEvent {
  final Map<String, dynamic> payload;
  const SaveStockReturnEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteStockReturnEvent extends InventoryEvent {
  final String masterId;
  const DeleteStockReturnEvent(this.masterId);
  @override
  List<Object?> get props => [masterId];
}

class LoadPurchasesEvent extends InventoryEvent {
  const LoadPurchasesEvent();
}

class SavePurchaseEvent extends InventoryEvent {
  final Map<String, dynamic> payload;
  const SavePurchaseEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeletePurchaseEvent extends InventoryEvent {
  final String masterId;
  const DeletePurchaseEvent(this.masterId);
  @override
  List<Object?> get props => [masterId];
}

class LoadSalesEvent extends InventoryEvent {
  const LoadSalesEvent();
}

class SaveSalesEvent extends InventoryEvent {
  final Map<String, dynamic> payload;
  const SaveSalesEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteSalesEvent extends InventoryEvent {
  final String masterId;
  const DeleteSalesEvent(this.masterId);
  @override
  List<Object?> get props => [masterId];
}

class LoadExpenseManagementEvent extends InventoryEvent {
  final String search;
  const LoadExpenseManagementEvent({this.search = ''});
  @override
  List<Object?> get props => [search];
}

class SaveExpenseManagementEvent extends InventoryEvent {
  final Map<String, dynamic> payload;
  const SaveExpenseManagementEvent(this.payload);
  @override
  List<Object?> get props => [payload];
}

class DeleteExpenseManagementEvent extends InventoryEvent {
  final String expenseId;
  const DeleteExpenseManagementEvent(this.expenseId);
  @override
  List<Object?> get props => [expenseId];
}

class InventoryState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final List<ItemListModel> itemList;
  final List<StockEntry> stockList;
  final List<StockUseModel> stockUseList;
  final List<StockReturnModel> stockReturnList;
  final List<PurchaseModel> purchaseList;
  final List<SalesModel> salesList;
  final List<ExpenseModel> expenseList;
  final List<ExpenseTypeModel> expenseTypes;
  final String? errorMessage;

  const InventoryState({
    this.isLoading = false,
    this.isSaving = false,
    this.itemList = const [],
    this.stockList = const [],
    this.stockUseList = const [],
    this.stockReturnList = const [],
    this.purchaseList = const [],
    this.salesList = const [],
    this.expenseList = const [],
    this.expenseTypes = const [],
    this.errorMessage,
  });

  InventoryState copyWith({
    bool? isLoading,
    bool? isSaving,
    List<ItemListModel>? itemList,
    List<StockEntry>? stockList,
    List<StockUseModel>? stockUseList,
    List<StockReturnModel>? stockReturnList,
    List<PurchaseModel>? purchaseList,
    List<SalesModel>? salesList,
    List<ExpenseModel>? expenseList,
    List<ExpenseTypeModel>? expenseTypes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InventoryState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      itemList: itemList ?? this.itemList,
      stockList: stockList ?? this.stockList,
      stockUseList: stockUseList ?? this.stockUseList,
      stockReturnList: stockReturnList ?? this.stockReturnList,
      purchaseList: purchaseList ?? this.purchaseList,
      salesList: salesList ?? this.salesList,
      expenseList: expenseList ?? this.expenseList,
      expenseTypes: expenseTypes ?? this.expenseTypes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        itemList,
        stockList,
        stockUseList,
        stockReturnList,
        purchaseList,
        salesList,
        expenseList,
        expenseTypes,
        errorMessage,
      ];
}

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final InventoryRepository _repository;

  InventoryBloc(this._repository) : super(const InventoryState()) {
    on<LoadItemsEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getItemList(search: e.search);
      emit(state.copyWith(isLoading: false, itemList: list));
    });
    on<SaveItemEvent>((e, emit) async {
      emit(state.copyWith(isSaving: true));
      await _repository.saveItem(e.payload);
      final list = await _repository.getItemList();
      emit(state.copyWith(isSaving: false, itemList: list));
    });
    on<DeleteItemEvent>((e, emit) async {
      await _repository.deleteItem(e.itemId);
      final list = await _repository.getItemList();
      emit(state.copyWith(itemList: list));
    });
    on<LoadStockListEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getStockList();
      emit(state.copyWith(isLoading: false, stockList: list));
    });
    on<LoadStockUseEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getStockUse(customerId: e.customerId);
      emit(state.copyWith(isLoading: false, stockUseList: list));
    });
    on<SaveStockUseEvent>((e, emit) async {
      emit(state.copyWith(isSaving: true));
      await _repository.saveStockUse(e.payload);
      final list = await _repository.getStockUse();
      emit(state.copyWith(isSaving: false, stockUseList: list));
    });
    on<DeleteStockUseEvent>((e, emit) async {
      await _repository.deleteStockUse(e.masterId);
      final list = await _repository.getStockUse();
      emit(state.copyWith(stockUseList: list));
    });
    on<LoadStockReturnEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getStockReturn(customerId: e.customerId);
      emit(state.copyWith(isLoading: false, stockReturnList: list));
    });
    on<SaveStockReturnEvent>((e, emit) async {
      emit(state.copyWith(isSaving: true));
      await _repository.saveStockReturn(e.payload);
      final list = await _repository.getStockReturn();
      emit(state.copyWith(isSaving: false, stockReturnList: list));
    });
    on<DeleteStockReturnEvent>((e, emit) async {
      await _repository.deleteStockReturn(e.masterId);
      final list = await _repository.getStockReturn();
      emit(state.copyWith(stockReturnList: list));
    });
    on<LoadPurchasesEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getPurchaseDataMaster();
      emit(state.copyWith(isLoading: false, purchaseList: list));
    });
    on<SavePurchaseEvent>((e, emit) async {
      emit(state.copyWith(isSaving: true));
      await _repository.savePurchase(e.payload);
      final list = await _repository.getPurchaseDataMaster();
      emit(state.copyWith(isSaving: false, purchaseList: list));
    });
    on<DeletePurchaseEvent>((e, emit) async {
      await _repository.deletePurchase(e.masterId);
      final list = await _repository.getPurchaseDataMaster();
      emit(state.copyWith(purchaseList: list));
    });
    on<LoadSalesEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getSalesDataMaster();
      emit(state.copyWith(isLoading: false, salesList: list));
    });
    on<SaveSalesEvent>((e, emit) async {
      emit(state.copyWith(isSaving: true));
      await _repository.saveSales(e.payload);
      final list = await _repository.getSalesDataMaster();
      emit(state.copyWith(isSaving: false, salesList: list));
    });
    on<DeleteSalesEvent>((e, emit) async {
      await _repository.deleteSales(e.masterId);
      final list = await _repository.getSalesDataMaster();
      emit(state.copyWith(salesList: list));
    });
    on<LoadExpenseManagementEvent>((e, emit) async {
      emit(state.copyWith(isLoading: true));
      final list = await _repository.getExpenseManagement(search: e.search);
      final types = await _repository.getExpenseTypes();
      emit(state.copyWith(
        isLoading: false,
        expenseList: list,
        expenseTypes: types,
      ));
    });
    on<SaveExpenseManagementEvent>((e, emit) async {
      emit(state.copyWith(isSaving: true));
      await _repository.saveExpenseManagement(e.payload);
      final list = await _repository.getExpenseManagement();
      emit(state.copyWith(isSaving: false, expenseList: list));
    });
    on<DeleteExpenseManagementEvent>((e, emit) async {
      await _repository.deleteExpenseManagement(e.expenseId);
      final list = await _repository.getExpenseManagement();
      emit(state.copyWith(expenseList: list));
    });
  }
}

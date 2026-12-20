import 'package:xeno_crm_flutter/domain/inventory/repositories/inventory_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/datasources/inventory_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/Sales_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/item_lists_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/item_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/sales_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_return_model.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource _remoteDataSource;

  InventoryRepositoryImpl(this._remoteDataSource);

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'] as List;
    return [];
  }

  @override
  Future<List<ItemListModel>> getItemList({String search = ''}) async {
    final res = await _remoteDataSource.getItemList(search: search);
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ItemListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<Item>> getItemsDropdown() async {
    final res = await _remoteDataSource.getItemsDropdown();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data).map((e) => Item.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<List<ItemTypeModel>> getItemTypeDropdown() async {
    final res = await _remoteDataSource.getItemTypeDropdown();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ItemTypeModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ItemListModel>> getItemListStock() async {
    final res = await _remoteDataSource.getItemListStock();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ItemListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ItemListModel>> getItemListPurchase() async {
    final res = await _remoteDataSource.getItemListPurchase();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ItemListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ItemListModel>> getAllItemsSales() async {
    final res = await _remoteDataSource.getAllItemsSales();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ItemListModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ItemListStock>> getItemMaterials(String itemId) async {
    final res = await _remoteDataSource.getItemMaterials(itemId);
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ItemListStock.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveItem(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.saveItem(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<bool> deleteItem(String itemId) async {
    final res = await _remoteDataSource.deleteItem(itemId);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<StockEntry>> getStockList() async {
    final res = await _remoteDataSource.getStockList();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => StockEntry.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveStock(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.saveStock(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<StockUseModel>> getStockUse({
    String customerId = '0',
    String fromDate = '',
    String toDate = '',
  }) async {
    final res = await _remoteDataSource.getStockUse(
      customerId: customerId,
      fromDate: fromDate,
      toDate: toDate,
    );
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => StockUseModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<dynamic> getStockUseDetails(String masterId) async {
    final res = await _remoteDataSource.getStockUseDetails(masterId);
    return res.statusCode == 200 ? res.data : null;
  }

  @override
  Future<bool> saveStockUse(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.saveStockUse(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<bool> deleteStockUse(String masterId) async {
    final res = await _remoteDataSource.deleteStockUse(masterId);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<StockReturnModel>> getStockReturn({
    String customerId = '0',
    String fromDate = '',
    String toDate = '',
  }) async {
    final res = await _remoteDataSource.getStockReturn(
      customerId: customerId,
      fromDate: fromDate,
      toDate: toDate,
    );
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => StockReturnModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<dynamic> getStockReturnDetails(String masterId) async {
    final res = await _remoteDataSource.getStockReturnDetails(masterId);
    return res.statusCode == 200 ? res.data : null;
  }

  @override
  Future<bool> saveStockReturn(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.saveStockReturn(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<bool> deleteStockReturn(String masterId) async {
    final res = await _remoteDataSource.deleteStockReturn(masterId);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<PurchaseModel>> getPurchaseDataMaster() async {
    final res = await _remoteDataSource.getPurchaseDataMaster();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => PurchaseModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<PurchaseItemModel>> getPurchaseDetails(String masterId) async {
    final res = await _remoteDataSource.getPurchaseDetails(masterId);
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => PurchaseItemModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> savePurchase(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.savePurchase(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<bool> deletePurchase(String masterId) async {
    final res = await _remoteDataSource.deletePurchase(masterId);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<SalesModel>> getSalesDataMaster() async {
    final res = await _remoteDataSource.getSalesDataMaster();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => SalesModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<SalesItemModel>> getSalesDataDetails(String masterId) async {
    final res = await _remoteDataSource.getSalesDataDetails(masterId);
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => SalesItemModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveSales(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.saveSales(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<bool> deleteSales(String masterId) async {
    final res = await _remoteDataSource.deleteSales(masterId);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<List<ExpenseModel>> getExpenseManagement({String search = ''}) async {
    final res = await _remoteDataSource.getExpenseManagement(search: search);
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ExpenseModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<List<ExpenseTypeModel>> getExpenseTypes() async {
    final res = await _remoteDataSource.getExpenseTypes();
    if (res.statusCode == 200 && res.data != null) {
      return _extractList(res.data)
          .map((e) => ExpenseTypeModel.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<bool> saveExpenseManagement(Map<String, dynamic> payload) async {
    final res = await _remoteDataSource.saveExpenseManagement(payload);
    return res != null && res.statusCode == 200;
  }

  @override
  Future<bool> deleteExpenseManagement(String expenseId) async {
    final res = await _remoteDataSource.deleteExpenseManagement(expenseId);
    return res != null && res.statusCode == 200;
  }
}

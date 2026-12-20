import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/Sales_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/item_lists_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/item_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/purchase_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/sales_item_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_model.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/models/stock_return_model.dart';

abstract class InventoryRepository {
  Future<List<ItemListModel>> getItemList({String search = ''});
  Future<List<Item>> getItemsDropdown();
  Future<List<ItemTypeModel>> getItemTypeDropdown();
  Future<List<ItemListModel>> getItemListStock();
  Future<List<ItemListModel>> getItemListPurchase();
  Future<List<ItemListModel>> getAllItemsSales();
  Future<List<ItemListStock>> getItemMaterials(String itemId);
  Future<bool> saveItem(Map<String, dynamic> payload);
  Future<bool> deleteItem(String itemId);

  Future<List<StockEntry>> getStockList();
  Future<bool> saveStock(Map<String, dynamic> payload);

  Future<List<StockUseModel>> getStockUse({
    String customerId = '0',
    String fromDate = '',
    String toDate = '',
  });
  Future<dynamic> getStockUseDetails(String masterId);
  Future<bool> saveStockUse(Map<String, dynamic> payload);
  Future<bool> deleteStockUse(String masterId);

  Future<List<StockReturnModel>> getStockReturn({
    String customerId = '0',
    String fromDate = '',
    String toDate = '',
  });
  Future<dynamic> getStockReturnDetails(String masterId);
  Future<bool> saveStockReturn(Map<String, dynamic> payload);
  Future<bool> deleteStockReturn(String masterId);

  Future<List<PurchaseModel>> getPurchaseDataMaster();
  Future<List<PurchaseItemModel>> getPurchaseDetails(String masterId);
  Future<bool> savePurchase(Map<String, dynamic> payload);
  Future<bool> deletePurchase(String masterId);

  Future<List<SalesModel>> getSalesDataMaster();
  Future<List<SalesItemModel>> getSalesDataDetails(String masterId);
  Future<bool> saveSales(Map<String, dynamic> payload);
  Future<bool> deleteSales(String masterId);

  Future<List<ExpenseModel>> getExpenseManagement({String search = ''});
  Future<List<ExpenseTypeModel>> getExpenseTypes();
  Future<bool> saveExpenseManagement(Map<String, dynamic> payload);
  Future<bool> deleteExpenseManagement(String expenseId);
}

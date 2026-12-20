import 'package:dio/dio.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';

class InventoryRemoteDataSource {
  final ApiClient _apiClient;

  InventoryRemoteDataSource(this._apiClient);

  Future<Response> getItemList({String search = ''}) => _apiClient.get(
      endPoint: ApiEndpoints.getItemList,
      queryParameters: {'Item_Name': search});

  Future<Response> getItemsDropdown() =>
      _apiClient.get(endPoint: ApiEndpoints.getItemsDropdown);

  Future<Response> getItemTypeDropdown() =>
      _apiClient.get(endPoint: ApiEndpoints.getItemTypeDropdown);

  Future<Response> getItemListStock() =>
      _apiClient.get(endPoint: ApiEndpoints.getItemListStock);

  Future<Response> getItemListPurchase() =>
      _apiClient.get(endPoint: ApiEndpoints.getItemListPurchase);

  Future<Response> getAllItemsSales() =>
      _apiClient.get(endPoint: ApiEndpoints.getAllItemsSales);

  Future<Response> getItemMaterials(String itemId) => _apiClient.get(
      endPoint: ApiEndpoints.getItemMaterials,
      queryParameters: {'Item_Id': itemId});

  Future<Response?> saveItem(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveItem, data: payload);

  Future<Response?> deleteItem(String itemId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteItem}/$itemId');

  Future<Response> getStockList() =>
      _apiClient.get(endPoint: ApiEndpoints.getStockList);

  Future<Response?> saveStock(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveStock, data: payload);

  Future<Response> getStockUse({
    String customerId = '0',
    String fromDate = '',
    String toDate = '',
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getStockUse,
        queryParameters: {
          'Customer_Id': customerId,
          'Fromdate': fromDate,
          'Todate': toDate,
        },
      );

  Future<Response> getStockUseDetails(String masterId) => _apiClient.get(
      endPoint: ApiEndpoints.getStockUseDetails,
      queryParameters: {'Stock_Use_Master_Id': masterId});

  Future<Response?> saveStockUse(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveStockUse, data: payload);

  Future<Response?> deleteStockUse(String masterId) => _apiClient.delete(
      endPoint: '${ApiEndpoints.deleteStockUse}/$masterId');

  Future<Response> getStockReturn({
    String customerId = '0',
    String fromDate = '',
    String toDate = '',
  }) =>
      _apiClient.get(
        endPoint: ApiEndpoints.getStockReturn,
        queryParameters: {
          'Customer_Id': customerId,
          'Fromdate': fromDate,
          'Todate': toDate,
        },
      );

  Future<Response> getStockReturnDetails(String masterId) => _apiClient.get(
      endPoint: ApiEndpoints.getStockreturnDetails,
      queryParameters: {'Stock_Return_Master_Id': masterId});

  Future<Response?> saveStockReturn(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveStockReturn, data: payload);

  Future<Response?> deleteStockReturn(String masterId) => _apiClient.delete(
      endPoint: '${ApiEndpoints.deleteStockReturn}/$masterId');

  Future<Response> getPurchaseDataMaster() =>
      _apiClient.get(endPoint: ApiEndpoints.getPurchaseDataMaster);

  Future<Response> getPurchaseDetails(String masterId) => _apiClient.get(
      endPoint: ApiEndpoints.getPurchaseDetails,
      queryParameters: {'Purchase_Master_Id': masterId});

  Future<Response?> savePurchase(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.savePurchase, data: payload);

  Future<Response?> deletePurchase(String masterId) => _apiClient.delete(
      endPoint: '${ApiEndpoints.deletePurchase}/$masterId');

  Future<Response> getSalesDataMaster() =>
      _apiClient.get(endPoint: ApiEndpoints.getSalesDataMaster);

  Future<Response> getSalesDataDetails(String masterId) => _apiClient.get(
      endPoint: ApiEndpoints.getSalesDataDetails,
      queryParameters: {'Sales_Master_Id': masterId});

  Future<Response?> saveSales(Map<String, dynamic> payload) =>
      _apiClient.post(endPoint: ApiEndpoints.saveSales, data: payload);

  Future<Response?> deleteSales(String masterId) =>
      _apiClient.delete(endPoint: '${ApiEndpoints.deleteSales}/$masterId');

  Future<Response> getExpenseManagement({String search = ''}) => _apiClient.get(
      endPoint: ApiEndpoints.getExpenseManagement,
      queryParameters: {'Expense_Name': search});

  Future<Response> getExpenseTypes() =>
      _apiClient.get(endPoint: ApiEndpoints.getExpenseTypes);

  Future<Response?> saveExpenseManagement(Map<String, dynamic> payload) =>
      _apiClient.post(
          endPoint: ApiEndpoints.saveExpenseManagement, data: payload);

  Future<Response?> deleteExpenseManagement(String expenseId) =>
      _apiClient.delete(
          endPoint: '${ApiEndpoints.deleteExpenseManagement}/$expenseId');
}

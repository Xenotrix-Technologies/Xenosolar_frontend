import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/navigation_context_service.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';

class ApiClient {
  final StorageService _storageService;
  final NavigationContextService _navigationContextService;

  ApiClient(this._storageService, this._navigationContextService);

  Dio _getDio() {
    final Dio dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    if (!kIsWeb) {
      try {
        (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
          final client = HttpClient();
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          return client;
        };
      } catch (e) {
        if (kDebugMode) {
          print("Error configuring Dio adapter: $e");
        }
      }
    }
    return dio;
  }

  Map<String, dynamic> _buildHeaders() {
    final String token = _storageService.token;
    return {
      'ngrok-skip-browser-warning': 'true',
      "Content-Type": "application/json",
      if (token.isNotEmpty) "Authorization": "Bearer $token",
      "menuId": _navigationContextService.menuId,
    };
  }

  Future<Response> get({
    Map<String, dynamic>? queryParameters,
    String endPoint = '',
    bool returnBytes = false,
  }) async {
    if (kDebugMode) {
      print('get request ====> $endPoint $queryParameters ');
    }

    final Dio dio = _getDio();

    try {
      final String url = endPoint.startsWith('http')
          ? endPoint
          : '${ApiConfig.baseUrl}$endPoint';
      final response = await dio.get(
        url,
        options: Options(
          headers: _buildHeaders(),
          responseType: returnBytes ? ResponseType.bytes : ResponseType.json,
        ),
        queryParameters: queryParameters,
      );

      if (kDebugMode) {
        print('get result $endPoint ====> $response  ');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Request failed: $e');
      }
      return Response(
        requestOptions: RequestOptions(path: endPoint),
        statusCode: 0,
        statusMessage: e.toString(),
      );
    }
  }

  Future<Response?> post({
    Map<String, dynamic>? data,
    String endPoint = '',
  }) async {
    if (kDebugMode) {
      print('post request ====> $endPoint $data');
    }
    final Dio dio = _getDio();

    try {
      final Response response = await dio.post(
        '${ApiConfig.baseUrl}$endPoint',
        options: Options(headers: _buildHeaders()),
        data: data,
      );
      if (kDebugMode) {
        print('post result  $endPoint ====> ${response.data}  ');
      }

      return response;
    } catch (e) {
      if (e is DioException) {
        if (e.response?.statusCode == 504 ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          throw Exception("Server timeout");
        }
      }
      if (kDebugMode) {
        print('Request failed: $e');
      }
      rethrow;
    }
  }

  Future<Response?> delete({
    Map<String, dynamic>? data,
    String endPoint = '',
  }) async {
    if (kDebugMode) {
      print('delete request ====> $endPoint $data');
    }
    final Dio dio = _getDio();

    try {
      final Response response = await dio.delete(
        '${ApiConfig.baseUrl}$endPoint',
        options: Options(headers: _buildHeaders()),
        data: data,
      );
      if (kDebugMode) {
        print('delete result $endPoint ====> ${response.data}  ');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Request failed: $e');
      }
      return Response(
        requestOptions: RequestOptions(path: endPoint),
        statusCode: 0,
        statusMessage: e.toString(),
      );
    }
  }

  Future<Response?> put({
    Map<String, dynamic>? data,
    String endPoint = '',
  }) async {
    if (kDebugMode) {
      print('put request ====> $endPoint $data');
    }
    final Dio dio = _getDio();

    try {
      final Response response = await dio.put(
        '${ApiConfig.baseUrl}$endPoint',
        options: Options(headers: _buildHeaders()),
        data: data,
      );
      if (kDebugMode) {
        print('put result  $endPoint ====> ${response.data}');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Request failed: $e');
      }
      return Response(
        requestOptions: RequestOptions(path: endPoint),
        statusCode: 0,
        statusMessage: e.toString(),
      );
    }
  }

  Future<Response?> putParam({
    Map<String, dynamic>? queryParameters,
    String endPoint = '',
  }) async {
    if (kDebugMode) {
      print('put request ====> $endPoint $queryParameters');
    }
    final Dio dio = _getDio();

    try {
      final Response response = await dio.put(
        '${ApiConfig.baseUrl}$endPoint',
        options: Options(headers: _buildHeaders()),
        queryParameters: queryParameters,
      );
      if (kDebugMode) {
        print('put result  $endPoint ====> ${response.data}');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Request failed: $e');
      }
      return null;
    }
  }
}

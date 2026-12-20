import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/auth/entities/auth_result.dart';
import 'package:xeno_crm_flutter/domain/auth/entities/company_branding.dart';
import 'package:xeno_crm_flutter/domain/auth/repositories/auth_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/auth/datasources/auth_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/navigation_context_service.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final StorageService _storageService;
  final NavigationContextService _navigationContextService;

  AuthRepositoryImpl(
    this._remoteDataSource,
    this._storageService,
    this._navigationContextService,
  );

  @override
  Future<AuthResult> login({
    required String userName,
    required String password,
    required bool isWeb,
  }) async {
    try {
      final response = await _remoteDataSource.loginCheck(
        userName: userName,
        password: password,
      );

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (!isWeb) {
          final allowAppLogin = data['Allow_App_Login']?.toString() ?? '0';
          if (allowAppLogin == '0' || allowAppLogin == 'false') {
            return const AuthResult(
              isSuccess: false,
              isAppLoginDisabled: true,
              errorMessage: 'App access is disabled for your account',
            );
          }
        }

        await _storageService.setString('token', data['token'].toString());
        await _storageService.setString(
            'userName', data['User_Details_Name'].toString());
        await _storageService.setString(
            'userId', data['User_Details_Id'].toString());
        await _storageService.setString(
            'userType', data['User_Type_Id'].toString());
        await _storageService.setString(
            'userTypeName', data['User_Type_Name']?.toString() ?? '');
        await _storageService.setString(
            'branchId', data['Branch_Id'].toString());
        await _storageService.setString(
            'branchName', data['Branch_Name'].toString());
        await _storageService.setString(
            'departmentId', data['Department_Id'].toString());
        await _storageService.setString(
            'departmentName', data['Department_Name'].toString());

        if (data['User_Details_Id'] != null) {
          await _storageService.setBool('IsLoggedIn', true);
          _navigationContextService.setMenuIds(0, 0);
          return AuthResult(
            isSuccess: true,
            userId: data['User_Details_Id'].toString(),
            userName: userName,
          );
        } else {
          return const AuthResult(
            isSuccess: false,
            errorMessage: 'Invalid Login',
          );
        }
      } else {
        final message = response?.statusCode == 0
            ? (response?.statusMessage ?? 'An error occurred')
            : 'Server Error (Code: ${response?.statusCode ?? ''})';
        return AuthResult(
          isSuccess: false,
          errorMessage: message,
        );
      }
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        errorMessage: e.toString(),
      );
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return _storageService.isLoggedIn;
  }

  @override
  Future<void> logout() async {
    await _storageService.clearPreservingAttendanceAndBranding();
  }

  @override
  Future<({String baseUrl, String companyCode})> loadCompanySettings() async {
    final baseUrl = _storageService.companyBaseUrl;
    final companyCode = _storageService.companyCode;
    if (baseUrl.isNotEmpty) {
      ApiConfig.updateBaseUrl(baseUrl);
    }
    return (baseUrl: baseUrl, companyCode: companyCode);
  }

  @override
  Future<bool> validateCompanyCode(String code) async {
    try {
      final response = await _remoteDataSource.validateCompanyCode(code);
      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['success'] == true) {
          String? targetUrl;
          if (data['company_url'] != null &&
              data['company_url'] is List &&
              (data['company_url'] as List).isNotEmpty) {
            final companyList = data['company_url'] as List;
            targetUrl = companyList.first['CompanyUrl'] ?? '';
          } else if (data['CompanyUrl'] != null) {
            targetUrl = data['CompanyUrl'].toString();
          }

          if (targetUrl != null && targetUrl.isNotEmpty) {
            await _storageService.setString('company_base_url', targetUrl);
            await _storageService.setString('company_code', code);
            ApiConfig.updateBaseUrl(targetUrl);
            return true;
          }
        }
      }
    } catch (_) {}
    return false;
  }

  @override
  Future<void> clearCompanySettings() async {
    await _storageService.remove('company_base_url');
    await _storageService.remove('company_code');
  }

  @override
  CompanyBranding getCachedBranding() {
    final logo = _storageService.getString('cached_company_logo') ?? '';
    final title = _storageService.getString('cached_company_title') ?? '';
    final topic =
        _storageService.getString('cached_company_notification_topic') ?? '';
    AppStyles.updateCachedBranding(title, logo);
    return CompanyBranding(
      logo: logo,
      title: title,
      notificationTopic: topic,
    );
  }

  @override
  Future<CompanyBranding> fetchCompanyBranding() async {
    var current = getCachedBranding();
    try {
      final response = await _remoteDataSource.getCompanyDetails();
      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is List && data.isNotEmpty) {
          final item = data[0];
          final newLogo = (item['company_logo'] ?? item['Logo'] ?? '').toString();
          final newTitle =
              (item['company_name'] ?? item['Company_Name'] ?? '').toString();
          final newTopic = (item['notification_topic'] ?? '').toString();

          current = current.copyWith(
            logo: newLogo.isNotEmpty ? newLogo : current.logo,
            title: newTitle.isNotEmpty ? newTitle : current.title,
            notificationTopic:
                newTopic.isNotEmpty ? newTopic : current.notificationTopic,
            enquiryForMandatory: item['Enquiry_For_Mandatory'] ?? 0,
            enquirySourceMandatory: item['Enquiry_Source_Mandatory'] ?? 0,
            consumerNameMandatory: item['Consumer_Name_Mandatory'] ?? 0,
            consumerContactNoMandatory: item['Contact_Number_Mandatory'] ?? 0,
            leadInSales: item['Lead_In_Sales'] ?? 0,
            quotationItemValue: item['Quotation_Item_Value'] ?? 0,
            additionalExpense: item['Additional_Expense'] ?? 0,
          );
        } else if (data != null && data is Map<String, dynamic>) {
          final newLogo = (data['company_logo'] ?? data['Logo'] ?? '').toString();
          final newTitle =
              (data['company_name'] ?? data['Company_Name'] ?? '').toString();
          final newTopic = (data['notification_topic'] ?? '').toString();

          current = current.copyWith(
            logo: newLogo.isNotEmpty ? newLogo : current.logo,
            title: newTitle.isNotEmpty ? newTitle : current.title,
            notificationTopic:
                newTopic.isNotEmpty ? newTopic : current.notificationTopic,
            enquiryForMandatory: data['Enquiry_For_Mandatory'] ?? 0,
            enquirySourceMandatory: data['Enquiry_Source_Mandatory'] ?? 0,
            consumerNameMandatory: data['Consumer_Name_Mandatory'] ?? 0,
            consumerContactNoMandatory: data['Contact_Number_Mandatory'] ?? 0,
            leadInSales: data['Lead_In_Sales'] ?? 0,
            quotationItemValue: data['Quotation_Item_Value'] ?? 0,
            additionalExpense: data['Additional_Expense'] ?? 0,
          );
        }

        await _storageService.setString('cached_company_logo', current.logo);
        await _storageService.setString('cached_company_title', current.title);
        await _storageService.setString(
            'cached_company_notification_topic', current.notificationTopic);
        AppStyles.updateCachedBranding(current.title, current.logo);
      }
    } catch (_) {}
    return current;
  }
}

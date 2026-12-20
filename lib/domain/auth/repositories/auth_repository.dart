import 'package:xeno_crm_flutter/domain/auth/entities/auth_result.dart';
import 'package:xeno_crm_flutter/domain/auth/entities/company_branding.dart';

abstract class AuthRepository {
  Future<AuthResult> login({
    required String userName,
    required String password,
    required bool isWeb,
  });

  Future<bool> isLoggedIn();

  Future<void> logout();

  Future<({String baseUrl, String companyCode})> loadCompanySettings();

  Future<bool> validateCompanyCode(String code);

  Future<void> clearCompanySettings();

  CompanyBranding getCachedBranding();

  Future<CompanyBranding> fetchCompanyBranding();
}

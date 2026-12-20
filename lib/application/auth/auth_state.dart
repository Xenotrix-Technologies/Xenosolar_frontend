import 'package:equatable/equatable.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/domain/auth/entities/company_branding.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';

enum AuthStatus {
  initial,
  loading,
  requiresCompanyCode,
  companyCodeValidated,
  companyCodeInvalid,
  authenticated,
  unauthenticated,
  loginSuccess,
  loginFailure,
  loggedOut,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final CompanyBranding branding;
  final bool isLogoLoading;
  final bool passwordVisible;
  final bool isCompanyCodeLoading;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.branding = const CompanyBranding(),
    this.isLogoLoading = false,
    this.passwordVisible = false,
    this.isCompanyCodeLoading = false,
    this.errorMessage,
  });

  String get displayLogo {
    if (branding.logo.isNotEmpty) {
      if (branding.logo.startsWith('http')) {
        return branding.logo;
      } else {
        return '${ApiConfig.imgBaseUrl}${branding.logo}';
      }
    }
    return AppStyles.logo();
  }

  String get displayTitle =>
      branding.title.isNotEmpty ? branding.title : AppStyles.name();

  AuthState copyWith({
    AuthStatus? status,
    CompanyBranding? branding,
    bool? isLogoLoading,
    bool? passwordVisible,
    bool? isCompanyCodeLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      branding: branding ?? this.branding,
      isLogoLoading: isLogoLoading ?? this.isLogoLoading,
      passwordVisible: passwordVisible ?? this.passwordVisible,
      isCompanyCodeLoading: isCompanyCodeLoading ?? this.isCompanyCodeLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        branding.logo,
        branding.title,
        branding.notificationTopic,
        isLogoLoading,
        passwordVisible,
        isCompanyCodeLoading,
        errorMessage,
      ];
}

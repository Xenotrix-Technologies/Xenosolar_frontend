import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_event.dart';
import 'package:xeno_crm_flutter/application/auth/auth_state.dart';
import 'package:xeno_crm_flutter/domain/auth/repositories/auth_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository)
      : super(AuthState(branding: _authRepository.getCachedBranding())) {
    on<CheckSplashAuthEvent>(_onCheckSplashAuth);
    on<LoadCompanyBrandingEvent>(_onLoadCompanyBranding);
    on<ValidateCompanyCodeEvent>(_onValidateCompanyCode);
    on<TogglePasswordVisibilityEvent>(_onTogglePasswordVisibility);
    on<LoginSubmittedEvent>(_onLoginSubmitted);
    on<LogoutRequestedEvent>(_onLogoutRequested);
  }

  Future<void> _onCheckSplashAuth(
    CheckSplashAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (ApiConfig.isCompanyCode) {
      final settings = await _authRepository.loadCompanySettings();
      if (settings.baseUrl.isEmpty) {
        emit(state.copyWith(status: AuthStatus.requiresCompanyCode));
        return;
      }
    }

    emit(state.copyWith(isLogoLoading: true));
    final branding = await _authRepository.fetchCompanyBranding();
    emit(state.copyWith(branding: branding, isLogoLoading: false));

    await Future.delayed(const Duration(seconds: 1));
    final loggedIn = await _authRepository.isLoggedIn();
    emit(state.copyWith(
      status: loggedIn ? AuthStatus.authenticated : AuthStatus.unauthenticated,
    ));
  }

  Future<void> _onLoadCompanyBranding(
    LoadCompanyBrandingEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLogoLoading: true));
    final branding = await _authRepository.fetchCompanyBranding();
    emit(state.copyWith(branding: branding, isLogoLoading: false));
  }

  Future<void> _onValidateCompanyCode(
    ValidateCompanyCodeEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isCompanyCodeLoading: true, clearError: true));
    final success = await _authRepository.validateCompanyCode(event.code);
    emit(state.copyWith(
      isCompanyCodeLoading: false,
      status: success
          ? AuthStatus.companyCodeValidated
          : AuthStatus.companyCodeInvalid,
      errorMessage: success ? null : 'Invalid Company Code',
    ));
  }

  void _onTogglePasswordVisibility(
    TogglePasswordVisibilityEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(passwordVisible: !state.passwordVisible));
  }

  Future<void> _onLoginSubmitted(
    LoginSubmittedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    final result = await _authRepository.login(
      userName: event.userName,
      password: event.password,
      isWeb: event.isWeb,
    );

    if (result.isSuccess) {
      emit(state.copyWith(status: AuthStatus.loginSuccess));
    } else {
      emit(state.copyWith(
        status: AuthStatus.loginFailure,
        errorMessage: result.errorMessage ?? 'Invalid Login',
      ));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(state.copyWith(status: AuthStatus.loggedOut));
  }
}

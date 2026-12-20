import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckSplashAuthEvent extends AuthEvent {
  const CheckSplashAuthEvent();
}

class LoadCompanyBrandingEvent extends AuthEvent {
  const LoadCompanyBrandingEvent();
}

class ValidateCompanyCodeEvent extends AuthEvent {
  final String code;
  const ValidateCompanyCodeEvent(this.code);

  @override
  List<Object?> get props => [code];
}

class TogglePasswordVisibilityEvent extends AuthEvent {
  const TogglePasswordVisibilityEvent();
}

class LoginSubmittedEvent extends AuthEvent {
  final String userName;
  final String password;
  final bool isWeb;

  const LoginSubmittedEvent({
    required this.userName,
    required this.password,
    required this.isWeb,
  });

  @override
  List<Object?> get props => [userName, password, isWeb];
}

class LogoutRequestedEvent extends AuthEvent {
  const LogoutRequestedEvent();
}

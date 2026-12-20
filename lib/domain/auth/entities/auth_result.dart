class AuthResult {
  final bool isSuccess;
  final bool isAppLoginDisabled;
  final String? errorMessage;
  final String? userId;
  final String? userName;

  const AuthResult({
    required this.isSuccess,
    this.isAppLoginDisabled = false,
    this.errorMessage,
    this.userId,
    this.userName,
  });
}

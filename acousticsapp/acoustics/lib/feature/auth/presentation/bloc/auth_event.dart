sealed class AuthEvent {}

class LoginRequest extends AuthEvent {
  final String phoneNumber;
  final String password;

  LoginRequest({required this.password, required this.phoneNumber});
}

class RegisterRequest extends AuthEvent {
  final String name;
  final String surname;
  final String phoneNumber;
  final String password;
  final int cityID;
  RegisterRequest(
      {required this.cityID,
      required this.name,
      required this.password,
      required this.phoneNumber,
      required this.surname});
}

class LogOut extends AuthEvent {}

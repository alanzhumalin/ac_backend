import 'package:acoustics/feature/auth/data/models/auth_token_model.dart';

sealed class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccessful extends AuthState {
  final AuthTokenModel authTokenModel;
  AuthSuccessful({required this.authTokenModel});
}

class AuthError extends AuthState {
  final String message;
  AuthError({required this.message});
}

class AuthUnauthenticated extends AuthState {}

import 'package:acoustics/feature/auth/data/models/auth_token_model.dart';
import 'package:acoustics/feature/auth/data/models/login_request_model.dart';
import 'package:acoustics/feature/auth/data/models/register_request_model.dart';

abstract class AuthRepository {
  Future<AuthTokenModel> login(LoginRequestModel loginModel);
  Future<AuthTokenModel> register(RegisterRequestModel registerModel);
  Future<void> logout();
}

import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/auth/data/models/access_token_response.dart';
import 'package:acoustics/feature/auth/data/models/auth_token_model.dart';
import 'package:acoustics/feature/auth/data/models/login_request_model.dart';
import 'package:acoustics/feature/auth/data/models/register_request_model.dart';
import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<AuthTokenModel> login(LoginRequestModel loginModel);
  Future<AuthTokenModel> register(RegisterRequestModel registerModel);
  Future<AccessTokenResponse> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio = getIt<Dio>();

  @override
  Future<AccessTokenResponse> refreshToken(String refreshToken) async {
    final response = await dio.post(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return AccessTokenResponse.fromJson(response.data);
  }

  @override
  Future<AuthTokenModel> login(LoginRequestModel loginModel) async {
    final response = await dio.post(
      '/auth/login',
      data: loginModel.toJson(),
    );
    return AuthTokenModel.fromJson(response.data);
  }

  @override
  Future<AuthTokenModel> register(RegisterRequestModel registerModel) async {
    final response = await dio.post(
      '/auth/register',
      data: registerModel.toJson(),
    );

    return AuthTokenModel.fromJson(response.data);
  }
}

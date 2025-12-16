import 'package:acoustics/core/storage/secure_storage_service.dart';
import 'package:acoustics/feature/auth/data/datasources/auth_remote_data_source.dart';
import 'package:acoustics/feature/auth/data/models/auth_token_model.dart';
import 'package:acoustics/feature/auth/data/models/login_request_model.dart';
import 'package:acoustics/feature/auth/data/models/register_request_model.dart';
import 'package:acoustics/feature/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl(this.remoteDataSource, this.secureStorage);

  @override
  Future<AuthTokenModel> login(LoginRequestModel loginModel) async {
    final token = await remoteDataSource.login(loginModel);
    await secureStorage.write('access_token', token.accessToken);
    await secureStorage.write('refresh_token', token.refreshToken);
    return token;
  }

  @override
  Future<AuthTokenModel> register(RegisterRequestModel registerModel) async {
    final token = await remoteDataSource.register(registerModel);
    await secureStorage.write('access_token', token.accessToken);
    await secureStorage.write('refresh_token', token.refreshToken);
    return token;
  }

  @override
  Future<void> logout() async {
    await secureStorage.delete('access_token');
    await secureStorage.delete('refresh_token');
  }
}

import 'package:acoustics/feature/auth/data/models/auth_token_model.dart';
import 'package:acoustics/feature/auth/data/models/login_request_model.dart';
import 'package:acoustics/feature/auth/domain/repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository authRepository;

  LoginUsecase(this.authRepository);

  Future<AuthTokenModel> call(LoginRequestModel loginModel) async {
    return await authRepository.login(loginModel);
  }
}

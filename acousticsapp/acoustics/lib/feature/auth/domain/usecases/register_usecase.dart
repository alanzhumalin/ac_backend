import 'package:acoustics/feature/auth/data/models/auth_token_model.dart';
import 'package:acoustics/feature/auth/data/models/register_request_model.dart';
import 'package:acoustics/feature/auth/domain/repositories/auth_repository.dart';

class RegisterUsecase {
  final AuthRepository authRepository;
  RegisterUsecase(this.authRepository);

  Future<AuthTokenModel> call(RegisterRequestModel registerModel) async {
    return await authRepository.register(registerModel);
  }
}

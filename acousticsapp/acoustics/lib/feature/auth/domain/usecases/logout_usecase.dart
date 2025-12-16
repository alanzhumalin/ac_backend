import 'package:acoustics/feature/auth/domain/repositories/auth_repository.dart';

class LogOutUsecase {
  final AuthRepository repository;

  LogOutUsecase(this.repository);

  Future<void> call() async {
    await repository.logout();
  }
}

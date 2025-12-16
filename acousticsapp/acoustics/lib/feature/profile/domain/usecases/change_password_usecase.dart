import 'package:acoustics/feature/profile/domain/repositories/profile_repository.dart';
import 'package:dio/dio.dart';

class ChangePasswordUsecase {
  final ProfileRepository profileRepository;

  ChangePasswordUsecase({required this.profileRepository});

  Future<Response> call(String previousPassword, String newPassword) async {
    return await profileRepository.changePassword(
        previousPassword, newPassword);
  }
}

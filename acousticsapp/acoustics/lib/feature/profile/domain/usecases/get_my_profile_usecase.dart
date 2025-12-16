import 'package:acoustics/feature/profile/data/models/user_model.dart';
import 'package:acoustics/feature/profile/domain/repositories/profile_repository.dart';

class GetMyProfileUsecase {
  ProfileRepository profileRepository;

  GetMyProfileUsecase({required this.profileRepository});

  Future<UserModel> call() async {
    return await profileRepository.getMyProfile();
  }
}

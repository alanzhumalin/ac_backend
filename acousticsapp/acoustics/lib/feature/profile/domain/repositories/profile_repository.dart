import 'package:acoustics/feature/profile/data/models/user_model.dart';
import 'package:dio/dio.dart';

abstract class ProfileRepository {
  Future<Response> changePassword(String previousPassword, String newPassword);
  Future<UserModel> getMyProfile();
}

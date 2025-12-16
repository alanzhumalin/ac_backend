import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/profile/data/models/user_model.dart';
import 'package:dio/dio.dart';

abstract class ProfileRemoteDatasource {
  Future<Response> changePassword(String previousPassword, String newPassword);
  Future<UserModel> getMyProfile();
}

class ProfileRemoteDatasourceImpl extends ProfileRemoteDatasource {
  final Dio dio = getIt<Dio>();
  @override
  Future<Response> changePassword(
      String previousPassword, String newPassword) async {
    final response = await dio.post("/user/password", data: {
      'previous_password': previousPassword,
      'new_password': newPassword
    });
    return response;
  }

  @override
  Future<UserModel> getMyProfile() async {
    final response = await dio.get("/user/me");

    return UserModel.fromJson(response.data);
  }
}

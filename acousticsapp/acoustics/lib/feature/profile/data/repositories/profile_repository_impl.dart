import 'package:acoustics/feature/profile/data/datasources/profile_remote_datasource.dart';
import 'package:acoustics/feature/profile/data/models/user_model.dart';
import 'package:acoustics/feature/profile/domain/repositories/profile_repository.dart';
import 'package:dio/dio.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDatasource profileRemoteDatasource;
  ProfileRepositoryImpl({required this.profileRemoteDatasource});
  @override
  Future<Response> changePassword(
      String previousPassword, String newPassword) async {
    return await profileRemoteDatasource.changePassword(
        previousPassword, newPassword);
  }

  @override
  Future<UserModel> getMyProfile() async {
    return await profileRemoteDatasource.getMyProfile();
  }
}

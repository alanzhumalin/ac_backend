import 'package:acoustics/feature/profile/data/models/user_model.dart';

sealed class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel userModel;
  ProfileLoaded({required this.userModel});
}

class ProfileError extends ProfileState {
  final String message;
  ProfileError({required this.message});
}

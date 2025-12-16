sealed class ProfileEvent {}

class ChangePassword extends ProfileEvent {
  final String previousPassword;
  final String newPassword;
  ChangePassword({required this.newPassword, required this.previousPassword});
}

class ClearProfile extends ProfileEvent {}

class LoadProfile extends ProfileEvent {}

class RefreshTokenRequestModel {
  final String refreshToken;
  RefreshTokenRequestModel({required this.refreshToken});

  Map<String, dynamic> toJson(RefreshTokenRequestModel model) {
    return {'refresh_token': model.refreshToken};
  }
}

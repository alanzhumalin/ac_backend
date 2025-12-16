import 'package:json_annotation/json_annotation.dart';

part 'register_request_model.g.dart';

@JsonSerializable()
class RegisterRequestModel {
  @JsonKey(name: 'city_id')
  final int cityId;
  final String name;
  final String password;
  final String phone;
  final String surname;

  RegisterRequestModel({
    required this.cityId,
    required this.name,
    required this.password,
    required this.phone,
    required this.surname,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterRequestModelToJson(this);
}

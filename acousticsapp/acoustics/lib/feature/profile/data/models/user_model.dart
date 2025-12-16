import 'package:acoustics/feature/city/data/models/city_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final CityModel city;
  @JsonKey(name: 'city_id')
  final int cityId;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final int id;
  @JsonKey(name: 'most_watched_category')
  final int? mostWatchedCategory;
  final String name;
  final String phone;
  final String role;
  final String status;
  final String surname;

  UserModel(
      {required this.city,
      required this.cityId,
      required this.createdAt,
      required this.id,
      required this.mostWatchedCategory,
      required this.name,
      required this.phone,
      required this.role,
      required this.status,
      required this.surname});

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}

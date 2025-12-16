import 'package:json_annotation/json_annotation.dart';
part 'brand_model.g.dart';

@JsonSerializable()
class BrandModel {
  final int id;
  @JsonKey(name: 'image_url')
  final String imageUrl;
  final String name;

  BrandModel({required this.id, required this.imageUrl, required this.name});

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandModelToJson(this);
}

import 'package:json_annotation/json_annotation.dart';
part 'category_info_model.g.dart';

@JsonSerializable()
class CategoryInfoModel {
  final int id;
  @JsonKey(name: 'image_url')
  final String imageUrl;
  final String name;

  CategoryInfoModel(
      {required this.id, required this.imageUrl, required this.name});

  factory CategoryInfoModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryInfoModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryInfoModelToJson(this);
}

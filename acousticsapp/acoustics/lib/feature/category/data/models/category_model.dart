import 'package:json_annotation/json_annotation.dart';
part 'category_model.g.dart';

@JsonSerializable()
class CategoryModel {
  final int id;
  final String name;
  @JsonKey(name: 'image_url')
  final String imageUrl;
  @JsonKey(name: 'parent_id')
  final int? parentId;
  final List<CategoryModel>? children;
  CategoryModel(
      {required this.children,
      required this.id,
      required this.imageUrl,
      required this.name,
      required this.parentId});

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
}

import 'package:acoustics/feature/brand/data/models/brand_model.dart';
import 'package:acoustics/feature/profile/data/models/category_info_model.dart';
import 'package:acoustics/feature/media/data/models/media_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'product_model.g.dart';

@JsonSerializable()
class ProductModel {
  final BrandModel brand;
  @JsonKey(name: 'brand_id')
  final int brandId;
  final CategoryInfoModel category;
  @JsonKey(name: 'category_id')
  final int categoryId;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final String description;
  final int id;
  final List<MediaModel> media;
  final String name;
  final int price;
  @JsonKey(name: 'updated_at')
  final String updatedAt;
  @JsonKey(name: 'view_count')
  final int viewCount;

  ProductModel(
      {required this.brand,
      required this.brandId,
      required this.category,
      required this.categoryId,
      required this.createdAt,
      required this.description,
      required this.id,
      required this.media,
      required this.name,
      required this.price,
      required this.updatedAt,
      required this.viewCount});

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ProductModel &&
            runtimeType == other.runtimeType &&
            id == other.id;
  }

  @override
  int get hashCode => id.hashCode;
}

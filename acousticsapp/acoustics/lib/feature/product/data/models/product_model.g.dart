// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
      brand: BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      brandId: (json['brand_id'] as num).toInt(),
      category:
          CategoryInfoModel.fromJson(json['category'] as Map<String, dynamic>),
      categoryId: (json['category_id'] as num).toInt(),
      createdAt: json['created_at'] as String,
      description: json['description'] as String,
      id: (json['id'] as num).toInt(),
      media: (json['media'] as List<dynamic>)
          .map((e) => MediaModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      name: json['name'] as String,
      price: (json['price'] as num).toInt(),
      updatedAt: json['updated_at'] as String,
      viewCount: (json['view_count'] as num).toInt(),
    );

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'brand': instance.brand,
      'brand_id': instance.brandId,
      'category': instance.category,
      'category_id': instance.categoryId,
      'created_at': instance.createdAt,
      'description': instance.description,
      'id': instance.id,
      'media': instance.media,
      'name': instance.name,
      'price': instance.price,
      'updated_at': instance.updatedAt,
      'view_count': instance.viewCount,
    };

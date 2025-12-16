// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_info_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryInfoModel _$CategoryInfoModelFromJson(Map<String, dynamic> json) =>
    CategoryInfoModel(
      id: (json['id'] as num).toInt(),
      imageUrl: json['image_url'] as String,
      name: json['name'] as String,
    );

Map<String, dynamic> _$CategoryInfoModelToJson(CategoryInfoModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image_url': instance.imageUrl,
      'name': instance.name,
    };

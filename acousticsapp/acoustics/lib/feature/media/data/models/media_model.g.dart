// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaModel _$MediaModelFromJson(Map<String, dynamic> json) => MediaModel(
      mediaType: json['media_type'] as String,
      mediaUrl: json['media_url'] as String,
      productId: (json['product_id'] as num).toInt(),
    );

Map<String, dynamic> _$MediaModelToJson(MediaModel instance) =>
    <String, dynamic>{
      'media_type': instance.mediaType,
      'media_url': instance.mediaUrl,
      'product_id': instance.productId,
    };

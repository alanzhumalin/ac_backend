// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemRequestModel _$ItemRequestModelFromJson(Map<String, dynamic> json) =>
    ItemRequestModel(
      count: (json['count'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      productId: (json['product_id'] as num).toInt(),
    );

Map<String, dynamic> _$ItemRequestModelToJson(ItemRequestModel instance) =>
    <String, dynamic>{
      'count': instance.count,
      'price': instance.price,
      'product_id': instance.productId,
    };

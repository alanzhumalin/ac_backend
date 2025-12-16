// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemModel _$ItemModelFromJson(Map<String, dynamic> json) => ItemModel(
      count: (json['count'] as num).toInt(),
      id: (json['id'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      productId: (json['product_id'] as num).toInt(),
    );

Map<String, dynamic> _$ItemModelToJson(ItemModel instance) => <String, dynamic>{
      'count': instance.count,
      'id': instance.id,
      'price': instance.price,
      'product': instance.product,
      'product_id': instance.productId,
    };

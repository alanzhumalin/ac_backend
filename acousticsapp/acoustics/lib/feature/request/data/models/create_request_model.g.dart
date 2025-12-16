// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateRequestModel _$CreateRequestModelFromJson(Map<String, dynamic> json) =>
    CreateRequestModel(
      address: json['address'] as String,
      cityId: (json['city_id'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      comments: json['comments'] as String,
      itemRequestModel:
          ItemRequestModel.fromJson(json['items'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CreateRequestModelToJson(CreateRequestModel instance) =>
    <String, dynamic>{
      'address': instance.address,
      'city_id': instance.cityId,
      'comments': instance.comments,
      'items': instance.itemRequestModel,
      'total': instance.total,
      'user_id': instance.userId,
    };

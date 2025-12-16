// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestModel _$RequestModelFromJson(Map<String, dynamic> json) => RequestModel(
      address: json['address'] as String,
      createdAt: json['created_at'] as String,
      id: (json['id'] as num).toInt(),
      items: (json['items'] as List<dynamic>)
          .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      comments: json['comments'] as String?,
      status: json['status'] as String,
      total: (json['total'] as num).toDouble(),
    );

Map<String, dynamic> _$RequestModelToJson(RequestModel instance) =>
    <String, dynamic>{
      'address': instance.address,
      'created_at': instance.createdAt,
      'id': instance.id,
      'items': instance.items,
      'status': instance.status,
      'comments': instance.comments,
      'total': instance.total,
    };

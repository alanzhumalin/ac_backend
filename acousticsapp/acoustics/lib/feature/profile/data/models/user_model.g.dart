// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      city: CityModel.fromJson(json['city'] as Map<String, dynamic>),
      cityId: (json['city_id'] as num).toInt(),
      createdAt: json['created_at'] as String,
      id: (json['id'] as num).toInt(),
      mostWatchedCategory: (json['most_watched_category'] as num?)?.toInt(),
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      surname: json['surname'] as String,
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      'city': instance.city,
      'city_id': instance.cityId,
      'created_at': instance.createdAt,
      'id': instance.id,
      'most_watched_category': instance.mostWatchedCategory,
      'name': instance.name,
      'phone': instance.phone,
      'role': instance.role,
      'status': instance.status,
      'surname': instance.surname,
    };

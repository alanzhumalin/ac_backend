// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterRequestModel _$RegisterRequestModelFromJson(
        Map<String, dynamic> json) =>
    RegisterRequestModel(
      cityId: (json['city_id'] as num).toInt(),
      name: json['name'] as String,
      password: json['password'] as String,
      phone: json['phone'] as String,
      surname: json['surname'] as String,
    );

Map<String, dynamic> _$RegisterRequestModelToJson(
        RegisterRequestModel instance) =>
    <String, dynamic>{
      'city_id': instance.cityId,
      'name': instance.name,
      'password': instance.password,
      'phone': instance.phone,
      'surname': instance.surname,
    };

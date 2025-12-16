// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginatedProductModel _$PaginatedProductModelFromJson(
        Map<String, dynamic> json) =>
    PaginatedProductModel(
      limit: (json['limit'] as num).toInt(),
      totalCount: (json['total_count'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      products: (json['products'] as List<dynamic>?)
          ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PaginatedProductModelToJson(
        PaginatedProductModel instance) =>
    <String, dynamic>{
      'limit': instance.limit,
      'total_count': instance.totalCount,
      'page': instance.page,
      'products': instance.products,
    };

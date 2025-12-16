import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';
import 'package:dio/dio.dart';

abstract class CategoryProductRemoteDatasource {
  Future<PaginatedProductModel> searchProduct({
    int? brandId,
    int? categoryId,
    String? name,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? order,
    required int page,
    required int limit,
  });
}

class CategoryProductRemoteDatasourceImpl
    implements CategoryProductRemoteDatasource {
  final Dio dio = getIt<Dio>();

  @override
  Future<PaginatedProductModel> searchProduct({
    int? brandId,
    int? categoryId,
    String? name,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? order,
    required int page,
    required int limit,
  }) async {
    final response = await dio.get("/product/search", queryParameters: {
      if (brandId != null) 'brand_id': brandId,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null && name.isNotEmpty) 'name': name,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (sortBy != null) 'sort_by': sortBy,
      if (order != null) 'order': order,
      'page': page,
      'limit': limit,
    });

    final products = response.data;

    return PaginatedProductModel.fromJson(products);
  }
}

import 'package:acoustics/feature/category_product/data/datasources/category_product_remote_datasource.dart';
import 'package:acoustics/feature/category_product/domain/repositories/category_product_repository.dart';
import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

class CategoryProductRepositoryImpl implements CategoryProductRepository {
  final CategoryProductRemoteDatasource categoryProductRemoteDatasource;
  CategoryProductRepositoryImpl(
      {required this.categoryProductRemoteDatasource});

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
    return await categoryProductRemoteDatasource.searchProduct(
        brandId: brandId,
        categoryId: categoryId,
        name: name,
        minPrice: minPrice,
        maxPrice: maxPrice,
        sortBy: sortBy,
        order: order,
        page: page,
        limit: limit);
  }
}

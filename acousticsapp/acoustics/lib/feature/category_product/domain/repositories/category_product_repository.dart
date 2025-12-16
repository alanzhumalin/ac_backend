import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

abstract class CategoryProductRepository {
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

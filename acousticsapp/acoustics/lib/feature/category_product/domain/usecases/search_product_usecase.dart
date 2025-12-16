import 'package:acoustics/feature/category_product/domain/repositories/category_product_repository.dart';
import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

class SearchProductUsecase {
  final CategoryProductRepository categoryProductRepository;
  SearchProductUsecase({required this.categoryProductRepository});

  Future<PaginatedProductModel> call(
    int? brandId,
    int? categoryId,
    String? name,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    String? order,
    int page,
    int limit,
  ) async {
    return await categoryProductRepository.searchProduct(
      page: page,
      limit: limit,
      brandId: brandId,
      categoryId: categoryId,
      name: name,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sortBy: sortBy,
      order: order,
    );
  }
}

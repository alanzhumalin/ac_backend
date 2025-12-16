import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

abstract class ProductRepository {
  Future<PaginatedProductModel> getAllProducts({
    required int page,
    required int limit,
  });

  Future<void> increaseViewProduct(int id);
}

import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';
import 'package:acoustics/feature/product/domain/repositories/product_repository.dart';

class GetAllProductsUsecase {
  final ProductRepository productRepository;
  GetAllProductsUsecase({required this.productRepository});

  Future<PaginatedProductModel> call(int page, int limit) async {
    return await productRepository.getAllProducts(page: page, limit: limit);
  }
}

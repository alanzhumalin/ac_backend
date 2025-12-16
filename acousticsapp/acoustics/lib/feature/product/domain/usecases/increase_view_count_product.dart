import 'package:acoustics/feature/product/domain/repositories/product_repository.dart';

class IncreaseViewCountProduct {
  final ProductRepository productRepository;
  IncreaseViewCountProduct({required this.productRepository});

  Future<void> call(int id) async {
    await productRepository.increaseViewProduct(id);
  }
}

import 'package:acoustics/feature/cart/domain/repositories/cart_repository.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

class GetAllCartUsecase {
  final CartRepository cartRepository;

  GetAllCartUsecase({required this.cartRepository});

  Future<List<ProductModel>> call() async {
    return await cartRepository.getAllCart();
  }
}

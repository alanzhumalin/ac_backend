import 'package:acoustics/feature/cart/domain/repositories/cart_repository.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

class AddCartUsecase {
  final CartRepository cartRepository;
  AddCartUsecase({required this.cartRepository});

  Future<void> call(ProductModel p) async {
    await cartRepository.addProductCart(p);
  }
}

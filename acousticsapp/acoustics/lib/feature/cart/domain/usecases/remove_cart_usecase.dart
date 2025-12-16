import 'package:acoustics/feature/cart/domain/repositories/cart_repository.dart';

class RemoveCartUsecase {
  final CartRepository cartRepository;
  RemoveCartUsecase({required this.cartRepository});

  Future<void> call(int id) async {
    await cartRepository.removeProductCart(id);
  }
}

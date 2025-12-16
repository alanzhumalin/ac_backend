import 'package:acoustics/feature/product/data/models/product_model.dart';

abstract class CartRepository {
  Future<List<ProductModel>> getAllCart();
  Future<void> removeProductCart(int id);
  Future<void> addProductCart(ProductModel p);
}

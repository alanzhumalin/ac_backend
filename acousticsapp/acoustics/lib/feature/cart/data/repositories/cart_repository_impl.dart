import 'package:acoustics/feature/cart/data/datasources/cart_local_datasource.dart';
import 'package:acoustics/feature/cart/domain/repositories/cart_repository.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDatasource cartLocalDatasource;
  CartRepositoryImpl({required this.cartLocalDatasource});
  @override
  Future<List<ProductModel>> getAllCart() async {
    return cartLocalDatasource.getAllCarts();
  }

  @override
  Future<void> removeProductCart(int id) async {
    await cartLocalDatasource.removeProductCart(id);
  }

  @override
  Future<void> addProductCart(ProductModel p) async {
    await cartLocalDatasource.addProductCart(p);
  }
}

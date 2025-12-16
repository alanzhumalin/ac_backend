import 'package:acoustics/feature/product/data/models/product_model.dart';

abstract class FavouriteRepository {
  Future<List<ProductModel>> getAllFavourites();
  Future<void> removeProductFavourite(int id);
  Future<void> addProduct(ProductModel p);
}

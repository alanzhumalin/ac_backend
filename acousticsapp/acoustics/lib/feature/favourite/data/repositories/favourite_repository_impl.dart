import 'package:acoustics/feature/favourite/data/datasources/favourite_local_datasource.dart';
import 'package:acoustics/feature/favourite/domain/repositories/favourite_repository.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

class FavouriteRepositoryImpl implements FavouriteRepository {
  final FavouriteLocalDatasource favouriteLocalDatasource;
  FavouriteRepositoryImpl({required this.favouriteLocalDatasource});
  @override
  Future<List<ProductModel>> getAllFavourites() async {
    return favouriteLocalDatasource.getAllFavourites();
  }

  @override
  Future<void> removeProductFavourite(int id) async {
    await favouriteLocalDatasource.removeProductFavourite(id);
  }

  @override
  Future<void> addProduct(ProductModel p) async {
    await favouriteLocalDatasource.addProduct(p);
  }
}

import 'package:acoustics/feature/favourite/domain/repositories/favourite_repository.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

class AddFavouriteUsecase {
  final FavouriteRepository favouriteRepository;
  AddFavouriteUsecase({required this.favouriteRepository});

  Future<void> call(ProductModel p) async {
    await favouriteRepository.addProduct(p);
  }
}

import 'package:acoustics/feature/favourite/domain/repositories/favourite_repository.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

class GetAllFavouriteUsecase {
  final FavouriteRepository favouriteRepository;

  GetAllFavouriteUsecase({required this.favouriteRepository});

  Future<List<ProductModel>> call() async {
    return await favouriteRepository.getAllFavourites();
  }
}

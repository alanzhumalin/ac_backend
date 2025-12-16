import 'package:acoustics/feature/favourite/domain/repositories/favourite_repository.dart';

class RemoveFavouriteUsecase {
  final FavouriteRepository favouriteRepository;
  RemoveFavouriteUsecase({required this.favouriteRepository});

  Future<void> call(int id) async {
    await favouriteRepository.removeProductFavourite(id);
  }
}

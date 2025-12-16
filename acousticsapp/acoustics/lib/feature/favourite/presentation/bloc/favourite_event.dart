import 'package:acoustics/feature/product/data/models/product_model.dart';

sealed class FavouriteEvent {}

class LoadFavourites extends FavouriteEvent {}

class AddFavourite extends FavouriteEvent {
  final ProductModel p;
  AddFavourite({required this.p});
}

class RemoveFavourite extends FavouriteEvent {
  final int id;
  RemoveFavourite({required this.id});
}

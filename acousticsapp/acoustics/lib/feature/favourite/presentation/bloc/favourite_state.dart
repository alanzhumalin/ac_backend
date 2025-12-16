import 'package:acoustics/feature/product/data/models/product_model.dart';

sealed class FavouriteState {}

class FavouriteInitial extends FavouriteState {}

class FavouriteLoading extends FavouriteState {}

class FavouriteLoaded extends FavouriteState {
  final List<ProductModel> products;
  FavouriteLoaded({required this.products});
}

class FavouriteError extends FavouriteState {
  final String message;
  FavouriteError({required this.message});
}

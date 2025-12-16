import 'package:acoustics/feature/favourite/domain/usecases/add_favourite_usecase.dart';
import 'package:acoustics/feature/favourite/domain/usecases/get_all_favourite_usecase.dart';
import 'package:acoustics/feature/favourite/domain/usecases/remove_favourite_usecase.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_event.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_state.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavouriteBloc extends Bloc<FavouriteEvent, FavouriteState> {
  final AddFavouriteUsecase addFavouriteUsecase;
  final GetAllFavouriteUsecase getAllFavouriteUsecase;
  final RemoveFavouriteUsecase removeFavouriteUsecase;

  Set<ProductModel> _productModel = {};

  FavouriteBloc({
    required this.addFavouriteUsecase,
    required this.getAllFavouriteUsecase,
    required this.removeFavouriteUsecase,
  }) : super(FavouriteInitial()) {
    on<LoadFavourites>((event, emit) async {
      emit(FavouriteLoading());
      final favourites = await getAllFavouriteUsecase();
      _productModel = favourites.toSet();
      emit(FavouriteLoaded(products: _productModel.toList()));
    });

    on<AddFavourite>((event, emit) async {
      _productModel.add(event.p);
      await addFavouriteUsecase(event.p);
      emit(FavouriteLoaded(products: _productModel.toList()));
    });

    on<RemoveFavourite>((event, emit) async {
      _productModel.removeWhere((product) => product.id == event.id);
      await removeFavouriteUsecase(event.id);
      emit(FavouriteLoaded(products: _productModel.toList()));
    });
  }
  Set<ProductModel> get favourites => _productModel;
}

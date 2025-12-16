import 'package:acoustics/feature/cart/domain/usecases/add_cart_usecase.dart';
import 'package:acoustics/feature/cart/domain/usecases/get_all_cart_usecase.dart';
import 'package:acoustics/feature/cart/domain/usecases/remove_cart_usecase.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_event.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_state.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final AddCartUsecase addCartUsecase;
  final GetAllCartUsecase getAllCartUsecase;
  final RemoveCartUsecase removeCartUsecase;

  Set<ProductModel> _productModel = {};

  CartBloc({
    required this.addCartUsecase,
    required this.getAllCartUsecase,
    required this.removeCartUsecase,
  }) : super(CartInitial()) {
    on<LoadCart>((event, emit) async {
      emit(CartLoading());
      final favourites = await getAllCartUsecase();
      _productModel = favourites.toSet();
      emit(CartLoaded(products: _productModel.toList()));
    });

    on<AddCart>((event, emit) async {
      _productModel.add(event.p);
      await addCartUsecase(event.p);
      emit(CartLoaded(products: _productModel.toList()));
    });

    on<RemoveCart>((event, emit) async {
      _productModel.removeWhere((product) => product.id == event.id);
      await removeCartUsecase(event.id);
      emit(CartLoaded(products: _productModel.toList()));
    });
  }
  Set<ProductModel> get carts => _productModel;
}

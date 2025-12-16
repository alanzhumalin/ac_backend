import 'package:acoustics/feature/product/data/models/product_model.dart';

sealed class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<ProductModel> products;
  CartLoaded({required this.products});
}

class CartError extends CartState {
  final String message;
  CartError({required this.message});
}

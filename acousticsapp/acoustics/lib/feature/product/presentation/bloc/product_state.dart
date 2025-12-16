import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

sealed class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoadingMore extends ProductState {
  final PaginatedProductModel products;
  ProductLoadingMore({required this.products});
}

class ProductLoaded extends ProductState {
  final PaginatedProductModel products;
  ProductLoaded({required this.products});
}

class ProductError extends ProductState {
  final String msg;
  ProductError({required this.msg});
}

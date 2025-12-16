import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

sealed class CategoryProductState {}

class CategoryProductInitial extends CategoryProductState {}

class CategoryProductLoading extends CategoryProductState {}

class CategoryProductLoadingMore extends CategoryProductState {
  final PaginatedProductModel products;
  CategoryProductLoadingMore({required this.products});
}

class CategoryProductLoaded extends CategoryProductState {
  final PaginatedProductModel products;
  CategoryProductLoaded({required this.products});
}

class CategoryProductError extends CategoryProductState {
  final String msg;
  CategoryProductError({required this.msg});
}

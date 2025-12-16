import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';

sealed class RelatedProductState {}

class RelatedProductInitial extends RelatedProductState {}

class RelatedProductLoading extends RelatedProductState {}

class RelatedProductLoaded extends RelatedProductState {
  final PaginatedProductModel paginatedProductModel;
  RelatedProductLoaded({required this.paginatedProductModel});
}

class RelatedProductError extends RelatedProductState {
  final String msg;
  RelatedProductError({required this.msg});
}

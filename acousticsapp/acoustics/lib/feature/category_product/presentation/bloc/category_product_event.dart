sealed class CategoryProductEvent {}

class SearchProducts extends CategoryProductEvent {
  final int? brandId;
  final int? categoryId;
  final String? name;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final String? order;
  final int page;
  final int limit;

  SearchProducts({
    this.brandId,
    this.categoryId,
    this.name,
    this.minPrice,
    this.maxPrice,
    this.sortBy,
    this.order,
    required this.page,
    required this.limit,
  });
}

class ResetCategoryProducts extends CategoryProductEvent {}

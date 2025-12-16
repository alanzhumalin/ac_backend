sealed class RelatedProductEvent {}

class LoadRelatedProduct extends RelatedProductEvent {
  final int id;
  final int? brandId;
  final int? categoryId;
  final String? name;
  final double? minPrice;
  final double? maxPrice;
  final String? sortBy;
  final String? order;
  final int page;
  final int limit;
  LoadRelatedProduct(
      {this.brandId,
      required this.id,
      this.categoryId,
      required this.limit,
      this.maxPrice,
      this.minPrice,
      this.name,
      this.order,
      required this.page,
      this.sortBy});
}

sealed class ProductEvent {}

class LoadProducts extends ProductEvent {
  final int limit;
  final int page;
  LoadProducts({required this.limit, required this.page});
}

class IncreaseViewCount extends ProductEvent {
  final int id;
  IncreaseViewCount({required this.id});
}

import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'paginated_product_model.g.dart';

@JsonSerializable()
class PaginatedProductModel {
  final int limit;
  @JsonKey(name: 'total_count')
  final int totalCount;
  final int page;
  List<ProductModel>? products;

  PaginatedProductModel(
      {required this.limit,
      required this.totalCount,
      required this.page,
      required this.products});

  factory PaginatedProductModel.fromJson(Map<String, dynamic> json) =>
      _$PaginatedProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaginatedProductModelToJson(this);
}

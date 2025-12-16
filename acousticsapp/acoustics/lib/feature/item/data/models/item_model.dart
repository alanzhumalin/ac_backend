import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'item_model.g.dart';

@JsonSerializable()
class ItemModel {
  final int count;
  final int id;
  final int price;
  final ProductModel product;
  @JsonKey(name: 'product_id')
  final int productId;

  ItemModel(
      {required this.count,
      required this.id,
      required this.price,
      required this.product,
      required this.productId});

  factory ItemModel.fromJson(Map<String, dynamic> json) =>
      _$ItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ItemModelToJson(this);
}

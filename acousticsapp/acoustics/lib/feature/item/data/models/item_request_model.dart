import 'package:json_annotation/json_annotation.dart';

part 'item_request_model.g.dart';

@JsonSerializable()
class ItemRequestModel {
  final int count;
  final double price;
  @JsonKey(name: 'product_id')
  final int productId;
  ItemRequestModel(
      {required this.count, required this.price, required this.productId});

  factory ItemRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ItemRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ItemRequestModelToJson(this);
}

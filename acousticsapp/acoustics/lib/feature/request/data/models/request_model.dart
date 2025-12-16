import 'package:acoustics/feature/item/data/models/item_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'request_model.g.dart';

@JsonSerializable()
class RequestModel {
  final String address;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final int id;
  final List<ItemModel> items;
  final String status;
  final String? comments;
  final double total;

  RequestModel(
      {required this.address,
      required this.createdAt,
      required this.id,
      required this.items,
      required this.comments,
      required this.status,
      required this.total});

  factory RequestModel.fromJson(Map<String, dynamic> json) =>
      _$RequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RequestModelToJson(this);
}

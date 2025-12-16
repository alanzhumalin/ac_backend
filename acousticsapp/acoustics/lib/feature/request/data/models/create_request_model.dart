import 'package:acoustics/feature/item/data/models/item_request_model.dart';
import 'package:json_annotation/json_annotation.dart';
part 'create_request_model.g.dart';

@JsonSerializable()
class CreateRequestModel {
  final String address;
  @JsonKey(name: 'city_id')
  final int cityId;
  final String comments;
  @JsonKey(name: 'items')
  final ItemRequestModel itemRequestModel;

  final int total;
  @JsonKey(name: 'user_id')
  final int userId;

  CreateRequestModel(
      {required this.address,
      required this.cityId,
      required this.total,
      required this.userId,
      required this.comments,
      required this.itemRequestModel});

  factory CreateRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateRequestModelToJson(this);
}

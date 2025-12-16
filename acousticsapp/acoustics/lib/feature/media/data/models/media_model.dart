import 'package:json_annotation/json_annotation.dart';

part 'media_model.g.dart';

@JsonSerializable()
class MediaModel {
  @JsonKey(name: 'media_type')
  final String mediaType;
  @JsonKey(name: 'media_url')
  final String mediaUrl;
  @JsonKey(name: 'product_id')
  final int productId;

  MediaModel(
      {required this.mediaType,
      required this.mediaUrl,
      required this.productId});

  factory MediaModel.fromJson(Map<String, dynamic> json) =>
      _$MediaModelFromJson(json);

  Map<String, dynamic> toJson() => _$MediaModelToJson(this);
}

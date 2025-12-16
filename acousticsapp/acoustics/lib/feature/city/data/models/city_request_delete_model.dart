class CityRequestDeleteModel {
  final int id;
  CityRequestDeleteModel({required this.id});

  Map<String, dynamic> toJson(CityRequestDeleteModel model) {
    return {'id': model.id};
  }
}

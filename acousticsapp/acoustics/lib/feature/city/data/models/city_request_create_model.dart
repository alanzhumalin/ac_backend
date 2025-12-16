class CityRequestCreateModel {
  final String name;
  CityRequestCreateModel({required this.name});

  Map<String, dynamic> toJson(CityRequestCreateModel model) {
    return {'name': model.name};
  }
}

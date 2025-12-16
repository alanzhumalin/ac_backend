import 'package:acoustics/feature/city/data/models/city_request_create_model.dart';
import 'package:acoustics/feature/city/domain/repository/city_repository.dart';
import 'package:dio/dio.dart';

class CreateCityUsecase {
  final CityRepository cityRepository;
  CreateCityUsecase(this.cityRepository);

  Future<Response> call(CityRequestCreateModel model) async {
    return await cityRepository.createCity(model);
  }
}

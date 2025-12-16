import 'package:acoustics/feature/city/data/models/city_request_delete_model.dart';
import 'package:acoustics/feature/city/domain/repository/city_repository.dart';
import 'package:dio/dio.dart';

class DeleteCityUsecase {
  final CityRepository cityRepository;
  DeleteCityUsecase(this.cityRepository);

  Future<Response> call(CityRequestDeleteModel model) async {
    return await cityRepository.deleteCity(model);
  }
}

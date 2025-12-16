import 'package:acoustics/feature/city/data/models/city_model.dart';
import 'package:acoustics/feature/city/domain/repository/city_repository.dart';

class GetAllCitiesUsecase {
  final CityRepository cityRepository;
  GetAllCitiesUsecase(this.cityRepository);

  Future<List<CityModel>> call() async {
    return await cityRepository.getAllCities();
  }
}

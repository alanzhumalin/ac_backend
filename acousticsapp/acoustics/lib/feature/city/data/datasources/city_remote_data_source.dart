import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/city/data/models/city_model.dart';
import 'package:acoustics/feature/city/data/models/city_request_create_model.dart';
import 'package:acoustics/feature/city/data/models/city_request_delete_model.dart';
import 'package:dio/dio.dart';

abstract class CityRemoteDataSource {
  Future<List<CityModel>> getAllCities();
  Future<Response> createCity(CityRequestCreateModel model);
  Future<Response> deleteCity(CityRequestDeleteModel model);
}

class CityRemoteDataSourceImpl implements CityRemoteDataSource {
  final Dio dio = getIt<Dio>();

  @override
  Future<List<CityModel>> getAllCities() async {
    final response = await dio.get('/city');
    final List<dynamic> list = response.data;

    return list
        .map((city) => CityModel.fromJson(city as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Response> createCity(CityRequestCreateModel model) async {
    return await dio.post('/city', data: {'name': model.name});
  }

  @override
  Future<Response> deleteCity(CityRequestDeleteModel model) async {
    return await dio.delete('/city', data: {'id': model.id});
  }
}

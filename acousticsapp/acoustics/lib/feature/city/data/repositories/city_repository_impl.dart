import 'package:acoustics/feature/city/data/datasources/city_remote_data_source.dart';
import 'package:acoustics/feature/city/data/models/city_model.dart';
import 'package:acoustics/feature/city/data/models/city_request_create_model.dart';
import 'package:acoustics/feature/city/data/models/city_request_delete_model.dart';
import 'package:acoustics/feature/city/domain/repository/city_repository.dart';
import 'package:dio/dio.dart';

class CityRepositoryImpl implements CityRepository {
  final CityRemoteDataSource cityRemoteDataSource;
  CityRepositoryImpl(this.cityRemoteDataSource);

  @override
  Future<List<CityModel>> getAllCities() async {
    return await cityRemoteDataSource.getAllCities();
  }

  @override
  Future<Response> createCity(CityRequestCreateModel model) async {
    return await cityRemoteDataSource.createCity(model);
  }

  @override
  Future<Response> deleteCity(CityRequestDeleteModel model) async {
    return await cityRemoteDataSource.deleteCity(model);
  }
}

import 'package:acoustics/feature/city/data/models/city_model.dart';
import 'package:acoustics/feature/city/data/models/city_request_create_model.dart';
import 'package:acoustics/feature/city/data/models/city_request_delete_model.dart';
import 'package:dio/dio.dart';

abstract class CityRepository {
  Future<List<CityModel>> getAllCities();
  Future<Response> createCity(CityRequestCreateModel model);
  Future<Response> deleteCity(CityRequestDeleteModel model);
}

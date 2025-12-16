import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/category/data/models/category_model.dart';
import 'package:dio/dio.dart';

abstract class CategoryRemoteDatasource {
  Future<List<CategoryModel>> getAllCategories();
}

class CategoryRemoteDatasourceImpl implements CategoryRemoteDatasource {
  final dio = getIt<Dio>();
  @override
  Future<List<CategoryModel>> getAllCategories() async {
    final response = await dio.get('/category');
    final data = response.data as List<dynamic>;

    return data.map((category) => CategoryModel.fromJson(category)).toList();
  }
}

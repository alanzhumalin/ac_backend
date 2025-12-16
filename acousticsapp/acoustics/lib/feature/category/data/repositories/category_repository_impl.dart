import 'package:acoustics/feature/category/data/datasources/category_remote_datasource.dart';
import 'package:acoustics/feature/category/data/models/category_model.dart';
import 'package:acoustics/feature/category/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDatasource categoryRemoteDatasource;
  CategoryRepositoryImpl({required this.categoryRemoteDatasource});
  @override
  Future<List<CategoryModel>> getAllProducts() async {
    return await categoryRemoteDatasource.getAllCategories();
  }
}

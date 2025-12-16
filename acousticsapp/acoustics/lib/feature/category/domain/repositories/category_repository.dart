import 'package:acoustics/feature/category/data/models/category_model.dart';

abstract class CategoryRepository {
  Future<List<CategoryModel>> getAllProducts();
}

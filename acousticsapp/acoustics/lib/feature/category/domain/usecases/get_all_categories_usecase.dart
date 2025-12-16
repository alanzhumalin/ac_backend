import 'package:acoustics/feature/category/data/models/category_model.dart';
import 'package:acoustics/feature/category/domain/repositories/category_repository.dart';

class GetAllCategoriesUsecase {
  final CategoryRepository categoryRepository;
  GetAllCategoriesUsecase({required this.categoryRepository});

  Future<List<CategoryModel>> call() async {
    return await categoryRepository.getAllProducts();
  }
}

import 'package:acoustics/feature/product/data/datasources/product_remote_datasource.dart';
import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';
import 'package:acoustics/feature/product/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource productRemoteDatasource;
  ProductRepositoryImpl({required this.productRemoteDatasource});
  @override
  Future<PaginatedProductModel> getAllProducts(
      {required page, required limit}) async {
    return await productRemoteDatasource.getAllProducts(
        page: page, limit: limit);
  }

  @override
  Future<void> increaseViewProduct(int id) async {
    await productRemoteDatasource.increaseViewProduct(id);
  }
}

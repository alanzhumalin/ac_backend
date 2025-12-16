import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';
import 'package:dio/dio.dart';

abstract class ProductRemoteDatasource {
  Future<PaginatedProductModel> getAllProducts(
      {required int page, required int limit});
  Future<void> increaseViewProduct(int id);
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final Dio dio = getIt<Dio>();

  @override
  Future<PaginatedProductModel> getAllProducts(
      {required int page, required int limit}) async {
    final response = await dio
        .get("/product", queryParameters: {'page': page, 'limit': limit});

    final list = response.data;

    return PaginatedProductModel.fromJson(list);
  }

  @override
  Future<void> increaseViewProduct(int id) async {
    await dio.post('/product/view/$id');
  }
}

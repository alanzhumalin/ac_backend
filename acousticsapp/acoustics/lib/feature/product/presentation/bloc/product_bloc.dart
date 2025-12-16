import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';
import 'package:acoustics/feature/product/domain/usecases/get_all_products_usecase.dart';
import 'package:acoustics/feature/product/domain/usecases/increase_view_count_product.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_event.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetAllProductsUsecase getAllProductsUsecase;
  final IncreaseViewCountProduct increaseViewCountProduct;

  int currentPage = 1;
  bool isFetching = false;
  bool hasMore = true;

  PaginatedProductModel? _productModel;

  ProductBloc({
    required this.increaseViewCountProduct,
    required this.getAllProductsUsecase,
  }) : super(ProductInitial()) {
    on<LoadProducts>(
      (event, emit) async {
        if (isFetching || !hasMore) return;
        isFetching = true;

        final currentProducts = _productModel?.products ?? [];

        emit(ProductLoadingMore(
          products: PaginatedProductModel(
            limit: _productModel?.limit ?? event.limit,
            totalCount: _productModel?.totalCount ?? 0,
            page: _productModel?.page ?? 1,
            products: currentProducts,
          ),
        ));

        try {
          final response = await getAllProductsUsecase(event.page, event.limit);
          final newProducts = response.products ?? [];

          hasMore = newProducts.length == event.limit;

          currentProducts.addAll(newProducts);

          _productModel = PaginatedProductModel(
            limit: response.limit,
            totalCount: response.totalCount,
            page: event.page,
            products: currentProducts,
          );

          currentPage = event.page;

          emit(ProductLoaded(products: _productModel!));
        } catch (e) {
          String msg = 'Произошла ошибка';
          if (e is DioException && e.message != null) {
            msg = e.message!;
          }
          emit(ProductError(msg: msg));
        } finally {
          isFetching = false;
        }
      },
    );

    on<IncreaseViewCount>(
      (event, emit) async {
        await increaseViewCountProduct(event.id);
      },
    );
  }
}

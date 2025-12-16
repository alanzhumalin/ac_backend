import 'package:acoustics/feature/category_product/domain/usecases/search_product_usecase.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_event.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_state.dart';
import 'package:acoustics/feature/product/data/models/paginated_product_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryProductBloc
    extends Bloc<CategoryProductEvent, CategoryProductState> {
  SearchProductUsecase searchProductUsecase;
  int currentPage = 1;
  bool isFetching = false;
  bool hasMore = true;
  PaginatedProductModel? _productModel;

  CategoryProductBloc({required this.searchProductUsecase})
      : super(CategoryProductInitial()) {
    on<SearchProducts>(
      (event, emit) async {
        if (isFetching || !hasMore) return;
        isFetching = true;

        final currentProducts = _productModel?.products ?? [];

        emit(CategoryProductLoadingMore(
          products: PaginatedProductModel(
            limit: _productModel?.limit ?? event.limit,
            totalCount: _productModel?.totalCount ?? 0,
            page: _productModel?.page ?? 1,
            products: currentProducts,
          ),
        ));

        try {
          final response = await searchProductUsecase(
              event.brandId,
              event.categoryId,
              event.name,
              event.minPrice,
              event.maxPrice,
              event.sortBy,
              event.order,
              event.page,
              event.limit);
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

          emit(CategoryProductLoaded(products: _productModel!));
        } catch (e) {
          String msg = 'Произошла ошибка';
          if (e is DioException && e.message != null) {
            msg = e.message!;
          }
          emit(CategoryProductError(msg: msg));
        } finally {
          isFetching = false;
        }
      },
    );
    on<ResetCategoryProducts>((event, emit) {
      _productModel = null;
      currentPage = 1;
      hasMore = true;
      isFetching = false;
      emit(CategoryProductInitial());
    });
  }
}

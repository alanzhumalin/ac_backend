import 'package:acoustics/feature/category_product/domain/usecases/search_product_usecase.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_event.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RelatedProductBloc
    extends Bloc<RelatedProductEvent, RelatedProductState> {
  final SearchProductUsecase searchProductUsecase;
  RelatedProductBloc({required this.searchProductUsecase})
      : super(RelatedProductInitial()) {
    on<LoadRelatedProduct>(
      (event, emit) async {
        emit(RelatedProductLoading());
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

          response.products = response.products
              ?.where((product) => product.id != event.id)
              .toList();

          emit(RelatedProductLoaded(paginatedProductModel: response));
        } catch (e) {
          String msg = "Произошло ошибка";
          if (e is DioException && e.message != null) {
            msg = e.message!;
          }
          emit(RelatedProductError(msg: msg));
        }
      },
    );
  }
}

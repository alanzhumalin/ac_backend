import 'package:acoustics/feature/category/domain/usecases/get_all_categories_usecase.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_event.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetAllCategoriesUsecase getAllCategoriesUsecase;
  CategoryBloc({required this.getAllCategoriesUsecase})
      : super(CategoryInitial()) {
    on<LoadCategories>(
      (event, emit) async {
        emit(CategoryLoading());
        try {
          final response = await getAllCategoriesUsecase();
          emit(CategoryLoaded(categories: response));
        } catch (e) {
          String msg = 'Произошла ошибка';
          if (e is DioException && e.message != null) {
            msg = e.message!;
          }
          emit(CategoryError(msg: msg));
        }
      },
    );
  }
}

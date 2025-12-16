import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_bloc.dart';
import 'package:acoustics/feature/category/presentation/bloc/category_state.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_bloc.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_event.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_category_container.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class CustomGridProduct extends StatelessWidget {
  const CustomGridProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(builder: (context, state) {
      if (state is CategoryLoaded) {
        final categories = state.categories;
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: 1, crossAxisCount: 2),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          itemBuilder: (context, index) {
            return CustomCategoryContainer(
                function: () {
                  final bloc = getIt<CategoryProductBloc>();
                  bloc.add(ResetCategoryProducts());
                  bloc.add(SearchProducts(
                      page: 1, limit: 10, categoryId: categories[index].id));

                  context.router.push(
                      CategoriesProductRoute(categoryModel: categories[index]));
                },
                imageUrl: "$apiUrl${categories[index].imageUrl}",
                category: categories[index].name);
          },
        );
      }

      if (state is CategoryLoading) {
        return Center(
          child: LoadingAnimationWidget.staggeredDotsWave(
              color: Colors.blue, size: 30),
        );
      }

      if (state is CategoryError) {
        return Center(
          child: Text("Ошибка: ${state.msg}"),
        );
      }
      return Center(
        child: Text("Ошибка при получение категории"),
      );
    });
  }
}

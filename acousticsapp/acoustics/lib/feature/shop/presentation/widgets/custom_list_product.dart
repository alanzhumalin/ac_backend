import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_bloc.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_event.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_state.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_bloc.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_event.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_product_card.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class CustomListProduct extends StatelessWidget {
  const CustomListProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading || state is ProductInitial) {
          return SliverToBoxAdapter(
            child: Center(
              child: LoadingAnimationWidget.staggeredDotsWave(
                color: Colors.blue,
                size: 30,
              ),
            ),
          );
        }

        if (state is ProductLoaded || state is ProductLoadingMore) {
          final products = (state is ProductLoaded)
              ? state.products.products ?? []
              : (state as ProductLoadingMore).products.products ?? [];

          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.64,
              ),
              itemCount:
                  products.length + (state is ProductLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= products.length) {
                  return Center(
                    child: LoadingAnimationWidget.staggeredDotsWave(
                      color: Colors.blue,
                      size: 30,
                    ),
                  );
                }

                final product = products[index];
                return CustomProductCard(
                  function: () {
                    getIt<ProductBloc>().add(IncreaseViewCount(id: product.id));
                    getIt<RelatedProductBloc>().add(LoadRelatedProduct(
                      id: product.id,
                      brandId: product.brandId,
                      categoryId: product.categoryId,
                      limit: 10,
                      page: 1,
                    ));
                    context.pushRoute(ProductDetailRoute(product: product));
                  },
                  productModel: product,
                );
              },
            ),
          );
        }

        if (state is ProductError) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Ошибка: ${state.msg}')),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }
}

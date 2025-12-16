import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/formatter/grammatic_formatter.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/category/data/models/category_model.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_bloc.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_event.dart';
import 'package:acoustics/feature/category_product/presentation/bloc/category_product_state.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_bloc.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_event.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_bloc.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_event.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_bottom_modal.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_product_card.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_sliver_sized_box.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_text_sliver_title.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

@RoutePage()
class CategoriesProductPage extends StatefulWidget {
  const CategoriesProductPage({super.key, required this.categoryModel});
  final CategoryModel categoryModel;

  @override
  State<CategoriesProductPage> createState() => _CategoriesProductPageState();
}

class _CategoriesProductPageState extends State<CategoriesProductPage> {
  String sortBy = 'price';
  String order = 'asc';
  SfRangeValues _values = SfRangeValues(0, 1000000);
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: BlocBuilder<CategoryProductBloc, CategoryProductState>(
        builder: (context, state) {
          if (state is CategoryProductInitial ||
              state is CategoryProductLoading) {
            return Center(
              child: LoadingAnimationWidget.staggeredDotsWave(
                  color: Colors.blue, size: 30),
            );
          }

          if (state is CategoryProductError) {
            return Center(child: Text('Ошибка: ${state.msg}'));
          }
          final paginatedPage = state is CategoryProductLoaded
              ? state.products
              : (state as CategoryProductLoadingMore).products;
          final products = paginatedPage.products!;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.categoryModel.name,
                        style: textStyleAppbar.copyWith(fontSize: 14)),
                    Text("Найдено ${pluralizeTovar(paginatedPage.totalCount)}",
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium!
                            .copyWith(fontSize: 11)),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.sort),
                    onPressed: () async {
                      final result =
                          await showModalBottomSheet<Map<String, dynamic>>(
                        context: context,
                        builder: (context) {
                          return CustomBottomModal(
                            localSortBy: sortBy,
                            localOrder: order,
                            localValues: _values,
                          );
                        },
                      );

                      if (result != null) {
                        setState(() {
                          sortBy = result['sort_by'] as String;
                          order = result['order'] as String;
                          _values = SfRangeValues(
                            double.parse(result['min_price']),
                            double.parse(result['max_price']),
                          );
                        });

                        getIt<CategoryProductBloc>().add(SearchProducts(
                          page: 1,
                          limit: 10,
                          categoryId: widget.categoryModel.id,
                          sortBy: sortBy,
                          order: order,
                          minPrice: _values.start,
                          maxPrice: _values.end,
                        ));
                      }
                    },
                  ),
                ],
              ),
              if (products.isEmpty)
                SliverFillRemaining(
                  child: Center(child: Text('Не найдено')),
                )
              else ...[
                CustomSliverSizedBox(height: height),
                CustomTextSliverTitle(
                    title: "Все ${widget.categoryModel.name}"),
                CustomSliverSizedBox(height: height),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.64,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return CustomProductCard(
                        function: () {
                          getIt<ProductBloc>().add(IncreaseViewCount(id: p.id));
                          getIt<RelatedProductBloc>().add(LoadRelatedProduct(
                            id: p.id,
                            brandId: p.brandId,
                            categoryId: p.categoryId,
                            limit: 10,
                            page: 1,
                          ));
                          context.pushRoute(ProductDetailRoute(product: p));
                        },
                        productModel: p,
                      );
                    },
                  ),
                )
              ]
            ],
          );
        },
      ),
    );
  }
}

import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/formatter/price_formatter.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_bloc.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_event.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_bloc.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_event.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_bloc.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_event.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_bloc.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_event.dart';
import 'package:acoustics/feature/related_product/presentation/bloc/related_product_state.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_another_product_card.dart';
import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

@RoutePage()
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final heightOfScreen = MediaQuery.sizeOf(context).height;
    final isFavourite =
        context.watch<FavouriteBloc>().favourites.contains(product);
    final isCartAdded = context.watch<CartBloc>().carts.contains(product);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            highlightColor: Colors.transparent,
            onPressed: () {
              isFavourite
                  ? getIt<FavouriteBloc>().add(RemoveFavourite(id: product.id))
                  : getIt<FavouriteBloc>().add(AddFavourite(p: product));
            },
            icon: isFavourite
                ? Icon(
                    Icons.favorite,
                    color: Colors.red,
                  )
                : Icon(Icons.favorite_border),
          ),
          IconButton(
              highlightColor: Colors.transparent,
              onPressed: () {},
              icon: Icon(Icons.share))
        ],
        title: Text(
          "Детали товара",
          style: textStyleAppbar,
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              color: const Color.fromARGB(255, 255, 255, 255),
              child: CachedNetworkImage(
                imageUrl: "$apiUrl${product.media.first.mediaUrl}",
                width: double.infinity,
                height: heightOfScreen * 0.34,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(left: 15, right: 15, top: 15),
            sliver: SliverMainAxisGroup(slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.remove_red_eye,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              product.viewCount.toString(),
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: const Color.fromARGB(255, 22, 49, 100)),
                          child: Text(
                            product.category.name,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(
                          width: 6,
                        ),
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: const Color.fromARGB(255, 22, 100, 82)),
                          child: Text(
                            product.brand.name,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text('${formatPrice(product.price)}₸',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 19)),
                    const Divider(
                      height: 14,
                    ),
                    Text(
                      'Описание',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall!
                          .copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(product.description),
                    const Divider(
                      height: 14,
                    ),
                    Text(
                      'Похожие товары',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall!
                          .copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(
                      height: 5,
                    )
                  ],
                ),
              )
            ]),
          ),
          BlocBuilder<RelatedProductBloc, RelatedProductState>(
              builder: (context, state) {
            if (state is RelatedProductInitial ||
                state is RelatedProductLoading) {
              return SliverFillRemaining(
                child: LoadingAnimationWidget.staggeredDotsWave(
                    color: Colors.blue, size: 30),
              );
            }
            if (state is RelatedProductError) {
              return SliverFillRemaining(
                child: Text("Ошибка: ${state.msg}"),
              );
            }
            final relatedProduct =
                (state as RelatedProductLoaded).paginatedProductModel;

            final products = relatedProduct.products;

            return (products == null || products.isEmpty)
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text("Не найдено")),
                  )
                : SliverMainAxisGroup(slivers: [
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: heightOfScreen * 0.33,
                        child: ListView.builder(
                            padding: EdgeInsets.only(left: 13),
                            scrollDirection: Axis.horizontal,
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];
                              return CustomAnotherProductCard(
                                function: () {
                                  getIt<ProductBloc>()
                                      .add(IncreaseViewCount(id: product.id));
                                  getIt<RelatedProductBloc>()
                                      .add(LoadRelatedProduct(
                                    id: product.id,
                                    brandId: product.brandId,
                                    categoryId: product.categoryId,
                                    limit: 10,
                                    page: 1,
                                  ));
                                  context.pushRoute(
                                      ProductDetailRoute(product: product));
                                },
                                productModel: product,
                              );
                            }),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: heightOfScreen * 0.05,
                      ),
                    )
                  ]);
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
          backgroundColor: isCartAdded ? Colors.lightGreen : Colors.blue,
          child: isCartAdded
              ? Icon(
                  Icons.shopping_cart_checkout_outlined,
                )
              : Icon(Icons.shopping_cart),
          onPressed: () {
            isCartAdded ? null : getIt<CartBloc>().add(AddCart(p: product));
          }),
    );
  }
}

import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_bloc.dart';
import 'package:acoustics/feature/cart/presentation/bloc/cart_state.dart';
import 'package:acoustics/feature/cart/presentation/widgets/custom_cart_button.dart';
import 'package:acoustics/feature/cart/presentation/widgets/custom_cart_card.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  Set<ProductModel> selectedProducts = {};
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          forceMaterialTransparency: true,
          title: Text(
            'Корзина',
            style: textStyleAppbar,
          ),
        ),
        body: BlocBuilder<CartBloc, CartState>(builder: (context, state) {
          if (state is CartLoading) {
            return loading;
          }
          if (state is CartError) {
            return Center(
              child: Text(state.message),
            );
          }
          if (state is CartLoaded) {
            final carts = state.products;

            final grouped = <String, List<ProductModel>>{};
            for (var product in carts) {
              grouped.putIfAbsent(product.category.name, () => []).add(product);
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: grouped.isEmpty
                  ? Center(child: Text('Пора наполнить корзину мощным звуком!'))
                  : ListView(
                      children: grouped.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(),
                            ...entry.value.map((product) {
                              return CustomCartCard(
                                p: product,
                                isSelected: selectedProducts.contains(product),
                                onToggle: () {
                                  setState(() {
                                    if (selectedProducts.contains(product)) {
                                      selectedProducts.remove(product);
                                    } else {
                                      selectedProducts.add(product);
                                    }
                                  });
                                },
                              );
                            }),
                            const Divider(),
                          ],
                        );
                      }).toList(),
                    ),
            );
          }

          return SizedBox.shrink();
        }),
        floatingActionButton: CustomCartButton(
          function: selectedProducts.isEmpty
              ? null
              : () {
                  context.pushRoute(
                      CheckInRoute(productModel: selectedProducts.toList()));
                },
          title: selectedProducts.isEmpty ? "Выберите товар" : "Продолжить",
          color: Colors.blue,
        ));
  }
}

import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class CheckInPage extends StatelessWidget {
  const CheckInPage({super.key, required this.productModel});
  final List<ProductModel> productModel;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(
            "Check-in",
            style: textStyleAppbar,
          ),
        ),
        body: CustomScrollView(
          slivers: [
            SliverList.builder(
                itemCount: productModel.length,
                itemBuilder: (context, index) {
                  final product = productModel[index];
                  return Container(
                    child: Text(product.name),
                  );
                })
          ],
        ));
  }
}

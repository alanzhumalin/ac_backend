import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/brand/data/models/brand_model.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:acoustics/feature/profile/data/models/category_info_model.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_search_page_card.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_text_field_search.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _focusNode = FocusNode();
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return GestureDetector(
      onTap: () {
        _focusNode.unfocus();
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              leadingWidth: width * 0.08,
              automaticallyImplyLeading: true,
              pinned: true,
              forceMaterialTransparency: false,
              title: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: CustomTextFieldSearch(
                  focusNode: _focusNode,
                  searchController: _searchController,
                ),
              ),
            ),
            SliverList.builder(
              itemCount: 10,
              itemBuilder: (context, index) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 10),
                    child: CustomSearchPageCard(
                        function: () {
                          context.pushRoute(ProductDetailRoute(
                              product: ProductModel(
                                  brand: BrandModel(
                                      id: 2, imageUrl: '', name: 'name'),
                                  brandId: 3,
                                  category: CategoryInfoModel(
                                      id: 3,
                                      imageUrl: "imageUrl",
                                      name: "name"),
                                  categoryId: 3,
                                  createdAt: "createdAt",
                                  description: "description",
                                  id: 3,
                                  media: [],
                                  name: "name",
                                  price: 3,
                                  updatedAt: "updatedAt",
                                  viewCount: 3)));
                        },
                        category: "Радиомикрофоны",
                        imageUrl:
                            "https://images.satu.kz/202998000_shure-qlxd24eb58-l52-tsifrovaya.jpg",
                        price: 2000000,
                        title: "Shure qlx d4",
                        brand: "Shure"));
              },
            )
          ],
        ),
      ),
    );
  }
}

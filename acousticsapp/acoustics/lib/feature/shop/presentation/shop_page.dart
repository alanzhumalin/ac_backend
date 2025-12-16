import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_bloc.dart';
import 'package:acoustics/feature/product/presentation/bloc/product_event.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_grid_product.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_list_product.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_sliver_sized_box.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_text_field_main.dart';
import 'package:acoustics/feature/shop/presentation/widgets/custom_text_sliver_title.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(() {
      setState(() {});
    });

    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 300) {
        final bloc = context.read<ProductBloc>();
        if (!bloc.isFetching && bloc.hasMore) {
          bloc.add(LoadProducts(page: bloc.currentPage + 1, limit: 10));
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final tabsRouter = AutoTabsRouter.of(context);

    tabsRouter.addListener(() {
      if (tabsRouter.activeIndex == 0) {
        _searchController.clear();
        _focusNode.unfocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final heightOfScreen = MediaQuery.sizeOf(context).height;

    return GestureDetector(
      onTap: () {
        _focusNode.unfocus();
      },
      child: Scaffold(
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              automaticallyImplyLeading: false,
              pinned: true,
              title: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: CustomTextFieldMain(function: () {
                  context.pushRoute(const SearchRoute());
                }),
              ),
            ),
            CustomSliverSizedBox(height: heightOfScreen),
            CustomTextSliverTitle(title: "Категории"),
            CustomSliverSizedBox(height: heightOfScreen),
            SliverToBoxAdapter(
              child: SizedBox(
                height: heightOfScreen * 0.27,
                child: Center(child: CustomGridProduct()),
              ),
            ),
            CustomTextSliverTitle(title: "Все товары"),
            CustomSliverSizedBox(height: heightOfScreen),
            CustomListProduct()
          ],
        ),
      ),
    );
  }
}

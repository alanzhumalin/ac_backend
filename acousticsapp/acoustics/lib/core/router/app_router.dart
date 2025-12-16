import 'package:acoustics/feature/auth/presentation/login_page.dart';
import 'package:acoustics/feature/auth/presentation/register_page.dart';
import 'package:acoustics/feature/cart/presentation/cart_page.dart';
import 'package:acoustics/feature/cart/presentation/check_in_page.dart';
import 'package:acoustics/feature/category/data/models/category_model.dart';
import 'package:acoustics/feature/favourite/presentation/favourite_page.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:acoustics/feature/profile/presentation/change_password_page.dart';
import 'package:acoustics/feature/profile/presentation/my_info_page.dart';
import 'package:acoustics/feature/profile/presentation/profile_page.dart';
import 'package:acoustics/feature/project/presentation/project_page.dart';
import 'package:acoustics/feature/request/presentation/request_page.dart';
import 'package:acoustics/feature/shop/presentation/categories_product_page.dart';
import 'package:acoustics/feature/shop/presentation/product_detail_page.dart';
import 'package:acoustics/feature/shop/presentation/search_page.dart';
import 'package:acoustics/feature/shop/presentation/shop_page.dart';
import 'package:acoustics/main_shell_page.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          initial: true,
          page: LoginRoute.page,
        ),
        AutoRoute(page: RegisterRoute.page),
        AutoRoute(
          page: MainShellRoute.page,
          children: [
            AutoRoute(page: ShopRoute.page, initial: true),
            AutoRoute(page: FavouriteRoute.page),
            AutoRoute(page: CartRoute.page),
            AutoRoute(page: RequestRoute.page),
            AutoRoute(
              page: ProfileRoute.page,
            ),
          ],
        ),
        AutoRoute(page: MyInfoRoute.page),
        AutoRoute(page: ChangePasswordRoute.page),
        AutoRoute(page: ProjectRoute.page),
        AutoRoute(page: CheckInRoute.page),
        AutoRoute(page: ProductDetailRoute.page),
        AutoRoute(page: CategoriesProductRoute.page),
        AutoRoute(page: SearchRoute.page)
      ];
}

import 'package:acoustics/core/router/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

@RoutePage()
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsScaffold(
      routes: const [
        ShopRoute(),
        CartRoute(),
        FavouriteRoute(),
        RequestRoute(),
        ProfileRoute(),
      ],
      bottomNavigationBuilder: (_, tabsRouter) {
        final currentIndex = tabsRouter.activeIndex;

        return BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: tabsRouter.setActiveIndex,
          items: [
            BottomNavigationBarItem(
              label: 'Shop',
              icon: Icon(
                currentIndex == 0
                    ? CupertinoIcons.bag_fill
                    : CupertinoIcons.bag,
                size: 24,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Корзина',
              icon: Icon(
                currentIndex == 1
                    ? CupertinoIcons.cart_fill
                    : CupertinoIcons.cart,
                size: 24,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Favourite',
              icon: Icon(
                currentIndex == 2
                    ? CupertinoIcons.heart_fill
                    : CupertinoIcons.heart,
                size: 24,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Заявки',
              icon: Icon(
                currentIndex == 3
                    ? CupertinoIcons.doc_text_fill
                    : CupertinoIcons.doc_text,
                size: 24,
              ),
            ),
            BottomNavigationBarItem(
              label: 'Profile',
              icon: Icon(
                currentIndex == 4
                    ? CupertinoIcons.person_fill
                    : CupertinoIcons.person,
                size: 24,
              ),
            ),
          ],
        );
      },
    );
  }
}

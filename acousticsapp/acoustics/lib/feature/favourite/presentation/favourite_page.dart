import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_bloc.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_state.dart';
import 'package:acoustics/feature/favourite/presentation/widgets/custom_favourite_card.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class FavouritePage extends StatelessWidget {
  const FavouritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: Text(
          'Избранные',
          style: textStyleAppbar,
        ),
      ),
      body:
          BlocBuilder<FavouriteBloc, FavouriteState>(builder: (context, state) {
        if (state is FavouriteLoading) {
          return loading;
        }
        if (state is FavouriteError) {
          return Center(
            child: Text(state.message),
          );
        }

        if (state is FavouriteLoaded) {
          final favourites = state.products;
          return favourites.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Center(
                    child: Text(
                      'Похоже, вы ещё ничего не выбрали в избранное',
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: ListView.builder(
                    itemCount: favourites.length,
                    itemBuilder: (context, index) {
                      final favourite = favourites[index];
                      return CustomFavouriteCard(
                        p: favourite,
                      );
                    },
                  ),
                );
        }

        return Center();
      }),
    );
  }
}

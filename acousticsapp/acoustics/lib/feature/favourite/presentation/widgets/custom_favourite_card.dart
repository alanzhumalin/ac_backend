import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/formatter/price_formatter.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_bloc.dart';
import 'package:acoustics/feature/favourite/presentation/bloc/favourite_event.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';
import 'package:flutter/material.dart';

class CustomFavouriteCard extends StatelessWidget {
  const CustomFavouriteCard({super.key, required this.p});
  final ProductModel p;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image(
                width: 130,
                fit: BoxFit.cover,
                image: NetworkImage(
                  "$apiUrl${p.media.first.mediaUrl}",
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text('Категория: ${p.category.name}'),
                  Text('Цена: ${formatPrice(p.price)} Тг'),
                ],
              ),
            ),
            IconButton(
              highlightColor: Colors.transparent,
              onPressed: () {
                getIt<FavouriteBloc>().add(RemoveFavourite(id: p.id));
              },
              icon: const Icon(
                Icons.favorite,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

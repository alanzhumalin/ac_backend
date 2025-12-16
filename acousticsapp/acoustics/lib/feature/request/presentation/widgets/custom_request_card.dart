import 'package:acoustics/core/constants/constants.dart';
import 'package:acoustics/feature/item/data/models/item_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CustomRequestCard extends StatelessWidget {
  const CustomRequestCard(
      {super.key,
      required this.itemModel,
      required this.address,
      required this.total,
      required this.status});
  final List<ItemModel> itemModel;
  final double total;
  final String address;
  final String status;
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
              child: CachedNetworkImage(
                width: 130,
                fit: BoxFit.cover,
                imageUrl:
                    "$apiUrl${itemModel.first.product.media.first.mediaUrl}",
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    itemModel.first.product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text('Количество: ${itemModel.first.count}'),
                  Text('Статус: $status'),
                  Text(
                    'Адрес: $address',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text('Общая цена: $total Тг')
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

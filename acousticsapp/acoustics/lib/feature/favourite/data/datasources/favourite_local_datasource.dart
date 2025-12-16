import 'dart:convert';

import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/storage/shared_prefs.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

abstract class FavouriteLocalDatasource {
  Future<List<ProductModel>> getAllFavourites();
  Future<void> removeProductFavourite(int id);
  Future<void> addProduct(ProductModel p);
}

class FavouriteLocalDatasourceImpl implements FavouriteLocalDatasource {
  final sharedPrefs = getIt<SharedPrefs>();
  final _key = "favourites";
  @override
  Future<List<ProductModel>> getAllFavourites() async {
    final data = sharedPrefs.getString(_key);
    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((d) => ProductModel.fromJson(d)).toList();
  }

  @override
  Future<void> addProduct(ProductModel p) async {
    final data = await getAllFavourites();
    final updated = [...data.where((d) => d.id != p.id), p];
    final jsonString = jsonEncode(updated.map((e) => e.toJson()).toList());

    await sharedPrefs.setString(_key, jsonString);
  }

  @override
  Future<void> removeProductFavourite(int id) async {
    final data = await getAllFavourites();
    final updated = data.where((d) => d.id != id).toList();
    final jsonString = jsonEncode(updated.map((e) => e.toJson()).toList());

    await sharedPrefs.setString(_key, jsonString);
  }
}

import 'dart:convert';

import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/storage/shared_prefs.dart';
import 'package:acoustics/feature/product/data/models/product_model.dart';

abstract class CartLocalDatasource {
  Future<List<ProductModel>> getAllCarts();
  Future<void> removeProductCart(int id);
  Future<void> addProductCart(ProductModel p);
}

class CartLocalDatasourceImpl implements CartLocalDatasource {
  final sharedPrefs = getIt<SharedPrefs>();
  final _key = "cart";
  @override
  Future<List<ProductModel>> getAllCarts() async {
    final data = sharedPrefs.getString(_key);
    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((d) => ProductModel.fromJson(d)).toList();
  }

  @override
  Future<void> addProductCart(ProductModel p) async {
    final data = await getAllCarts();
    final updated = [...data.where((d) => d.id != p.id), p];
    final jsonString = jsonEncode(updated.map((e) => e.toJson()).toList());

    await sharedPrefs.setString(_key, jsonString);
  }

  @override
  Future<void> removeProductCart(int id) async {
    final data = await getAllCarts();
    final updated = data.where((d) => d.id != id).toList();
    final jsonString = jsonEncode(updated.map((e) => e.toJson()).toList());

    await sharedPrefs.setString(_key, jsonString);
  }
}

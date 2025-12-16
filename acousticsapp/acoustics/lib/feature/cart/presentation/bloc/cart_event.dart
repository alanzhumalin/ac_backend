import 'package:acoustics/feature/product/data/models/product_model.dart';

sealed class CartEvent {}

class LoadCart extends CartEvent {}

class AddCart extends CartEvent {
  final ProductModel p;
  AddCart({required this.p});
}

class RemoveCart extends CartEvent {
  final int id;
  RemoveCart({required this.id});
}

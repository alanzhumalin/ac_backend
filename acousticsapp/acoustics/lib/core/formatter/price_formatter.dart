import 'package:intl/intl.dart';

String formatPrice(int price) {
  return NumberFormat("#,##0", "ru_RU").format(price);
}

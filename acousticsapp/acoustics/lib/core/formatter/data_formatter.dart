import 'package:intl/intl.dart';

String formatDate(String isoString) {
  final dateTime = DateTime.parse(isoString);
  return DateFormat('dd MMMM yyyy', 'ru').format(dateTime);
}

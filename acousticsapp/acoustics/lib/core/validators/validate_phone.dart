String? validateKazakhstanPhone(String cleanValue) {
  final fullNumber = '7$cleanValue';

  final regex = RegExp(r'^77\d{9}$');

  return regex.hasMatch(fullNumber) ? null : "Введите корректный номер";
}

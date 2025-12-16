String pluralizeTovar(int count) {
  if (count % 10 == 1 && count % 100 != 11) return '$count товар';
  if ([2, 3, 4].contains(count % 10) && ![12, 13, 14].contains(count % 100)) {
    return '$count товара';
  }
  return '$count товаров';
}

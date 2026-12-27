final _thousands = RegExp(r'\B(?=(\d{3})+$)');

String formatPrice(int? price) =>
    price == null ? 'Жинлээгүй' : '${'$price'.replaceAll(_thousands, ',')}₮';

String formatDate(DateTime? date) {
  if (date == null) return '—';
  String two(int value) => '$value'.padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} '
      '${two(date.hour)}:${two(date.minute)}';
}

String formatWeight(double? weightKg) {
  if (weightKg == null) return 'Жинлээгүй';
  final isWhole = weightKg == weightKg.roundToDouble();
  return '${isWhole ? weightKg.toInt() : weightKg} кг';
}

final _thousands = RegExp(r'\B(?=(\d{3})+$)');

String formatPrice(int? price) =>
    price == null ? 'Жинлээгүй' : '${'$price'.replaceAll(_thousands, ',')}₮';

String formatWeight(double? weightKg) {
  if (weightKg == null) return 'Жинлээгүй';
  final isWhole = weightKg == weightKg.roundToDouble();
  return '${isWhole ? weightKg.toInt() : weightKg} кг';
}

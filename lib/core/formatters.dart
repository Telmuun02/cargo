final _thousands = RegExp(r'\B(?=(\d{3})+$)');

// Үнийг мянгатын таслал, ₮ тэмдэгтэй бичнэ. Үнэ байхгүй бол «Жинлээгүй» гэнэ
String formatPrice(int? price) =>
    price == null ? 'Жинлээгүй' : '${'$price'.replaceAll(_thousands, ',')}₮';

// Огноог 2026-12-27 22:10 хэлбэрээр бичнэ. Огноо байхгүй бол зураас буцаана
String formatDate(DateTime? date) {
  if (date == null) return '—';
  String two(int value) => '$value'.padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} '
      '${two(date.hour)}:${two(date.minute)}';
}

// Жинг «кг»-тай бичнэ. Бүхэл тоо бол 2.0 биш 2 гэж харуулна
String formatWeight(double? weightKg) {
  if (weightKg == null) return 'Жинлээгүй';
  final isWhole = weightKg == weightKg.roundToDouble();
  return '${isWhole ? weightKg.toInt() : weightKg} кг';
}

const double maxWeightKg = 1000;

final _phonePattern = RegExp(r'^[6-9][0-9]{7}$');
final _trackCodePattern = RegExp(r'^[A-Z0-9]{8,20}$');

// Трак кодын илүү зайг авч, том үсгээр болгоно
String normalizeTrackCode(String value) => value.trim().toUpperCase();

// Бичсэн жинг тоо болгоно. 2,5 гэж таслалтай бичсэн ч ойлгоно
double? parseWeight(String? value) =>
    double.tryParse((value ?? '').trim().replaceAll(',', '.'));

// Талбар хоосон эсэхийг шалгана. Зөв бол null буцаана
String? validateRequired(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) return '$fieldName оруулна уу';
  return null;
}

// Утас 8 оронтой, 6–9-өөр эхэлсэн эсэхийг шалгана
String? validatePhone(String? value) {
  if (!_phonePattern.hasMatch((value ?? '').trim())) {
    return 'Утас 8 оронтой, 6–9-өөр эхэлнэ';
  }
  return null;
}

// Нууц үг 6-аас доошгүй тэмдэгттэй эсэхийг шалгана
String? validatePassword(String? value) {
  if ((value ?? '').length < 6) {
    return 'Нууц үг хамгийн багадаа 6 тэмдэгт';
  }
  return null;
}

// Трак код 8–20 тэмдэгттэй, зөвхөн латин үсэг, тоо эсэхийг шалгана
String? validateTrackCode(String? value) {
  if (!_trackCodePattern.hasMatch(normalizeTrackCode(value ?? ''))) {
    return 'Трак код 8–20 тэмдэгт, зөвхөн латин үсэг, тоо';
  }
  return null;
}

// Жин 0-ээс их, 1000 кг-аас ихгүй эсэхийг шалгана
String? validateWeight(String? value) {
  final weight = parseWeight(value);
  if (weight == null) return 'Жинг тоогоор оруулна уу';
  if (!(weight > 0 && weight <= maxWeightKg)) {
    return 'Жин 0-ээс их, 1000 кг хүртэл байна';
  }
  return null;
}

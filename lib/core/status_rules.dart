import '../models/parcel_status.dart';

// Дараагийн төлөвийг буцаана. «Олгосон» бол дараагийнх байхгүй тул null
ParcelStatus? nextStatus(ParcelStatus current) {
  final next = current.index + 1;
  return next < ParcelStatus.values.length ? ParcelStatus.values[next] : null;
}

// Ачааг зөвхөн «Бүртгүүлсэн» төлөвт засаж, устгаж болно
bool canEditOrDelete(ParcelStatus status) => status == ParcelStatus.registered;

// Жинг зөвхөн «Агуулахад ирсэн» төлөвт оруулж болно
bool canSetWeight(ParcelStatus status) =>
    status == ParcelStatus.arrivedWarehouse;

// Төлөв солих боломжтой эсэхийг шалгана. Болохгүй бол шалтгааныг, болох бол null буцаана
// Нэг алхмаас илүү үсрэх, буцах, жингүй ачааг тээвэрлэхийг хориглоно
String? checkTransition(
  ParcelStatus from,
  ParcelStatus to, {
  double? weightKg,
}) {
  if (to != nextStatus(from)) {
    return 'Төлөвийг зөвхөн нэг алхам урагшлуулна';
  }
  if (to == ParcelStatus.inTransit && weightKg == null) {
    return 'Эхлээд жин бүртгэнэ үү';
  }
  return null;
}

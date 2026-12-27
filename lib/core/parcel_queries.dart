import '../models/parcel.dart';
import '../models/parcel_status.dart';

// Олгогдоогүй бүх ачааны үнийг нэмж, нийт төлбөрийг гаргана
int totalDue(List<Parcel> parcels) => parcels
    .where((parcel) => parcel.status != ParcelStatus.delivered)
    .fold(0, (sum, parcel) => sum + (parcel.price ?? 0));

// Тухайн төлөвт хэдэн ачаа байгааг тоолно
int countWithStatus(List<Parcel> parcels, ParcelStatus status) =>
    parcels.where((parcel) => parcel.status == status).length;

// Ачааг трак код эсвэл эзний утсаар хайж, төлвөөр шүүнэ
List<Parcel> filterParcels(
  List<Parcel> parcels, {
  String query = '',
  ParcelStatus? status,
}) {
  final text = query.trim().toUpperCase();
  return [
    for (final parcel in parcels)
      if ((status == null || parcel.status == status) &&
          (parcel.trackCode.contains(text) || parcel.ownerPhone.contains(text)))
        parcel,
  ];
}

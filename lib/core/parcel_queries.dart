import '../models/parcel.dart';
import '../models/parcel_status.dart';

int totalDue(List<Parcel> parcels) => parcels
    .where((parcel) => parcel.status != ParcelStatus.delivered)
    .fold(0, (sum, parcel) => sum + (parcel.price ?? 0));

int countWithStatus(List<Parcel> parcels, ParcelStatus status) =>
    parcels.where((parcel) => parcel.status == status).length;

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

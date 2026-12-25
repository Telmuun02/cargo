import '../data/models/parcel_status.dart';

ParcelStatus? nextStatus(ParcelStatus current) {
  final next = current.index + 1;
  return next < ParcelStatus.values.length ? ParcelStatus.values[next] : null;
}

bool canEditOrDelete(ParcelStatus status) => status == ParcelStatus.registered;

bool canSetWeight(ParcelStatus status) =>
    status == ParcelStatus.arrivedWarehouse;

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

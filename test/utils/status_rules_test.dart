import 'package:cargo/data/models/parcel_status.dart';
import 'package:cargo/utils/status_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('дараагийн төлөв дарааллаараа, сүүлийнх нь null', () {
    expect(ParcelStatus.values.map(nextStatus), [
      ...ParcelStatus.values.skip(1),
      null,
    ]);
  });

  test('зөвхөн нэг алхам урагшлахыг зөвшөөрнө', () {
    for (final from in ParcelStatus.values) {
      for (final to in ParcelStatus.values) {
        final error = checkTransition(from, to, weightKg: 1);
        expect(error == null, to.index == from.index + 1, reason: '$from-$to');
      }
    }
  });

  test('жингүй ачааг тээвэрлэж болохгүй', () {
    const from = ParcelStatus.arrivedWarehouse;
    const to = ParcelStatus.inTransit;
    expect(checkTransition(from, to), isNotNull);
    expect(checkTransition(from, to, weightKg: 2.5), isNull);
  });

  test('засах, жин бүртгэх нь тус бүр нэг л төлөвт боломжтой', () {
    expect(ParcelStatus.values.where(canEditOrDelete), [
      ParcelStatus.registered,
    ]);
    expect(ParcelStatus.values.where(canSetWeight), [
      ParcelStatus.arrivedWarehouse,
    ]);
  });
}

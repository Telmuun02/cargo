import 'package:cargo/data/models/parcel.dart';
import 'package:cargo/data/models/parcel_status.dart';
import 'package:cargo/data/models/status_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 12, 24, 10, 30);

  Parcel build({
    ParcelStatus status = ParcelStatus.registered,
    double? weightKg,
    int? price,
  }) => Parcel(
    id: 'p1',
    trackCode: 'ABCD1234',
    description: 'Гутал',
    ownerId: 'u1',
    ownerName: 'Бат',
    ownerPhone: '99112233',
    createdAt: date,
    status: status,
    weightKg: weightKg,
    price: price,
  );

  test('шинэ ачаа бүртгүүлсэн төлөвтэй, жин үнэгүй', () {
    final copy = Parcel.fromMap('p1', build().toMap());
    expect(copy.status, ParcelStatus.registered);
    expect(copy.weightKg, isNull);
    expect(copy.price, isNull);
  });

  test('Parcel toMap, fromMap бүх талбарыг хэвээр хадгална', () {
    final parcel = build(
      status: ParcelStatus.inTransit,
      weightKg: 2.5,
      price: 8250,
    );
    final copy = Parcel.fromMap(parcel.id, parcel.toMap());
    expect(copy.id, 'p1');
    expect(copy.createdAt, date);
    expect(copy.toMap(), parcel.toMap());
  });

  test('бүхэл тоогоор ирсэн жинг double болгоно', () {
    final map = build().toMap()..['weightKg'] = 2;
    expect(Parcel.fromMap('p1', map).weightKg, 2.0);
  });

  test('StatusHistory toMap, fromMap', () {
    final history = StatusHistory(
      id: 'h1',
      parcelId: 'p1',
      status: ParcelStatus.arrivedUb,
      changedAt: date,
    );
    final copy = StatusHistory.fromMap(history.id, history.toMap());
    expect(copy.id, 'h1');
    expect(copy.changedAt, date);
    expect(copy.toMap(), history.toMap());
  });
}

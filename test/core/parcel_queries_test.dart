import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/core/formatters.dart';
import 'package:cargo/core/parcel_queries.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Parcel build(String code, String phone, ParcelStatus status, [int? price]) =>
      Parcel(
        id: code,
        trackCode: code,
        description: 'Гутал',
        ownerId: 'u1',
        ownerName: 'Бат',
        ownerPhone: phone,
        createdAt: DateTime(2026, 12, 27),
        status: status,
        price: price,
      );

  final parcels = [
    build('ABCD1234', '99112233', ParcelStatus.registered),
    build('ABCD5678', '88112233', ParcelStatus.arrivedUb, 8250),
    build('WXYZ1234', '88112233', ParcelStatus.inTransit, 3000),
    build('WXYZ5678', '88112233', ParcelStatus.delivered, 5000),
  ];

  List<String> codes({String query = '', ParcelStatus? status}) => [
    for (final p in filterParcels(parcels, query: query, status: status)) p.id,
  ];

  test('нийт төлбөрт олгосон ачаа орохгүй', () {
    expect(totalDue(parcels), 11250);
    expect(totalDue([]), 0);
  });

  test('трак код, утсаар хайж, төлвөөр шүүнэ', () {
    expect(codes(), hasLength(4));
    expect(codes(query: ' abcd '), ['ABCD1234', 'ABCD5678']);
    expect(codes(query: '9911'), ['ABCD1234']);
    expect(codes(query: '8811', status: ParcelStatus.inTransit), ['WXYZ1234']);
  });

  test('төлөв тус бүрийн тоо', () {
    expect(countWithStatus(parcels, ParcelStatus.registered), 1);
    expect(countWithStatus(parcels, ParcelStatus.arrivedWarehouse), 0);
  });

  test('үнэ, жингийн бичиглэл', () {
    expect(formatPrice(null), 'Жинлээгүй');
    expect(formatPrice(0), '0₮');
    expect(formatPrice(8250), '8,250₮');
    expect(formatPrice(3300000), '3,300,000₮');
    expect(formatWeight(2.5), '2.5 кг');
    expect(formatWeight(2), '2 кг');
  });
}

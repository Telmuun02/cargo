import 'package:cargo/data/local/local_database.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/models/role.dart';
import 'package:cargo/models/status_history.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_database.dart';

void main() {
  late LocalDatabase local;

  setUp(() async => local = await openTestDatabase());
  tearDown(() => local.close());

  Parcel build(String code, {double? weightKg}) => Parcel(
    id: code,
    trackCode: code,
    description: 'Гутал',
    ownerId: 'u1',
    ownerName: 'Бат',
    ownerPhone: '99112233',
    createdAt: DateTime(2026, 12, 27),
    weightKg: weightKg,
  );

  StatusHistory history(String code) => StatusHistory(
    id: ParcelStatus.registered.name,
    parcelId: code,
    status: ParcelStatus.registered,
    changedAt: DateTime(2026, 12, 27),
  );

  test('хэрэглэгчийг хадгалж, шинэчилнэ', () async {
    const user = AppUser(id: 'u1', name: 'Бат', phone: '99112233');
    await local.saveUser(user);
    await local.saveUser(
      const AppUser(id: 'u1', name: 'Бат', phone: '99112233', role: Role.admin),
    );
    expect((await local.findUser('u1'))!.isAdmin, isTrue);
    expect(await local.findUser('u2'), isNull);
  });

  test('ачаа шинэчлэгдэхэд түүх нь үлдэнэ', () async {
    await local.replaceParcels([build('ABCD1234')]);
    await local.replaceHistory('ABCD1234', [history('ABCD1234')]);
    await local.replaceParcels([build('ABCD1234', weightKg: 2.5)]);
    final saved = (await local.findParcels()).single;
    expect(saved.weightKg, 2.5);
    expect(saved.ownerName, 'Бат');
    expect(await local.findHistory('ABCD1234'), hasLength(1));
  });

  test('серверээс устсан ачаа түүхтэйгээ устана', () async {
    await local.replaceParcels([build('ABCD1234'), build('ABCD5678')]);
    await local.replaceHistory('ABCD1234', [history('ABCD1234')]);
    await local.replaceParcels([build('ABCD5678')]);
    expect((await local.findParcels()).single.id, 'ABCD5678');
    expect(await local.findHistory('ABCD1234'), isEmpty);
  });

  test('гарахад бүх өгөгдөл цэвэрлэгдэнэ', () async {
    await local.replaceParcels([build('ABCD1234')]);
    await local.clear();
    expect(await local.findParcels(), isEmpty);
    expect(await local.findUser('u1'), isNull);
  });
}

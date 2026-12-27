import 'package:cargo/data/app_failure.dart';
import 'package:cargo/data/local/local_database.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/data/firebase/parcel_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_database.dart';

void main() {
  const bat = AppUser(id: 'u1', name: 'Бат', phone: '99112233');
  const dorj = AppUser(id: 'u2', name: 'Дорж', phone: '88112233');
  late ParcelRepository repository;
  late LocalDatabase local;

  setUp(() async {
    local = await openTestDatabase();
    repository = ParcelRepository(
      local: local,
      firestore: FakeFirebaseFirestore(),
    );
  });

  tearDown(() => local.close());

  Future<Parcel> add([String code = 'abcd1234', AppUser owner = bat]) async {
    await repository.add(owner: owner, trackCode: code, description: 'Гутал');
    final all = await repository.watchAll().first;
    return all.firstWhere((p) => p.id == code.toUpperCase());
  }

  final throwsFailure = throwsA(isA<AppFailure>());

  test('нэмэхэд том үсгээр, түүхтэй хадгална', () async {
    final parcel = await add();
    expect(parcel.trackCode, 'ABCD1234');
    final history = await repository.watchHistory(parcel.id).first;
    expect(history.single.status, ParcelStatus.registered);
  });

  test('давхардсан трак код алдаа өгнө', () async {
    await add();
    await expectLater(add('ABCD1234', dorj), throwsFailure);
  });

  test('хэрэглэгч зөвхөн өөрийн ачааг харна', () async {
    await add('ABCD1234', bat);
    await add('ABCD5678', dorj);
    final mine = await repository.watchMine(bat.id).first;
    expect(mine.map((p) => p.id), ['ABCD1234']);
  });

  test('трак код засахад хуучин нь устаж, шинэ нь түүхтэй үүснэ', () async {
    final parcel = await add();
    await repository.edit(parcel, trackCode: 'NEWCODE1', description: 'Цүнх');
    final all = await repository.watchAll().first;
    expect(all.single.id, 'NEWCODE1');
    expect(all.single.description, 'Цүнх');
    expect(await repository.watchHistory('ABCD1234').first, isEmpty);
    expect(await repository.watchHistory('NEWCODE1').first, hasLength(1));
  });

  test('бүтэн урсгал: жин, үнэ, төлөв, түүх', () async {
    final parcel = await add();
    await expectLater(repository.setWeight(parcel, 2.5), throwsFailure);
    await repository.changeStatus(parcel, ParcelStatus.arrivedWarehouse);
    await expectLater(repository.delete(parcel), throwsFailure);
    await expectLater(
      repository.changeStatus(parcel, ParcelStatus.inTransit),
      throwsFailure,
    );
    await repository.setWeight(parcel, 2.5);
    await expectLater(
      repository.changeStatus(parcel, ParcelStatus.delivered),
      throwsFailure,
    );
    for (final status in ParcelStatus.values.skip(2)) {
      await repository.changeStatus(parcel, status);
    }

    final saved = (await repository.watchAll().first).single;
    expect(saved.status, ParcelStatus.delivered);
    expect(saved.price, 8250);
    final history = await repository.watchHistory(parcel.id).first;
    expect(history.map((h) => h.status).toSet(), ParcelStatus.values.toSet());
  });

  test('серверээс ирсэн ачаа, түүх SQLite-д хадгалагдана', () async {
    final parcel = await add();
    await repository.watchHistory(parcel.id).first;
    expect((await repository.cachedParcels()).single.id, 'ABCD1234');
    expect(await repository.cachedParcels(ownerId: dorj.id), isEmpty);
    expect(await local.findHistory(parcel.id), hasLength(1));
  });

  test('бүртгүүлсэн ачааг устгана', () async {
    await repository.delete(await add());
    expect(await repository.watchAll().first, isEmpty);
  });
}

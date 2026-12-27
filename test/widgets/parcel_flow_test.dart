import 'package:cargo/data/local/local_database.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/data/firebase/auth_repository.dart';
import 'package:cargo/data/firebase/parcel_repository.dart';
import 'package:cargo/app.dart';
import 'package:cargo/provider/auth_provider.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_database.dart';

void main() {
  const bat = AppUser(id: 'u1', name: 'Бат', phone: '99112233');
  const dorj = AppUser(id: 'u2', name: 'Дорж', phone: '88112233');
  late FakeFirebaseFirestore firestore;
  late ParcelRepository repository;
  late LocalDatabase local;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    local = await openTestDatabase();
    repository = ParcelRepository(local: local, firestore: firestore);
  });

  tearDown(() => local.close());

  Future<void> pumpApp(WidgetTester tester, {required String role}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 915);
    addTearDown(tester.view.reset);
    await firestore.collection('users').doc(bat.id).set({
      ...bat.toMap(),
      'role': role,
    });
    final auth = AuthProvider(
      AuthRepository(
        local: local,
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: bat.id)),
        firestore: firestore,
      ),
    );
    addTearDown(auth.dispose);
    await auth.restore();
    await tester.pumpWidget(CargoApp(auth: auth, parcelRepository: repository));
    await tester.pumpAndSettle();
  }

  testWidgets('хэрэглэгч ачаа нэмж, засаж, устгана', (tester) async {
    await repository.add(owner: dorj, trackCode: 'OTHER123', description: 'x');
    await pumpApp(tester, role: 'user');
    expect(find.text('Ачаа бүртгүүлээгүй байна'), findsOneWidget);

    await tester.tap(find.text('Ачаа нэмэх'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'other123');
    await tester.enterText(find.byType(TextFormField).at(1), 'Гутал');
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();
    expect(find.text('Энэ трак код бүртгэлтэй байна'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'abcd1234');
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();
    expect(find.text('ABCD1234'), findsOneWidget);

    await tester.tap(find.byTooltip('Засах'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Цүнх');
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();
    expect(find.text('Цүнх'), findsOneWidget);

    await tester.tap(find.byTooltip('Устгах'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Болих'));
    await tester.pumpAndSettle();
    expect(find.text('ABCD1234'), findsOneWidget);
    await tester.tap(find.byTooltip('Устгах'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Устгах'));
    await tester.pumpAndSettle();
    expect(find.text('ABCD1234'), findsNothing);
  });

  testWidgets('бүртгүүлсэн төлөвөөс хойш засах товчгүй, төлбөр харагдана', (
    tester,
  ) async {
    await repository.add(owner: bat, trackCode: 'ABCD1234', description: 'x');
    final parcel = (await repository.watchAll().first).single;
    await repository.changeStatus(parcel, ParcelStatus.arrivedWarehouse);
    await repository.setWeight(parcel, 2.5);
    await pumpApp(tester, role: 'user');
    expect(find.byTooltip('Засах'), findsNothing);
    expect(find.byTooltip('Устгах'), findsNothing);
    expect(find.text('8,250₮'), findsOneWidget);

    await tester.tap(find.text('ABCD1234'));
    await tester.pumpAndSettle();
    expect(find.text('2.5 кг'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.text('—'), findsNWidgets(3));
  });

  testWidgets('админ хайж, жин оруулж, төлөв урагшлуулна', (tester) async {
    await repository.add(owner: bat, trackCode: 'ABCD1234', description: 'x');
    await repository.add(owner: dorj, trackCode: 'WXYZ5678', description: 'y');
    await pumpApp(tester, role: 'admin');
    expect(find.text('Бүртгүүлсэн (2)'), findsOneWidget);
    expect(find.text('Дорж · 88112233'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '9911');
    await tester.pumpAndSettle();
    expect(find.text('WXYZ5678'), findsNothing);
    await tester.tap(find.text('ABCD1234'));
    await tester.pumpAndSettle();
    expect(find.text('Жин хадгалах'), findsNothing);

    await tester.tap(find.text('«Агуулахад ирсэн» болгох'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Урагшлуулах'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Эхлээд жин бүртгэнэ үү'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '2,5');
    await tester.pumpAndSettle();
    expect(find.text('Бодогдох үнэ: 8,250₮'), findsOneWidget);
    await tester.ensureVisible(find.text('Жин хадгалах'));
    await tester.tap(find.text('Жин хадгалах'));
    await tester.pumpAndSettle();
    expect(find.text('Эхлээд жин бүртгэнэ үү'), findsNothing);
    final saved = (await repository.watchMine(bat.id).first).single;
    expect(saved.price, 8250);
  });
}

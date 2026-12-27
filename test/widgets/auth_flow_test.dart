import 'package:cargo/data/local/local_database.dart';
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
  late FakeFirebaseFirestore firestore;
  late LocalDatabase local;

  Future<void> pumpApp(WidgetTester tester, MockFirebaseAuth account) async {
    final auth = AuthProvider(
      AuthRepository(local: local, auth: account, firestore: firestore),
    );
    addTearDown(auth.dispose);
    await auth.restore();
    await tester.pumpWidget(
      CargoApp(
        auth: auth,
        parcelRepository: ParcelRepository(local: local, firestore: firestore),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    local = await openTestDatabase();
  });

  tearDown(() => local.close());

  testWidgets('буруу утгатай формыг илгээхгүй', (tester) async {
    await pumpApp(tester, MockFirebaseAuth());
    await tester.tap(find.widgetWithText(FilledButton, 'Нэвтрэх'));
    await tester.pumpAndSettle();
    expect(find.text('Утас 8 оронтой, 6–9-өөр эхэлнэ'), findsOneWidget);
    expect(find.text('Нууц үг хамгийн багадаа 6 тэмдэгт'), findsOneWidget);
  });

  testWidgets('бүртгүүлээд хэрэглэгчийн нүүр, гараад нэвтрэх', (tester) async {
    await pumpApp(tester, MockFirebaseAuth());
    await tester.tap(find.text('Шинээр бүртгүүлэх'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Бат');
    await tester.enterText(find.byType(TextFormField).at(1), '99112233');
    await tester.enterText(find.byType(TextFormField).at(2), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Бүртгүүлэх'));
    await tester.pumpAndSettle();
    expect(find.text('Миний ачаа'), findsOneWidget);

    final saved = (await firestore.collection('users').get()).docs.single;
    expect(saved.data(), {'name': 'Бат', 'phone': '99112233', 'role': 'user'});

    await tester.tap(find.byTooltip('Гарах'));
    await tester.pumpAndSettle();
    expect(find.text('Шинээр бүртгүүлэх'), findsOneWidget);
  });

  testWidgets('нэвтэрсэн админ шууд админы нүүртэй нээгдэнэ', (tester) async {
    await firestore.collection('users').doc('a1').set({
      'name': 'Админ',
      'phone': '88001122',
      'role': 'admin',
    });
    await pumpApp(
      tester,
      MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'a1')),
    );
    expect(find.text('Бүх ачаа'), findsOneWidget);
  });
}

import 'package:cargo/data/local/local_database.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/role.dart';
import 'package:cargo/data/firebase/auth_repository.dart';
import 'package:cargo/data/firebase/parcel_repository.dart';
import 'package:cargo/provider/auth_provider.dart';
import 'package:cargo/provider/parcel_provider.dart';
import 'package:cargo/core/router.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../test_database.dart';

void main() {
  const user = AppUser(id: 'u1', name: 'Бат', phone: '99112233');
  const admin = AppUser(
    id: 'a1',
    name: 'Админ',
    phone: '88001122',
    role: Role.admin,
  );

  test('хэрэглэгч зөвхөн /home, админ зөвхөн /admin замыг нээнэ', () {
    expect(canOpen(user, '/home'), isTrue);
    expect(canOpen(user, '/home/parcel/ABCD1234/edit'), isTrue);
    expect(canOpen(user, '/admin'), isFalse);
    expect(canOpen(user, '/admin/parcel/ABCD1234'), isFalse);
    expect(canOpen(admin, '/admin/parcel/ABCD1234'), isTrue);
    expect(canOpen(admin, '/home/add'), isFalse);
    expect(canOpen(user, '/homework'), isFalse);
  });

  group('redirect', () {
    late LocalDatabase local;

    setUp(() async => local = await openTestDatabase());
    tearDown(() => local.close());

    Future<String> open(
      WidgetTester tester,
      String location, {
      AppUser? as,
      bool restore = true,
    }) async {
      final firestore = FakeFirebaseFirestore();
      if (as != null) {
        await firestore.collection('users').doc(as.id).set(as.toMap());
      }
      final auth = AuthProvider(
        AuthRepository(
          local: local,
          firestore: firestore,
          auth: MockFirebaseAuth(
            signedIn: as != null,
            mockUser: MockUser(uid: as?.id ?? 'none'),
          ),
        ),
      );
      addTearDown(auth.dispose);
      if (restore) await auth.restore();
      final router = createRouter(initialLocation: location, auth: auth);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider(
              create: (_) => ParcelProvider(
                ParcelRepository(local: local, firestore: firestore),
                auth,
              ),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      if (restore) await tester.pumpAndSettle();
      return router.state.uri.path;
    }

    testWidgets('хэрэглэгч админы зам руу орвол буцаана', (tester) async {
      expect(await open(tester, '/admin', as: user), '/home');
    });

    testWidgets('хэрэглэгч админы ачаа руу орвол буцаана', (tester) async {
      const path = '/admin/parcel/ABCD1234';
      expect(await open(tester, path, as: user), '/home');
    });

    testWidgets('админ нэвтэрсэн бол админы нүүр', (tester) async {
      expect(await open(tester, '/login', as: admin), '/admin');
    });

    testWidgets('нэвтрээгүй бол нэвтрэх дэлгэц', (tester) async {
      expect(await open(tester, '/admin'), '/login');
    });

    testWidgets('нэвтрээгүй хүн бүртгүүлэх дэлгэцийг нээнэ', (tester) async {
      expect(await open(tester, '/register'), '/register');
    });

    testWidgets('сэргээж дуустал splash дээр байна', (tester) async {
      expect(await open(tester, '/home', restore: false), '/splash');
    });
  });
}

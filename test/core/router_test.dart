import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/role.dart';
import 'package:cargo/core/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = AppUser(id: 'u', name: 'Бат', phone: '99112233');
  const admin = AppUser(
    id: 'a',
    name: 'Админ',
    phone: '88001122',
    role: Role.admin,
  );

  String? go(String location, {AppUser? as, bool isRestoring = false}) =>
      redirectFor(isRestoring: isRestoring, user: as, location: location);

  test('хэрэглэгч админы зам руу орвол буцаана', () {
    expect(go('/admin', as: user), '/home');
    expect(go('/admin/parcel/ABCD1234', as: user), '/home');
    expect(go('/home', as: user), isNull);
    expect(go('/home/add', as: user), isNull);
  });

  test('админ өөрийн нүүртэй', () {
    expect(go('/login', as: admin), '/admin');
    expect(go('/home', as: admin), '/admin');
    expect(go('/admin/parcel/ABCD1234', as: admin), isNull);
  });

  test('нэвтрээгүй бол зөвхөн нэвтрэх, бүртгүүлэх', () {
    expect(go('/home'), '/login');
    expect(go('/admin'), '/login');
    expect(go('/register'), isNull);
  });

  test('сэргээж дуустал splash дээр байна', () {
    expect(go('/home', isRestoring: true), '/splash');
    expect(go('/splash', isRestoring: true), isNull);
  });
}

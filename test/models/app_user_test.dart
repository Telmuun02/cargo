import 'package:cargo/data/models/app_user.dart';
import 'package:cargo/data/models/role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('шинэ хэрэглэгч анхнаасаа user ролетой', () {
    const user = AppUser(id: '1', name: 'Бат', phone: '99112233');
    expect(user.role, Role.user);
    expect(user.isAdmin, isFalse);
  });

  test('toMap, fromMap өгөгдлийг хэвээр хадгална', () {
    const admin = AppUser(
      id: '1',
      name: 'Админ',
      phone: '88001122',
      role: Role.admin,
    );
    final copy = AppUser.fromMap(admin.id, admin.toMap());
    expect(copy.id, admin.id);
    expect(copy.name, admin.name);
    expect(copy.phone, admin.phone);
    expect(copy.isAdmin, isTrue);
  });
}

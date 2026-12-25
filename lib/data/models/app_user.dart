import 'role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.role = Role.user,
  });

  final String id;
  final String name;
  final String phone;
  final Role role;

  bool get isAdmin => role == Role.admin;

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'role': role.name,
  };

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
    id: id,
    name: map['name'] as String,
    phone: map['phone'] as String,
    role: Role.values.byName(map['role'] as String),
  );
}

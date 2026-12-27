import 'package:flutter/foundation.dart';

import '../data/app_failure.dart';
import '../models/app_user.dart';
import '../data/firebase/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isRestoring = true;
  String? _restoreError;

  AppUser? get user => _user;
  bool get isRestoring => _isRestoring;
  String? get restoreError => _restoreError;

  // Апп нээгдэхэд өмнө нэвтэрсэн хэрэглэгчийг сэргээнэ
  Future<void> restore() async {
    _isRestoring = true;
    _restoreError = null;
    notifyListeners();
    try {
      _user = await _repository.currentUser();
      _isRestoring = false;
    } on AppFailure catch (e) {
      _restoreError = e.message;
    }
    notifyListeners();
  }

  // Шинэ хэрэглэгч бүртгэж, шууд нэвтрүүлнэ
  Future<void> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    _user = await _repository.register(
      name: name.trim(),
      phone: phone.trim(),
      password: password,
    );
    notifyListeners();
  }

  // Утас, нууц үгээр нэвтэрч, дэлгэцүүдэд мэдэгдэнэ
  Future<void> login({required String phone, required String password}) async {
    _user = await _repository.login(phone: phone.trim(), password: password);
    notifyListeners();
  }

  // Системээс гарч, хэрэглэгчийг хоосолно
  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../app_failure.dart';
import '../../models/app_user.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static String emailFromPhone(String phone) => '$phone@cargo.app';

  Future<AppUser?> currentUser() => _guard(() async {
    final account = _auth.currentUser;
    if (account == null) return null;
    final profile = await _loadProfile(account.uid);
    if (profile == null) await _auth.signOut();
    return profile;
  });

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: emailFromPhone(phone),
      password: password,
    );
    final account = credential.user!;
    final user = AppUser(id: account.uid, name: name, phone: phone);
    try {
      await _users.doc(user.id).set(user.toMap());
    } catch (_) {
      await account.delete();
      rethrow;
    }
    return user;
  });

  Future<AppUser> login({required String phone, required String password}) =>
      _guard(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: emailFromPhone(phone),
          password: password,
        );
        final profile = await _loadProfile(credential.user!.uid);
        if (profile == null) {
          await _auth.signOut();
          throw const AppFailure('Хэрэглэгчийн мэдээлэл олдсонгүй');
        }
        return profile;
      });

  Future<void> logout() => _guard(_auth.signOut);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<AppUser?> _loadProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    return data == null ? null : AppUser.fromMap(doc.id, data);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw AppFailure(_messageFor(e.code));
    }
  }

  String _messageFor(String code) => switch (code) {
    'email-already-in-use' => 'Энэ утас бүртгэлтэй байна',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Утас эсвэл нууц үг буруу байна',
    'too-many-requests' => 'Хэт олон оролдлого хийлээ. Түр хүлээнэ үү',
    'network-request-failed' ||
    'unavailable' => 'Интернэт холболтоо шалгана уу',
    _ => 'Алдаа гарлаа ($code)',
  };
}

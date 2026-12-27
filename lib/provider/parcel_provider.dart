import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/app_failure.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/status_history.dart';
import '../data/firebase/parcel_repository.dart';
import 'auth_provider.dart';

class ParcelProvider extends ChangeNotifier {
  // Нэвтрэлт өөрчлөгдөхийг сонсож эхэлнэ
  ParcelProvider(this._repository, this._auth) {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  final ParcelRepository _repository;
  final AuthProvider _auth;

  AppUser? _user;
  StreamSubscription<List<Parcel>>? _subscription;
  List<Parcel> _parcels = const [];
  bool _isLoading = false;
  String? _error;

  List<Parcel> get parcels => _parcels;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Ачааг id-аар нь жагсаалтаас хайж олно. Олдохгүй бол null
  Parcel? findById(String id) {
    for (final parcel in _parcels) {
      if (parcel.id == id) return parcel;
    }
    return null;
  }

  // Нэг ачааны төлөвийн түүхийг шууд сонсоно
  Stream<List<StatusHistory>> watchHistory(String parcelId) =>
      _repository.watchHistory(parcelId);

  // Ачааны жагсаалтыг ачаална. Админд бүх ачаа, хэрэглэгчид зөвхөн өөрийнх нь ирнэ
  // Сан өөрчлөгдөх бүрд жагсаалт өөрөө шинэчлэгдэнэ
  void load() {
    _subscription?.cancel();
    _subscription = null;
    _parcels = const [];
    _error = null;
    final user = _user;
    _isLoading = user != null;
    notifyListeners();
    if (user == null) return;

    _showCached(user);
    final stream = user.isAdmin
        ? _repository.watchAll()
        : _repository.watchMine(user.id);
    _subscription = stream.listen(
      (parcels) {
        _parcels = parcels;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = error is AppFailure ? error.message : 'Алдаа гарлаа';
        notifyListeners();
      },
    );
  }

  // Нэвтэрсэн хэрэглэгчийн нэр дээр шинэ ачаа нэмнэ
  Future<void> add({required String trackCode, required String description}) =>
      _repository.add(
        owner: _user!,
        trackCode: trackCode,
        description: description,
      );

  // Ачааны трак код, тайлбарыг засна
  Future<void> edit(
    Parcel parcel, {
    required String trackCode,
    required String description,
  }) =>
      _repository.edit(parcel, trackCode: trackCode, description: description);

  // Ачааг устгана
  Future<void> delete(Parcel parcel) => _repository.delete(parcel);

  // Админ ачааны жинг бүртгэнэ
  Future<void> setWeight(Parcel parcel, double weightKg) =>
      _repository.setWeight(parcel, weightKg);

  // Админ ачааны төлөвийг урагшлуулна
  Future<void> changeStatus(Parcel parcel, ParcelStatus to) =>
      _repository.changeStatus(parcel, to);

  // Серверээс хариу ирэхээс өмнө SQLite-д хадгалсан жагсаалтыг харуулна
  Future<void> _showCached(AppUser user) async {
    final cached = await _repository.cachedParcels(
      ownerId: user.isAdmin ? null : user.id,
    );
    if (user != _user || !_isLoading || cached.isEmpty) return;
    _parcels = cached;
    _isLoading = false;
    notifyListeners();
  }

  // Нэвтэрсэн хүн солигдвол жагсаалтыг шинээр ачаална
  void _onAuthChanged() {
    if (_auth.user?.id == _user?.id) return;
    _user = _auth.user;
    load();
  }

  // Хэрэггүй болоход сонсохоо зогсоож, санах ойг чөлөөлнө
  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _subscription?.cancel();
    super.dispose();
  }
}

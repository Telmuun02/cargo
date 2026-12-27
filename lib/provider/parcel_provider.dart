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

  Parcel? findById(String id) {
    for (final parcel in _parcels) {
      if (parcel.id == id) return parcel;
    }
    return null;
  }

  Stream<List<StatusHistory>> watchHistory(String parcelId) =>
      _repository.watchHistory(parcelId);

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

  Future<void> add({required String trackCode, required String description}) =>
      _repository.add(
        owner: _user!,
        trackCode: trackCode,
        description: description,
      );

  Future<void> edit(
    Parcel parcel, {
    required String trackCode,
    required String description,
  }) =>
      _repository.edit(parcel, trackCode: trackCode, description: description);

  Future<void> delete(Parcel parcel) => _repository.delete(parcel);

  Future<void> setWeight(Parcel parcel, double weightKg) =>
      _repository.setWeight(parcel, weightKg);

  Future<void> changeStatus(Parcel parcel, ParcelStatus to) =>
      _repository.changeStatus(parcel, to);

  Future<void> _showCached(AppUser user) async {
    final cached = await _repository.cachedParcels(
      ownerId: user.isAdmin ? null : user.id,
    );
    if (user != _user || !_isLoading || cached.isEmpty) return;
    _parcels = cached;
    _isLoading = false;
    notifyListeners();
  }

  void _onAuthChanged() {
    if (_auth.user?.id == _user?.id) return;
    _user = _auth.user;
    load();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _subscription?.cancel();
    super.dispose();
  }
}

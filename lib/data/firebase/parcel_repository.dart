import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/pricing.dart';
import '../../core/status_rules.dart';
import '../../core/validators.dart';
import '../app_failure.dart';
import '../local/local_database.dart';
import '../../models/app_user.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../models/status_history.dart';

class ParcelRepository {
  ParcelRepository({required this._local, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final LocalDatabase _local;
  final FirebaseFirestore _firestore;

  Future<List<Parcel>> cachedParcels({String? ownerId}) =>
      _local.findParcels(ownerId: ownerId);

  Stream<List<Parcel>> watchMine(String ownerId) =>
      _watch(_parcels.where('ownerId', isEqualTo: ownerId), ownerId: ownerId);

  Stream<List<Parcel>> watchAll() => _watch(_parcels);

  Stream<List<StatusHistory>> watchHistory(String parcelId) =>
      _snapshots(
        _parcels.doc(parcelId).collection('history').orderBy('changedAt'),
      ).asyncMap((snapshot) async {
        if (snapshot.metadata.isFromCache) return _local.findHistory(parcelId);
        final history = [
          for (final doc in snapshot.docs)
            StatusHistory.fromMap(doc.id, doc.data()),
        ];
        await _local.replaceHistory(parcelId, history);
        return history;
      });

  Future<void> add({
    required AppUser owner,
    required String trackCode,
    required String description,
  }) async {
    final code = _checkedTrackCode(trackCode);
    final parcel = Parcel(
      id: code,
      trackCode: code,
      description: description.trim(),
      ownerId: owner.id,
      ownerName: owner.name,
      ownerPhone: owner.phone,
      createdAt: DateTime.now(),
    );
    return _transaction((tx) async {
      await _ensureTrackCodeFree(tx, code);
      _create(tx, parcel);
    });
  }

  Future<void> edit(
    Parcel parcel, {
    required String trackCode,
    required String description,
  }) async {
    final code = _checkedTrackCode(trackCode);
    return _transaction((tx) async {
      final current = await _read(tx, parcel.id);
      _ensureEditable(current);
      if (code == current.id) {
        tx.update(_parcels.doc(code), {'description': description.trim()});
        return;
      }
      await _ensureTrackCodeFree(tx, code);
      _remove(tx, current.id);
      _create(
        tx,
        Parcel(
          id: code,
          trackCode: code,
          description: description.trim(),
          ownerId: current.ownerId,
          ownerName: current.ownerName,
          ownerPhone: current.ownerPhone,
          createdAt: current.createdAt,
        ),
      );
    });
  }

  Future<void> delete(Parcel parcel) => _transaction((tx) async {
    _ensureEditable(await _read(tx, parcel.id));
    _remove(tx, parcel.id);
  });

  Future<void> setWeight(Parcel parcel, double weightKg) async {
    final error = validateWeight('$weightKg');
    if (error != null) throw AppFailure(error);
    return _transaction((tx) async {
      final current = await _read(tx, parcel.id);
      if (!canSetWeight(current.status)) {
        throw const AppFailure('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ');
      }
      tx.update(_parcels.doc(parcel.id), {
        'weightKg': weightKg,
        'price': calculatePrice(weightKg),
      });
    });
  }

  Future<void> changeStatus(Parcel parcel, ParcelStatus to) =>
      _transaction((tx) async {
        final current = await _read(tx, parcel.id);
        final error = checkTransition(
          current.status,
          to,
          weightKg: current.weightKg,
        );
        if (error != null) throw AppFailure(error);
        tx.update(_parcels.doc(parcel.id), {'status': to.name});
        _writeHistory(tx, parcel.id, to, DateTime.now());
      });

  CollectionReference<Map<String, dynamic>> get _parcels =>
      _firestore.collection('parcels');

  Stream<List<Parcel>> _watch(
    Query<Map<String, dynamic>> query, {
    String? ownerId,
  }) => _snapshots(query).asyncMap((snapshot) async {
    if (snapshot.metadata.isFromCache) {
      final cached = await _local.findParcels(ownerId: ownerId);
      if (cached.isEmpty) throw AppFailure(_messageFor('unavailable'));
      return cached;
    }
    final parcels = [
      for (final doc in snapshot.docs) Parcel.fromMap(doc.id, doc.data()),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _local.replaceParcels(parcels);
    return parcels;
  });

  Stream<QuerySnapshot<Map<String, dynamic>>> _snapshots(
    Query<Map<String, dynamic>> query,
  ) => query
      .snapshots(includeMetadataChanges: true)
      .handleError(
        (Object e) =>
            throw AppFailure(_messageFor((e as FirebaseException).code)),
        test: (e) => e is FirebaseException,
      );

  String _messageFor(String code) => switch (code) {
    'permission-denied' => 'Энэ үйлдлийг хийх эрхгүй байна',
    'unavailable' => 'Интернэт холболтоо шалгана уу',
    _ => 'Алдаа гарлаа ($code)',
  };

  String _checkedTrackCode(String value) {
    final error = validateTrackCode(value);
    if (error != null) throw AppFailure(error);
    return normalizeTrackCode(value);
  }

  Future<Parcel> _read(Transaction tx, String id) async {
    final doc = await tx.get(_parcels.doc(id));
    final data = doc.data();
    if (data == null) throw const AppFailure('Ачаа олдсонгүй');
    return Parcel.fromMap(doc.id, data);
  }

  Future<void> _ensureTrackCodeFree(Transaction tx, String code) async {
    const taken = AppFailure('Энэ трак код бүртгэлтэй байна');
    try {
      final doc = await tx.get(_parcels.doc(code));
      if (doc.exists) throw taken;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw taken;
      rethrow;
    }
  }

  void _ensureEditable(Parcel parcel) {
    if (!canEditOrDelete(parcel.status)) {
      throw const AppFailure(
        'Зөвхөн «Бүртгүүлсэн» төлөвтэй ачааг засаж, устгана',
      );
    }
  }

  void _create(Transaction tx, Parcel parcel) {
    tx.set(_parcels.doc(parcel.id), parcel.toMap());
    _writeHistory(tx, parcel.id, parcel.status, parcel.createdAt);
  }

  void _remove(Transaction tx, String id) {
    tx.delete(_historyDoc(id, ParcelStatus.registered));
    tx.delete(_parcels.doc(id));
  }

  void _writeHistory(
    Transaction tx,
    String parcelId,
    ParcelStatus status,
    DateTime changedAt,
  ) {
    final history = StatusHistory(
      id: status.name,
      parcelId: parcelId,
      status: status,
      changedAt: changedAt,
    );
    tx.set(_historyDoc(parcelId, status), history.toMap());
  }

  DocumentReference<Map<String, dynamic>> _historyDoc(
    String parcelId,
    ParcelStatus status,
  ) => _parcels.doc(parcelId).collection('history').doc(status.name);

  Future<void> _transaction(Future<void> Function(Transaction tx) body) async {
    try {
      await _firestore.runTransaction(body);
    } on FirebaseException catch (e) {
      throw AppFailure(_messageFor(e.code));
    }
  }
}

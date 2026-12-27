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

  // SQLite-д хадгалсан ачаануудыг авна
  Future<List<Parcel>> cachedParcels({String? ownerId}) =>
      _local.findParcels(ownerId: ownerId);

  // Зөвхөн тухайн хэрэглэгчийн ачааг сонсоно
  Stream<List<Parcel>> watchMine(String ownerId) =>
      _watch(_parcels.where('ownerId', isEqualTo: ownerId), ownerId: ownerId);

  // Бүх ачааг сонсоно, админд зориулсан
  Stream<List<Parcel>> watchAll() => _watch(_parcels);

  // Ачааны төлөвийн түүхийг огноогоор нь эрэмбэлж сонсоно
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

  // Трак код давхардаагүй бол шинэ ачаа нэмнэ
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

  // Ачааг засна. Трак код өөрчлөгдвөл хуучныг устгаад шинээр үүсгэнэ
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

  // «Бүртгүүлсэн» төлөвтэй ачааг түүхтэй нь устгана
  Future<void> delete(Parcel parcel) => _transaction((tx) async {
    _ensureEditable(await _read(tx, parcel.id));
    _remove(tx, parcel.id);
  });

  // Жинг хадгалахдаа үнийг хамт бодож хадгална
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

  // Төлөвийг солихдоо түүхийг нэг transaction-д хамт бичнэ
  // Нэг нь амжилтгүй бол хоёулаа хадгалагдахгүй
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

  // Firestore-ийн parcels цуглуулга
  CollectionReference<Map<String, dynamic>> get _parcels =>
      _firestore.collection('parcels');

  // Серверээс ирсэн ачааг SQLite-д хуулна. Интернэтгүй бол SQLite-аас уншина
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

  // Firestore-ийн өөрчлөлтийг сонсож, алдааг ойлгомжтой мессеж болгоно
  Stream<QuerySnapshot<Map<String, dynamic>>> _snapshots(
    Query<Map<String, dynamic>> query,
  ) => query
      .snapshots(includeMetadataChanges: true)
      .handleError(
        (Object e) =>
            throw AppFailure(_messageFor((e as FirebaseException).code)),
        test: (e) => e is FirebaseException,
      );

  // Алдааны кодыг монгол мессеж болгоно
  String _messageFor(String code) => switch (code) {
    'permission-denied' => 'Энэ үйлдлийг хийх эрхгүй байна',
    'unavailable' => 'Интернэт холболтоо шалгана уу',
    _ => 'Алдаа гарлаа ($code)',
  };

  // Трак кодыг шалгаад том үсгээр буцаана. Буруу бол алдаа өгнө
  String _checkedTrackCode(String value) {
    final error = validateTrackCode(value);
    if (error != null) throw AppFailure(error);
    return normalizeTrackCode(value);
  }

  // Ачааны хамгийн сүүлийн төлөвийг серверээс уншина
  Future<Parcel> _read(Transaction tx, String id) async {
    final doc = await tx.get(_parcels.doc(id));
    final data = doc.data();
    if (data == null) throw const AppFailure('Ачаа олдсонгүй');
    return Parcel.fromMap(doc.id, data);
  }

  // Трак код бүртгэлтэй эсэхийг шалгана. Бүртгэлтэй бол алдаа өгнө
  // Бусдын ачааг унших эрхгүй тул permission-denied гэвэл мөн бүртгэлтэй гэж үзнэ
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

  // Ачааг засаж, устгаж болох төлөвт байгаа эсэхийг шалгана
  void _ensureEditable(Parcel parcel) {
    if (!canEditOrDelete(parcel.status)) {
      throw const AppFailure(
        'Зөвхөн «Бүртгүүлсэн» төлөвтэй ачааг засаж, устгана',
      );
    }
  }

  // Ачаа болон түүний анхны түүхийг хамт бичнэ
  void _create(Transaction tx, Parcel parcel) {
    tx.set(_parcels.doc(parcel.id), parcel.toMap());
    _writeHistory(tx, parcel.id, parcel.status, parcel.createdAt);
  }

  // Ачаа болон түүний түүхийг хамт устгана
  void _remove(Transaction tx, String id) {
    tx.delete(_historyDoc(id, ParcelStatus.registered));
    tx.delete(_parcels.doc(id));
  }

  // Төлөвт орсон огноог түүхэнд бичнэ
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

  // Түүхийн баримтын байрлал. Төлөв бүрд нэг л бичлэг байна
  DocumentReference<Map<String, dynamic>> _historyDoc(
    String parcelId,
    ParcelStatus status,
  ) => _parcels.doc(parcelId).collection('history').doc(status.name);

  // Үйлдлүүдийг нэг transaction-д ажиллуулна: бүгд хадгалагдана, эсвэл аль нь ч үгүй
  Future<void> _transaction(Future<void> Function(Transaction tx) body) async {
    try {
      await _firestore.runTransaction(body);
    } on FirebaseException catch (e) {
      throw AppFailure(_messageFor(e.code));
    }
  }
}

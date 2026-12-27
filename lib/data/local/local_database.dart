import 'package:sqflite/sqflite.dart';

import '../../models/app_user.dart';
import '../../models/parcel.dart';
import '../../models/role.dart';
import '../../models/status_history.dart';

class LocalDatabase {
  LocalDatabase._(this._db);

  final Database _db;

  // SQLite санг нээнэ. Анх удаа бол хүснэгтүүдийг үүсгэнэ
  static Future<LocalDatabase> open([String path = 'cargo.db']) async {
    final db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createTables,
    );
    return LocalDatabase._(db);
  }

  // users, parcels, status_history хүснэгт үүсгэж, хооронд нь холбоно
  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE parcels (
        id TEXT PRIMARY KEY,
        trackCode TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        ownerId TEXT NOT NULL REFERENCES users (id),
        createdAt INTEGER NOT NULL,
        status TEXT NOT NULL,
        weightKg REAL,
        price INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE status_history (
        parcelId TEXT NOT NULL REFERENCES parcels (id) ON DELETE CASCADE,
        status TEXT NOT NULL,
        changedAt INTEGER NOT NULL,
        PRIMARY KEY (parcelId, status)
      )
    ''');
  }

  // Хэрэглэгчийг id-аар нь хайна
  Future<AppUser?> findUser(String id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(id, rows.single);
  }

  // Хэрэглэгчийг хадгална, байвал шинэчилнэ
  Future<void> saveUser(AppUser user) =>
      _upsert(_db, 'users', user.id, user.toMap());

  // Ачааг эзний нэр, утастай нь хамт уншина. ownerId өгвөл зөвхөн түүнийхийг
  Future<List<Parcel>> findParcels({String? ownerId}) async {
    final rows = await _db.rawQuery(
      '''
      SELECT parcels.*, users.name AS ownerName, users.phone AS ownerPhone
      FROM parcels
      JOIN users ON users.id = parcels.ownerId
      ${ownerId == null ? '' : 'WHERE parcels.ownerId = ?'}
      ORDER BY parcels.createdAt DESC
    ''',
      [?ownerId],
    );
    return [for (final row in rows) Parcel.fromMap(row['id'] as String, row)];
  }

  // Утсан дээрх ачааг серверийнхтэй ижил болгоно. Серверт байхгүйг нь устгана
  Future<void> replaceParcels(List<Parcel> parcels) =>
      _db.transaction((txn) async {
        final ids = {for (final parcel in parcels) parcel.id};
        for (final row in await txn.query('parcels', columns: ['id'])) {
          if (ids.contains(row['id'])) continue;
          await txn.delete('parcels', where: 'id = ?', whereArgs: [row['id']]);
        }
        for (final parcel in parcels) {
          await _upsert(txn, 'users', parcel.ownerId, {
            'name': parcel.ownerName,
            'phone': parcel.ownerPhone,
            'role': Role.user.name,
          });
          final values = parcel.toMap()
            ..remove('ownerName')
            ..remove('ownerPhone');
          await _upsert(txn, 'parcels', parcel.id, values);
        }
      });

  // Нэг ачааны төлөвийн түүхийг уншина
  Future<List<StatusHistory>> findHistory(String parcelId) async {
    final rows = await _db.query(
      'status_history',
      where: 'parcelId = ?',
      whereArgs: [parcelId],
      orderBy: 'changedAt',
    );
    return [
      for (final row in rows)
        StatusHistory.fromMap(row['status'] as String, row),
    ];
  }

  // Ачааны түүхийг серверээс ирснээр солино
  Future<void> replaceHistory(String parcelId, List<StatusHistory> history) =>
      _db.transaction((txn) async {
        final parcel = await txn.query(
          'parcels',
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [parcelId],
        );
        if (parcel.isEmpty) return;
        await txn.delete(
          'status_history',
          where: 'parcelId = ?',
          whereArgs: [parcelId],
        );
        for (final entry in history) {
          await txn.insert('status_history', entry.toMap());
        }
      });

  // Гарах үед бүх өгөгдлийг устгана. Түүх нь ачаатайгаа хамт устна
  Future<void> clear() => _db.transaction((txn) async {
    await txn.delete('parcels');
    await txn.delete('users');
  });

  // Санг хаана
  Future<void> close() => _db.close();

  // Мөр байвал шинэчилнэ, байхгүй бол шинээр нэмнэ
  Future<void> _upsert(
    DatabaseExecutor db,
    String table,
    String id,
    Map<String, Object?> values,
  ) async {
    final updated = await db.update(
      table,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) await db.insert(table, {'id': id, ...values});
  }
}

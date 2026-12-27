import 'package:cargo/data/local/local_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<LocalDatabase> openTestDatabase() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;
  return LocalDatabase.open(inMemoryDatabasePath);
}

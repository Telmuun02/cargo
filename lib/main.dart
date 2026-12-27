import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local/local_database.dart';
import 'data/firebase/auth_repository.dart';
import 'data/firebase/parcel_repository.dart';
import 'firebase_options.dart';
import 'provider/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  final local = await LocalDatabase.open();
  final auth = AuthProvider(AuthRepository(local: local))..restore();
  runApp(
    CargoApp(
      auth: auth,
      parcelRepository: ParcelRepository(local: local),
    ),
  );
}

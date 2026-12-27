import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/firebase/parcel_repository.dart';
import 'provider/auth_provider.dart';
import 'provider/parcel_provider.dart';
import 'core/router.dart';
import 'core/theme.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.auth,
    required this.parcelRepository,
  });

  final AuthProvider auth;
  final ParcelRepository parcelRepository;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final GoRouter _router = createRouter(auth: widget.auth);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.auth),
        ChangeNotifierProvider(
          create: (_) => ParcelProvider(widget.parcelRepository, widget.auth),
        ),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}

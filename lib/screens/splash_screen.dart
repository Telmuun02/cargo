import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final error = auth.restoreError;
    return Scaffold(
      body: Center(
        child: error == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  Text(error),
                  FilledButton(
                    onPressed: auth.restore,
                    child: const Text('Дахин оролдох'),
                  ),
                ],
              ),
      ),
    );
  }
}

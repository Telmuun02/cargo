import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../widgets/logout_button.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select((AuthProvider auth) => auth.user?.name ?? '');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүх ачаа'),
        actions: const [LogoutButton()],
      ),
      body: Center(child: Text('Сайн байна уу, $name')),
    );
  }
}

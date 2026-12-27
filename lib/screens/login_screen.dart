import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../provider/auth_provider.dart';
import '../core/validators.dart';
import '../widgets/auth_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Нэвтрэх',
      submitLabel: 'Нэвтрэх',
      onSubmit: () => context.read<AuthProvider>().login(
        phone: _phone.text,
        password: _password.text,
      ),
      fields: [
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Утас'),
          validator: validatePhone,
        ),
        TextFormField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Нууц үг'),
          validator: validatePassword,
        ),
      ],
      footer: TextButton(
        onPressed: () => context.go(Routes.register),
        child: const Text('Шинээр бүртгүүлэх'),
      ),
    );
  }
}

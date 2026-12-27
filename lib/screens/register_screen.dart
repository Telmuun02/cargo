import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../provider/auth_provider.dart';
import '../core/validators.dart';
import '../widgets/auth_form.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Бүртгүүлэх',
      submitLabel: 'Бүртгүүлэх',
      onSubmit: () => context.read<AuthProvider>().register(
        name: _name.text,
        phone: _phone.text,
        password: _password.text,
      ),
      fields: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Нэр'),
          validator: (value) => validateRequired(value, 'Нэр'),
        ),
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
        onPressed: () => context.go(Routes.login),
        child: const Text('Бүртгэлтэй бол нэвтрэх'),
      ),
    );
  }
}

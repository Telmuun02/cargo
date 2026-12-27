import 'package:flutter/material.dart';

import 'submit_form.dart';

class AuthForm extends StatelessWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.footer,
  });

  final String title;
  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                SubmitForm(
                  fields: fields,
                  submitLabel: submitLabel,
                  onSubmit: onSubmit,
                ),
                footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

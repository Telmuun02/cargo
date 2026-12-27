import 'package:flutter/material.dart';

import '../data/app_failure.dart';

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(actionLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<void> runWithMessage(
  BuildContext context,
  Future<void> Function() action, {
  required String success,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  String message;
  try {
    await action();
    message = success;
  } on AppFailure catch (e) {
    message = e.message;
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

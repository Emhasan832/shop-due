import 'package:flutter/material.dart';

Future<void> showErrorDialog(
  BuildContext context,
  String message, {
  String title = 'Error',
  VoidCallback? onRetry,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
        if (onRetry != null)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              onRetry();
            },
            child: const Text('Retry'),
          ),
      ],
    ),
  );
}

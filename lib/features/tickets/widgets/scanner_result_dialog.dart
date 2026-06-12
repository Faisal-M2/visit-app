import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// Dialog shown after a ticket token has been verified, with the
/// accepted/rejected title, a detail message, and "scan again" / "done"
/// actions. Pops itself before invoking either callback.
class ScannerResultDialog extends StatelessWidget {
  const ScannerResultDialog({
    super.key,
    required this.title,
    required this.message,
    required this.scanAgainLabel,
    required this.doneLabel,
    required this.onScanAgain,
    required this.onDone,
  });

  final String title;
  final String message;
  final String scanAgainLabel;
  final String doneLabel;
  final VoidCallback onScanAgain;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(color: AppColors.secondaryText),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onScanAgain();
          },
          child: Text(scanAgainLabel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDone();
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.blue),
          child: Text(doneLabel),
        ),
      ],
    );
  }
}

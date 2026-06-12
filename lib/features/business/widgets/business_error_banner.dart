import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// Inline error banner shown above the "Add your business" form
/// (duplicate-submission or generic submit errors).
class BusinessErrorBanner extends StatelessWidget {
  const BusinessErrorBanner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.fuchsia.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.fuchsia.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.fuchsia,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.primaryText),
            ),
          ),
        ],
      ),
    );
  }
}

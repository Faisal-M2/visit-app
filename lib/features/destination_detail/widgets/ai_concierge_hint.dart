import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

class AiConciergeHint extends StatelessWidget {
  const AiConciergeHint({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined, color: AppColors.fuchsia),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.secondaryText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

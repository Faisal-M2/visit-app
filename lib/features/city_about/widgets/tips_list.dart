import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

/// Checkmark-bulleted list of practical travel tips on the City About page.
class CityTipsList extends StatelessWidget {
  const CityTipsList({super.key, required this.tips});

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < tips.length; i++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.categoryGreen,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tips[i],
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (i != tips.length - 1) const SizedBox(height: 11),
        ],
      ],
    );
  }
}

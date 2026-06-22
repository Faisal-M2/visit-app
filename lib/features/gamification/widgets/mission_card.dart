import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/gamification/models/gamification_models.dart';

class GamificationMissionCard extends StatelessWidget {
  const GamificationMissionCard({
    super.key,
    required this.mission,
    required this.isCompleted,
    required this.currentProgress,
  });

  final GamificationMission mission;
  final bool isCompleted;
  final int currentProgress;

  @override
  Widget build(BuildContext context) {
    final progress = min(currentProgress, mission.targetCount);
    final progressRatio = progress / mission.targetCount;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isCompleted ? AppColors.brandGreen : AppColors.border,
          width: isCompleted ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.brandGreen.withValues(alpha: 0.15)
                      : AppColors.fuchsia.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isCompleted ? Icons.check_circle_rounded : mission.icon,
                  color: isCompleted ? AppColors.brandGreen : AppColors.blue,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.titleKey.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ).copyWith(color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mission.descriptionKey.tr(),
                      style: const TextStyle(
                        fontSize: 14,
                      ).copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Progress Bar Area
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.brandGreen.withValues(alpha: 0.1)
                      : AppColors.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: isCompleted
                          ? AppColors.brandGreen
                          : AppColors.gold,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${mission.points} ${'gamification.pts'.tr()}',
                      style:
                          const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ).copyWith(
                            color: isCompleted
                                ? AppColors.brandGreen
                                : AppColors.gold,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progressRatio,
            backgroundColor: AppColors.surface,
            color: isCompleted ? AppColors.brandGreen : AppColors.blue,
            borderRadius: BorderRadius.circular(4),
            minHeight: 8,
          ),
        ],
      ),
    );
  }
}

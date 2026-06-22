import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/gamification/models/gamification_models.dart';

class GamificationAchievementBadge extends StatelessWidget {
  const GamificationAchievementBadge({
    super.key,
    required this.achievement,
    required this.isUnlocked,
  });

  final GamificationAchievement achievement;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isUnlocked ? AppColors.brandGreen : AppColors.border,
          width: isUnlocked ? 2.0 : 1.0,
        ),
        boxShadow: [
          if (isUnlocked)
            BoxShadow(
              color: AppColors.brandGreen.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isUnlocked
                    ? [AppColors.gold, AppColors.gold.withValues(alpha: 0.7)]
                    : [AppColors.surface, AppColors.background],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: isUnlocked
                    ? AppColors.gold.withValues(alpha: 0.5)
                    : AppColors.border,
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                isUnlocked ? achievement.icon : Icons.lock_rounded,
                color: isUnlocked ? Colors.white : AppColors.secondaryText,
                size: 36,
              ),
            ),
          ),
          const Spacer(),
          Text(
            achievement.titleKey.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)
                .copyWith(
                  color: isUnlocked
                      ? AppColors.primaryText
                      : AppColors.secondaryText,
                ),
          ),
          if (isUnlocked) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brandGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'gamification.unlocked'.tr(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ).copyWith(color: AppColors.brandGreen),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

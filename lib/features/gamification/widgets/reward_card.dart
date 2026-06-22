import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/features/gamification/models/gamification_models.dart';

class GamificationRewardCard extends StatelessWidget {
  const GamificationRewardCard({
    super.key,
    required this.reward,
    required this.isRedeemed,
    required this.canAfford,
    required this.onRedeem,
  });

  final GamificationReward reward;
  final bool isRedeemed;
  final bool canAfford;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isRedeemed ? AppColors.brandGreen : AppColors.border,
          width: 1.5,
        ),
        boxShadow: [
          if (canAfford && !isRedeemed)
            BoxShadow(
              color: AppColors.fuchsia.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isRedeemed
                    ? [
                        AppColors.brandGreen,
                        AppColors.brandGreen.withValues(alpha: 0.7),
                      ]
                    : canAfford
                    ? [AppColors.fuchsia, AppColors.blue]
                    : [AppColors.surface, AppColors.border],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isRedeemed ? Icons.check_circle_rounded : reward.icon,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.titleKey.tr(),
                  style:
                      const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ).copyWith(
                        color: isRedeemed
                            ? AppColors.brandGreen
                            : AppColors.primaryText,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  reward.descriptionKey.tr(),
                  style: const TextStyle(
                    fontSize: 14,
                  ).copyWith(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          size: 16,
                          color: isRedeemed
                              ? AppColors.brandGreen
                              : AppColors.gold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${reward.cost} ${'gamification.pts'.tr()}',
                          style:
                              const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ).copyWith(
                                color: isRedeemed
                                    ? AppColors.brandGreen
                                    : AppColors.gold,
                              ),
                        ),
                      ],
                    ),
                    if (!isRedeemed)
                      FilledButton(
                        onPressed: canAfford ? onRedeem : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.fuchsia,
                          disabledBackgroundColor: AppColors.surface,
                          disabledForegroundColor: AppColors.secondaryText,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 0,
                          ),
                          minimumSize: const Size(0, 36),
                        ),
                        child: Text(
                          'gamification.redeemBtn'.tr(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

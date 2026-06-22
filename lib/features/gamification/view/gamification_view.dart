import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/localization/l10n.dart';

import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';
import 'package:visit_app/features/gamification/models/gamification_models.dart';
import 'package:visit_app/features/gamification/viewmodel/gamification_viewmodel.dart';
import 'package:visit_app/features/gamification/widgets/achievement_badge.dart';
import 'package:visit_app/features/gamification/widgets/mission_card.dart';
import 'package:visit_app/features/gamification/widgets/reward_card.dart';

class GamificationView extends StatelessWidget {
  const GamificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _GamificationViewContent();
  }
}

class _GamificationViewContent extends StatefulWidget {
  const _GamificationViewContent();

  @override
  State<_GamificationViewContent> createState() => _GamificationViewContentState();
}

class _GamificationViewContentState extends State<_GamificationViewContent> {
  double _scrollOffset = 0.0;

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      if (notification.metrics.axis == Axis.vertical) {
        setState(() {
          _scrollOffset = notification.metrics.pixels;
        });
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GamificationViewModel>();

    if (!vm.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final favs = context.watch<FavoritesViewModel>();
    final favoritesCount =
        favs.favoriteDestinations.length + favs.favoriteEvents.length;
    final tripsCount = context.watch<TripViewModel>().selectedCount;

    // Calculate opacity based on scroll offset. 
    // Start fading at 0, max fade at 300 pixels (more gradual).
    // Min opacity: 0.35 to make it more transparent as requested.
    double headerOpacity = 1.0 - (_scrollOffset / 300.0).clamp(0.0, 0.65);

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Opacity(
          opacity: headerOpacity,
          child: AppBar(
            title: Text(
              'gamification.title'.tr(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            leading: const BackButton(),
            backgroundColor: AppColors.background.withValues(alpha: 0.85),
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
        ),
      ),
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Opacity(
              opacity: headerOpacity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Points Header
                  Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A4B82), // Dark Blue to match screenshot
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'gamification.yourPoints'.tr(),
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyFor(context.localeCode),
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.gold, // Orange/Gold
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.star_rounded,
                                color: Color(0xFF1A4B82), // Icon matches background
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${vm.totalPoints}',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(
                                'gamification.pts'.tr(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Tabs
                  TabBar(
                    labelColor: AppColors.gold,
                    unselectedLabelColor: AppColors.secondaryText,
                    indicatorColor: AppColors.gold,
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    tabs: [
                      Tab(text: 'gamification.tabChallenges'.tr()),
                      Tab(text: 'gamification.tabRewards'.tr()),
                      Tab(text: 'gamification.tabAchievements'.tr()),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tab Views
            Expanded(
              child: TabBarView(
                children: [
                  // Missions Tab
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: GamificationCatalog.missions.length,
                    itemBuilder: (context, index) {
                      final mission = GamificationCatalog.missions[index];
                      final currentProgress = vm.getMissionProgress(
                        mission,
                        favoritesCount: favoritesCount,
                        tripsCount: tripsCount,
                      );
                      return GamificationMissionCard(
                        mission: mission,
                        isCompleted: vm.completedMissions.contains(mission.id),
                        currentProgress: currentProgress,
                      );
                    },
                  ),

                  // Rewards Tab
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: GamificationCatalog.rewards.length,
                    itemBuilder: (context, index) {
                      final reward = GamificationCatalog.rewards[index];
                      return GamificationRewardCard(
                        reward: reward,
                        isRedeemed: vm.redeemedRewards.contains(reward.id),
                        canAfford: vm.totalPoints >= reward.cost,
                        onRedeem: () => vm.redeemReward(reward),
                      );
                    },
                  ),

                  // Achievements Tab
                  GridView.builder(
                    padding: const EdgeInsets.all(24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 32,
                          crossAxisSpacing: 24,
                          childAspectRatio: 0.8,
                        ),
                    itemCount: GamificationCatalog.achievements.length,
                    itemBuilder: (context, index) {
                      final achievement =
                          GamificationCatalog.achievements[index];
                      return GamificationAchievementBadge(
                        achievement: achievement,
                        isUnlocked: vm.unlockedAchievements.contains(
                          achievement.id,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )));
  }
}

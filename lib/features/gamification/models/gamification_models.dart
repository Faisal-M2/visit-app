import 'package:flutter/material.dart';

enum MissionType { favorites, trips, manual }

class GamificationMission {
  const GamificationMission({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.points,
    required this.icon,
    required this.targetCount,
    required this.type,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final int points;
  final IconData icon;
  final int targetCount;
  final MissionType type;
}

class GamificationReward {
  const GamificationReward({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.cost,
    required this.icon,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final int cost;
  final IconData icon;
}

class GamificationAchievement {
  const GamificationAchievement({
    required this.id,
    required this.titleKey,
    required this.icon,
  });

  final String id;
  final String titleKey;
  final IconData icon;
}

// Static catalog of data for the MVP
class GamificationCatalog {
  static const List<GamificationMission> missions = [
    GamificationMission(
      id: 'm1',
      titleKey: 'gamification.missions.m1_title',
      descriptionKey: 'gamification.missions.m1_desc',
      points: 10,
      icon: Icons.favorite_border_rounded,
      targetCount: 1,
      type: MissionType.favorites,
    ),
    GamificationMission(
      id: 'm2',
      titleKey: 'gamification.missions.m2_title',
      descriptionKey: 'gamification.missions.m2_desc',
      points: 30,
      icon: Icons.favorite_rounded,
      targetCount: 3,
      type: MissionType.favorites,
    ),
    GamificationMission(
      id: 'm3',
      titleKey: 'gamification.missions.m3_title',
      descriptionKey: 'gamification.missions.m3_desc',
      points: 100,
      icon: Icons.volunteer_activism_rounded,
      targetCount: 10,
      type: MissionType.favorites,
    ),
    GamificationMission(
      id: 'm4',
      titleKey: 'gamification.missions.m4_title',
      descriptionKey: 'gamification.missions.m4_desc',
      points: 15,
      icon: Icons.map_rounded,
      targetCount: 1,
      type: MissionType.trips,
    ),
    GamificationMission(
      id: 'm5',
      titleKey: 'gamification.missions.m5_title',
      descriptionKey: 'gamification.missions.m5_desc',
      points: 50,
      icon: Icons.add_location_alt_rounded,
      targetCount: 5,
      type: MissionType.trips,
    ),
  ];

  static const List<GamificationReward> rewards = [
    GamificationReward(
      id: 'r1',
      titleKey: 'gamification.rewards.r1_title',
      descriptionKey: 'gamification.rewards.r1_desc',
      cost: 50,
      icon: Icons.discount_rounded,
    ),
    GamificationReward(
      id: 'r2',
      titleKey: 'gamification.rewards.r2_title',
      descriptionKey: 'gamification.rewards.r2_desc',
      cost: 100,
      icon: Icons.loyalty_rounded,
    ),
    GamificationReward(
      id: 'r3',
      titleKey: 'gamification.rewards.r3_title',
      descriptionKey: 'gamification.rewards.r3_desc',
      cost: 200,
      icon: Icons.confirmation_number_rounded,
    ),
    GamificationReward(
      id: 'r4',
      titleKey: 'gamification.rewards.r4_title',
      descriptionKey: 'gamification.rewards.r4_desc',
      cost: 300,
      icon: Icons.local_cafe_rounded,
    ),
    GamificationReward(
      id: 'r5',
      titleKey: 'gamification.rewards.r5_title',
      descriptionKey: 'gamification.rewards.r5_desc',
      cost: 500,
      icon: Icons.museum_rounded,
    ),
  ];

  static const List<GamificationAchievement> achievements = [
    GamificationAchievement(
      id: 'a1',
      titleKey: 'gamification.achievements.a1_title',
      icon: Icons.explore_rounded,
    ),
    GamificationAchievement(
      id: 'a2',
      titleKey: 'gamification.achievements.a2_title',
      icon: Icons.favorite_rounded,
    ),
    GamificationAchievement(
      id: 'a3',
      titleKey: 'gamification.achievements.a3_title',
      icon: Icons.map_rounded,
    ),
    GamificationAchievement(
      id: 'a4',
      titleKey: 'gamification.achievements.a4_title',
      icon: Icons.star_rounded,
    ),
  ];
}

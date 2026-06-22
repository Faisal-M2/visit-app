import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visit_app/features/gamification/models/gamification_models.dart';

class GamificationUnlock {
  final String titleKey;
  final String subtitleKey;
  final bool isAchievement;
  final IconData icon;

  GamificationUnlock({
    required this.titleKey,
    required this.subtitleKey,
    required this.isAchievement,
    required this.icon,
  });
}

class GamificationViewModel extends ChangeNotifier {
  GamificationViewModel() {
    _init();
  }

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  int _totalPoints = 0;
  int get totalPoints => _totalPoints;

  final Set<String> _completedMissions = {};
  Set<String> get completedMissions => _completedMissions;

  final Set<String> _redeemedRewards = {};
  Set<String> get redeemedRewards => _redeemedRewards;

  final Set<String> _unlockedAchievements = {};
  Set<String> get unlockedAchievements => _unlockedAchievements;

  static const _keyPoints = 'gamification_points';
  static const _keyCompletedMissions = 'gamification_completed_missions';
  static const _keyRedeemedRewards = 'gamification_redeemed_rewards';
  static const _keyUnlockedAchievements = 'gamification_unlocked_achievements';

  Future<void>? _initFuture;

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _totalPoints = prefs.getInt(_keyPoints) ?? 0;
    _completedMissions.addAll(prefs.getStringList(_keyCompletedMissions) ?? []);
    _redeemedRewards.addAll(prefs.getStringList(_keyRedeemedRewards) ?? []);
    _unlockedAchievements.addAll(
      prefs.getStringList(_keyUnlockedAchievements) ?? [],
    );
    _isInitialized = true;
    notifyListeners();
  }

  Future<List<GamificationUnlock>> evaluateProgress({
    required int favoritesCount,
    required int tripsCount,
  }) async {
    // Prevent evaluating before initialization has loaded completed missions.
    if (!_isInitialized) {
      _initFuture ??= _init();
      await _initFuture;
    }

    bool changed = false;
    List<GamificationUnlock> newlyUnlocked = [];

    for (final mission in GamificationCatalog.missions) {
      if (_completedMissions.contains(mission.id)) continue;

      int currentCount = 0;
      if (mission.type == MissionType.favorites) {
        currentCount = favoritesCount;
      } else if (mission.type == MissionType.trips) {
        currentCount = tripsCount;
      }

      if (currentCount >= mission.targetCount) {
        _completedMissions.add(mission.id);
        _totalPoints += mission.points;
        changed = true;
        newlyUnlocked.add(GamificationUnlock(
          titleKey: mission.titleKey,
          subtitleKey: mission.descriptionKey,
          isAchievement: false,
          icon: mission.icon,
        ));
      }
    }

    if (changed) {
      // Achievement logic
      void checkAchievement(String id, bool condition) {
        if (condition && !_unlockedAchievements.contains(id)) {
          _unlockedAchievements.add(id);
          final achievement = GamificationCatalog.achievements.firstWhere(
            (a) => a.id == id,
          );
          newlyUnlocked.add(GamificationUnlock(
            titleKey: achievement.titleKey,
            subtitleKey: 'gamification.achievementUnlockedDesc',
            isAchievement: true,
            icon: achievement.icon,
          ));
        }
      }

      checkAchievement('a1', _completedMissions.isNotEmpty);
      checkAchievement(
        'a2',
        _completedMissions.contains('m1') || _completedMissions.contains('m2'),
      );
      checkAchievement(
        'a3',
        _completedMissions.contains('m4') || _completedMissions.contains('m5'),
      );
      checkAchievement('a4', _completedMissions.contains('m3'));

      notifyListeners();
      await _save();
    }

    return newlyUnlocked;
  }

  int getMissionProgress(
    GamificationMission mission, {
    required int favoritesCount,
    required int tripsCount,
  }) {
    if (mission.type == MissionType.favorites) return favoritesCount;
    if (mission.type == MissionType.trips) return tripsCount;
    return 0;
  }

  Future<void> redeemReward(GamificationReward reward) async {
    if (_redeemedRewards.contains(reward.id)) return;
    if (_totalPoints < reward.cost) return;

    _totalPoints -= reward.cost;
    _redeemedRewards.add(reward.id);

    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setInt(_keyPoints, _totalPoints),
      prefs.setStringList(_keyCompletedMissions, _completedMissions.toList()),
      prefs.setStringList(_keyRedeemedRewards, _redeemedRewards.toList()),
      prefs.setStringList(
        _keyUnlockedAchievements,
        _unlockedAchievements.toList(),
      ),
    ]);
  }
}

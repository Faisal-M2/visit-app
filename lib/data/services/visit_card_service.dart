import 'package:flutter/foundation.dart';
import 'package:visit_app/data/services/cache_service.dart';

/// Service managing the Visit Card data state.
/// Since a real card issuing backend is not yet available, this service stores
/// waitlist and active status locally using [CacheService] keyed by user ID.
///
/// This serves as a clean boundary so that a real network connection or RPC
/// can be easily integrated in the future.
class VisitCardService {
  VisitCardService._();

  static final VisitCardService instance = VisitCardService._();

  final CacheService _cache = CacheService.instance;

  String _waitlistKey(String userId) => 'visit_card_waitlist:$userId';
  String _activeKey(String userId) => 'visit_card_active:$userId';

  /// Check if the user has joined the waiting list
  bool isOnWaitingList(String userId) {
    try {
      final data = _cache.getData(_waitlistKey(userId));
      return data?['joined'] == true;
    } catch (e) {
      debugPrint('Error reading waitlist state: $e');
      return false;
    }
  }

  /// Add the user to the waiting list locally
  Future<void> joinWaitingList(String userId) async {
    try {
      await _cache.saveData(_waitlistKey(userId), {
        'joined': true,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error saving waitlist state: $e');
    }
  }

  /// Check if the card is simulated as active for the user
  bool isCardActive(String userId) {
    try {
      final data = _cache.getData(_activeKey(userId));
      return data?['active'] == true;
    } catch (e) {
      debugPrint('Error reading card active state: $e');
      return false;
    }
  }

  /// Toggle/simulate card activation status
  Future<void> simulateActivation(String userId, bool active) async {
    try {
      await _cache.saveData(_activeKey(userId), {
        'active': active,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error saving card active state: $e');
    }
  }
}

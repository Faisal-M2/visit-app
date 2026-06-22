import 'package:flutter/foundation.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/data/services/visit_card_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

/// ViewModel managing the Visit Card feature.
/// Interacts with [VisitCardService] to check/update status and
/// [VisitContentService] to load partner offers (the `mobile_offers` CMS view).
class VisitCardViewModel extends BaseViewModel {
  VisitCardViewModel({
    VisitCardService? cardService,
    VisitContentService? contentService,
  }) : _cardService = cardService ?? VisitCardService.instance,
       _contentService = contentService ?? VisitContentService.instance;

  final VisitCardService _cardService;
  final VisitContentService _contentService;

  bool _isGuest = true;
  bool _isOnWaitingList = false;
  bool _isJoiningWaitlist = false;
  bool _isCardActive = false;
  bool _isUpdatingActivation = false;
  bool _isInitializing = false;
  String? _cardNumber;
  String? _currentUserId;
  List<HomeOfferCard> _offers = [];

  bool get isGuest => _isGuest;
  bool get isOnWaitingList => _isOnWaitingList;
  bool get isJoiningWaitlist => _isJoiningWaitlist;
  bool get isCardActive => _isCardActive;
  bool get isUpdatingActivation => _isUpdatingActivation;
  String? get cardNumber => _cardNumber;
  List<HomeOfferCard> get offers => _offers;

  /// Initialize card state and load partner offers. Re-entrant-safe so the
  /// view's initState + auth-sync calls collapse to one fetch. Paints cached
  /// offers instantly and only blocks with the full-screen spinner on a cold
  /// start (no cache), so returning users don't see the page reload.
  Future<void> init(String? userId, String locale) async {
    if (_isInitializing) return;
    _isInitializing = true;

    _currentUserId = userId;
    _isGuest = userId == null || userId.isEmpty;

    final cachedOffers = _contentService.getCachedOffers(locale: locale);
    if (cachedOffers.isNotEmpty) _offers = cachedOffers;
    if (_offers.isEmpty) setLoading();

    try {
      if (!_isGuest) {
        _isOnWaitingList = _cardService.isOnWaitingList(userId!);
        _isCardActive = _cardService.isCardActive(userId);
        _cardNumber = _isCardActive ? _generateMockCardNumber(userId) : null;
      } else {
        _isOnWaitingList = false;
        _isCardActive = false;
        _cardNumber = null;
      }

      _offers = await _contentService.getOffers(locale: locale);
      setSuccess();
    } catch (e) {
      debugPrint('Error initializing VisitCardViewModel: $e');
      // Keep cached offers if we have them; only hard-fail on a cold start.
      if (_offers.isEmpty) {
        setError('errors.generic');
      } else {
        setSuccess();
      }
    } finally {
      _isInitializing = false;
    }
  }

  /// Refreshes state immediately when auth state changes
  void refreshStatus(String? userId) {
    _currentUserId = userId;
    _isGuest = userId == null || userId.isEmpty;

    if (!_isGuest) {
      _isOnWaitingList = _cardService.isOnWaitingList(userId!);
      _isCardActive = _cardService.isCardActive(userId);
      if (_isCardActive) {
        _cardNumber = _generateMockCardNumber(userId);
      } else {
        _cardNumber = null;
      }
    } else {
      _isOnWaitingList = false;
      _isCardActive = false;
      _cardNumber = null;
    }
    notifyListeners();
  }

  /// Join waiting list. Uses a local busy flag instead of the page-level
  /// loading state so only the button shows progress — the page does not
  /// reload/swap to a spinner. Returns true on success.
  Future<bool> joinWaitingList() async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty || _isJoiningWaitlist) return false;

    _isJoiningWaitlist = true;
    notifyListeners();
    try {
      // Small artificial delay to feel premium/interactive
      await Future.delayed(const Duration(milliseconds: 600));
      await _cardService.joinWaitingList(userId);
      _isOnWaitingList = true;
      return true;
    } catch (e) {
      debugPrint('Error joining waitlist: $e');
      return false;
    } finally {
      _isJoiningWaitlist = false;
      notifyListeners();
    }
  }

  /// Toggle simulated card activation. Local busy flag (not the page-level
  /// loading state) so the toggle updates in place without reloading the page.
  Future<void> simulateActivation(bool active) async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty || _isUpdatingActivation) return;

    _isUpdatingActivation = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await _cardService.simulateActivation(userId, active);
      _isCardActive = active;
      if (active) {
        _cardNumber = _generateMockCardNumber(userId);
      } else {
        _cardNumber = null;
      }
    } catch (e) {
      debugPrint('Error updating activation: $e');
    } finally {
      _isUpdatingActivation = false;
      notifyListeners();
    }
  }

  String _generateMockCardNumber(String userId) {
    final hash = userId.hashCode.abs().toString().padRight(8, '7');
    final p1 = hash.substring(0, 4);
    final p2 = hash.substring(4, 8);
    return 'VS90 $p1 $p2 2026';
  }

  /// Set locale and refresh content/offers
  Future<void> setLocale(String locale) async {
    await init(_currentUserId, locale);
  }
}

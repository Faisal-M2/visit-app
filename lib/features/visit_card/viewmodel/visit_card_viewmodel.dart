import 'package:flutter/foundation.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/data/services/home_content_repository.dart';
import 'package:visit_app/data/services/supabase_home_content_repository.dart';
import 'package:visit_app/data/services/visit_card_service.dart';

/// ViewModel managing the Visit Card feature.
/// Interacts with [VisitCardService] to check/update status and
/// [HomeContentRepository] to load partner offers.
class VisitCardViewModel extends BaseViewModel {
  VisitCardViewModel({
    VisitCardService? cardService,
    HomeContentRepository? homeRepository,
  }) : _cardService = cardService ?? VisitCardService.instance,
       _homeRepository =
           homeRepository ?? const SupabaseHomeContentRepository();

  final VisitCardService _cardService;
  final HomeContentRepository _homeRepository;

  bool _isGuest = true;
  bool _isOnWaitingList = false;
  bool _isCardActive = false;
  String? _cardNumber;
  String? _currentUserId;
  List<HomeOfferCard> _offers = [];

  bool get isGuest => _isGuest;
  bool get isOnWaitingList => _isOnWaitingList;
  bool get isCardActive => _isCardActive;
  String? get cardNumber => _cardNumber;
  List<HomeOfferCard> get offers => _offers;

  /// Initialize state and load offers
  Future<void> init(String? userId, String locale) async {
    setLoading();
    _currentUserId = userId;
    _isGuest = userId == null || userId.isEmpty;

    try {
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

      // Load offers from Home content
      final content = await _homeRepository.getHomeContent(locale: locale);
      _offers = content.offers;

      setSuccess();
    } catch (e) {
      debugPrint('Error initializing VisitCardViewModel: $e');
      setError('errors.generic');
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

  /// Join waiting list
  Future<void> joinWaitingList() async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty) return;

    setLoading();
    try {
      // Small artificial delay to feel premium/interactive
      await Future.delayed(const Duration(milliseconds: 600));
      await _cardService.joinWaitingList(userId);
      _isOnWaitingList = true;
      setSuccess();
    } catch (e) {
      setError('errors.genericTryAgain');
    }
  }

  /// Toggle simulated card activation
  Future<void> simulateActivation(bool active) async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty) return;

    setLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await _cardService.simulateActivation(userId, active);
      _isCardActive = active;
      if (active) {
        _cardNumber = _generateMockCardNumber(userId);
      } else {
        _cardNumber = null;
      }
      setSuccess();
    } catch (e) {
      setError('errors.generic');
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

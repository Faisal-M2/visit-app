import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/category_item.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/discover_item.dart';
import 'package:visit_app/data/models/promotion.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class HomeViewModel extends BaseViewModel {
  HomeViewModel({VisitContentService? contentService})
    : _contentService = contentService ?? VisitContentService.instance {
    loadContent();
  }

  final VisitContentService _contentService;
  static const Duration refreshDebounce = Duration(seconds: 2);

  List<Destination> _destinations = [];
  List<DiscoverItem> _discoverItems = [];
  List<CategoryItem> _categories = [];
  List<Promotion> _promotions = [];
  Map<String, String> _copy = {};
  DateTime? _lastRefreshRequest;
  String _locale = 'en';

  List<Destination> get destinations => _destinations;
  List<DiscoverItem> get discoverItems => _discoverItems;
  List<CategoryItem> get categories => _categories;
  List<Promotion> get promotions => _promotions;
  Promotion? get primaryPromotion =>
      _promotions.isNotEmpty ? _promotions.first : null;
  Map<String, String> get copy => _copy;
  String get locale => _locale;

  String text(String key) => _copy[key] ?? '';

  Future<void> loadContent({bool force = false}) async {
    if (isLoading) return;

    if (force && _lastRefreshRequest != null) {
      final elapsed = DateTime.now().difference(_lastRefreshRequest!);
      if (elapsed < refreshDebounce) return;
    }
    if (force) _lastRefreshRequest = DateTime.now();

    if (!force) {
      _loadFromCache();
    }

    if (_destinations.isEmpty) {
      setLoading();
    }

    try {
      final results = await Future.wait([
        _contentService.getDestinations(locale: _locale),
        _contentService.getDiscoverItems(locale: _locale),
        _contentService.getCategories(locale: _locale),
        _contentService.getPromotions(locale: _locale),
        _contentService.getCopy(locale: _locale),
      ]);

      _destinations = results[0] as List<Destination>;
      _discoverItems = results[1] as List<DiscoverItem>;
      _categories = results[2] as List<CategoryItem>;
      _promotions = results[3] as List<Promotion>;
      _copy = results[4] as Map<String, String>;
      setSuccess();
    } catch (e) {
      if (_destinations.isEmpty) {
        setError('Something went wrong. Please try again later.');
      }
    }
  }

  Future<void> refreshData() => loadContent(force: true);

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    _destinations = [];
    _discoverItems = [];
    _categories = [];
    _promotions = [];
    _copy = {};
    _lastRefreshRequest = null;
    notifyListeners();
    await loadContent(force: true);
  }

  void _loadFromCache() {
    try {
      final cachedDestinations = _contentService.getCachedDestinations(
        locale: _locale,
      );
      final cachedDiscover = _contentService.getCachedDiscoverItems(
        locale: _locale,
      );
      final cachedCategories = _contentService.getCachedCategories(
        locale: _locale,
      );
      final cachedPromotions = _contentService.getCachedPromotions(
        locale: _locale,
      );
      final cachedCopy = _contentService.getCachedCopy(locale: _locale);

      if (cachedDestinations.isNotEmpty) _destinations = cachedDestinations;
      if (cachedDiscover.isNotEmpty) _discoverItems = cachedDiscover;
      if (cachedCategories.isNotEmpty) _categories = cachedCategories;
      if (cachedPromotions.isNotEmpty) _promotions = cachedPromotions;
      if (cachedCopy.isNotEmpty) _copy = cachedCopy;

      if (_destinations.isNotEmpty ||
          _discoverItems.isNotEmpty ||
          _categories.isNotEmpty ||
          _promotions.isNotEmpty ||
          _copy.isNotEmpty) {
        notifyListeners();
      }
    } catch (_) {
      // Ignore corrupted cache and allow the network fetch to repair it.
    }
  }
}

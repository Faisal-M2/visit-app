import 'package:flutter/scheduler.dart';
import 'package:visit_app/core/constants/fallback_urls.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/models/category_item.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/discover_item.dart';
import 'package:visit_app/core/constants/sharqia_region.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/data/models/promotion.dart';
import 'package:visit_app/data/services/home_content_repository.dart';
import 'package:visit_app/data/services/supabase_home_content_repository.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

class HomeViewModel extends BaseViewModel {
  HomeViewModel({
    VisitContentService? contentService,
    HomeContentRepository? homeRepository,
    String initialLocale = 'en',
  }) : _contentService = contentService ?? VisitContentService.instance,
       _homeRepository =
           homeRepository ?? const SupabaseHomeContentRepository(),
       _locale = initialLocale {
    loadContent();
  }

  final VisitContentService _contentService;
  final HomeContentRepository _homeRepository;
  static const Duration refreshDebounce = Duration(seconds: 2);

  List<Destination> _destinations = [];
  List<DiscoverItem> _discoverItems = [];
  List<CategoryItem> _categories = [];
  List<Promotion> _promotions = [];
  List<HomeOfferCard> _offers = [];
  HomeContent? _homeContent;
  Map<String, String> _copy = {};
  DateTime? _lastRefreshRequest;
  String _locale;
  String? _selectedRating;
  String? _selectedQuickAccessId;
  SharqiaRegion? _selectedRegion;
  final Set<String> _favoriteHomeCardIds = {};

  List<Destination> get destinations => _destinations;
  List<DiscoverItem> get discoverItems => _discoverItems;
  List<CategoryItem> get categories => _categories;
  List<Promotion> get promotions => _promotions;
  List<HomeOfferCard> get offers => _offers;
  HomeContent? get homeContent => _homeContent;
  String? get selectedRating => _selectedRating;
  String? get selectedQuickAccessId => _selectedQuickAccessId;
  HomeQuickAccessItem? get selectedQuickAccessItem {
    final items = _homeContent?.quickAccessItems ?? const [];
    if (items.isEmpty) return null;

    final selectedId = _selectedQuickAccessId;
    if (selectedId != null) {
      final matches = items.where((item) => item.id == selectedId);
      if (matches.isNotEmpty) return matches.first;
    }

    return items.first;
  }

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
        _homeRepository.getHomeContent(locale: _locale),
        _contentService.getOffers(locale: _locale),
      ]);

      _destinations = results[0] as List<Destination>;
      _discoverItems = results[1] as List<DiscoverItem>;
      _categories = results[2] as List<CategoryItem>;
      _promotions = results[3] as List<Promotion>;
      _copy = results[4] as Map<String, String>;
      _homeContent = results[5] as HomeContent;
      _offers = results[6] as List<HomeOfferCard>;
      _syncSelectedQuickAccess();
      setSuccess();
    } catch (e) {
      try {
        _homeContent ??= await _homeRepository.getHomeContent(locale: _locale);
        _syncSelectedQuickAccess();
      } catch (_) {
        // Keep existing content if available; surface an error only on a cold start.
      }

      if (_destinations.isEmpty && _homeContent == null) {
        setError(text('errors.genericTryAgain'));
      } else {
        setSuccess();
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
    _offers = [];
    _homeContent = null;
    _copy = {};
    _lastRefreshRequest = null;
    notifyListeners();
    await loadContent(force: true);
  }

  Set<String> get favoriteHomeCardIds => _favoriteHomeCardIds;

  void toggleHomeCardFavorite(String id) {
    if (!_favoriteHomeCardIds.remove(id)) {
      _favoriteHomeCardIds.add(id);
    }
    notifyListeners();
  }

  void updateRegion(SharqiaRegion? region) {
    if (_selectedRegion == region) return;
    _selectedRegion = region;
    // updateRegion is invoked from a ChangeNotifierProxyProvider `update`, which
    // runs during the build phase. Defer the notify + reload to after the frame
    // so we never call notifyListeners()/setState during build — that would
    // throw "setState() called during build" once HomeView is mounted and
    // listening (i.e. on a real region switch, vs. the safe first build).
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _selectedQuickAccessId = null;
      _syncSelectedQuickAccess();
      notifyListeners();
      loadContent(force: true);
    });
  }

  void selectRating(String rating) {
    _selectedRating = rating;
    notifyListeners();
  }

  void selectQuickAccess(HomeQuickAccessItem item) {
    if (_selectedQuickAccessId == item.id) return;
    _selectedQuickAccessId = item.id;
    notifyListeners();
  }

  Destination? bookingDestinationFor(HomeEventDetail event) {
    if (_destinations.isEmpty) return null;

    final slug = event.bookingDestinationSlug.trim();
    if (slug.isNotEmpty) {
      final matches = _destinations.where((destination) {
        return destination.slug.toLowerCase() == slug.toLowerCase();
      });
      if (matches.isNotEmpty) return matches.first;
    }

    return null;
  }

  /// Always returns a destination so the event detail (and its Book button)
  /// can open. When a backing destination is available it lends its id /
  /// booking links; otherwise the event stands on its own.
  Destination detailDestinationFor(HomeEventDetail event) {
    final bookingDestination = bookingDestinationFor(event);
    // Priority: event's own externalUrl → event's own fallback URL → booking destination's websiteUrl
    final resolvedWebsiteUrl =
        event.externalUrl ??
        FallbackUrls.getUrl(event.id) ??
        bookingDestination?.websiteUrl;

    return Destination(
      id: bookingDestination?.id ?? '',
      slug: bookingDestination?.slug ?? event.id,
      title: event.title,
      subtitle: event.subtitle,
      summary: event.subtitle,
      description: event.description,
      imageUrl: event.imageUrl,
      price: event.priceLabel,
      priceFrom: event.priceFrom,
      currencyCode: event.currencyCode,
      rating: bookingDestination?.rating ?? 0,
      bookingUrl: bookingDestination?.bookingUrl,
      websiteUrl: resolvedWebsiteUrl,
      openingHours: [
        OpeningHours(day: event.dateLabel, time: text('home.eventSchedule')),
      ],
      infoItems: _eventInfoItems(event),
    );
  }

  List<DestinationInfoItem> _eventInfoItems(HomeEventDetail event) {
    final items = <DestinationInfoItem>[
      DestinationInfoItem(
        key: 'price',
        label: _copyText('detail.info.price', 'Price'),
        value: _eventPriceValue(event),
        iconKey: 'payments',
        sortOrder: 10,
      ),
      if (event.dateLabel.isNotEmpty)
        DestinationInfoItem(
          key: 'schedule',
          label: _copyText('detail.info.schedule', 'Schedule'),
          value: event.dateLabel,
          iconKey: 'calendar',
          sortOrder: 20,
        ),
      if (event.subtitle.isNotEmpty)
        DestinationInfoItem(
          key: 'location',
          label: _copyText('detail.info.location', 'Location'),
          value: event.subtitle,
          iconKey: 'location',
          actionLabel: _copyText('detail.info.getDirections', 'Get directions'),
          actionQuery: '${event.subtitle}, Sharqia, Saudi Arabia',
          sortOrder: 25,
        ),
      if (event.durationLabel != null && event.durationLabel!.isNotEmpty)
        DestinationInfoItem(
          key: 'time',
          label: _copyText('detail.info.time', 'Time'),
          value: event.durationLabel!,
          iconKey: 'time',
          sortOrder: 30,
        ),
      if (event.arrivalTime != null && event.arrivalTime!.isNotEmpty)
        DestinationInfoItem(
          key: 'arrival_time',
          label: _copyText('detail.info.arrivalTime', 'Arrival time'),
          value: event.arrivalTime!,
          iconKey: 'arrival',
          sortOrder: 40,
        ),
      if (event.ageRestriction != null && event.ageRestriction!.isNotEmpty)
        DestinationInfoItem(
          key: 'age_restrictions',
          label: _copyText('detail.info.ageRestrictions', 'Age restrictions'),
          value: event.ageRestriction!,
          iconKey: 'age',
          sortOrder: 50,
        ),
      if (event.parking != null && event.parking!.isNotEmpty)
        DestinationInfoItem(
          key: 'parking',
          label: _copyText('detail.info.parking', 'Parking'),
          value: event.parking!,
          iconKey: 'parking',
          actionLabel: _copyText('detail.info.getDirections', 'Get directions'),
          actionQuery: '${event.parking}, Sharqia, Saudi Arabia',
          sortOrder: 60,
        ),
    ];
    return items;
  }

  String _eventPriceValue(HomeEventDetail event) {
    // No positive price means the ticket is free (the booking flow grants it
    // with no payment), so show "Free" rather than a placeholder like
    // "Ticketed".
    if (event.priceFrom <= 0) {
      return _copyText('common.free', 'Free');
    }
    final priceLabel = event.priceLabel.trim();
    if (priceLabel.isEmpty) {
      return _template(
        'detail.info.pricePerPerson',
        'From {price} per person',
        {'price': '${event.currencyCode} ${_formatAmount(event.priceFrom)}'},
      );
    }
    final perPerson = _copyText('detail.info.perPerson', 'per person');
    if (priceLabel.toLowerCase().contains(perPerson.toLowerCase())) {
      return priceLabel;
    }
    return '$priceLabel $perPerson';
  }

  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) return amount.toStringAsFixed(0);
    return amount.toStringAsFixed(2);
  }

  String _copyText(String key, String fallback) {
    final value = text(key).trim();
    return value.isNotEmpty ? value : fallback;
  }

  String _template(String key, String fallback, Map<String, String> namedArgs) {
    var value = _copyText(key, fallback);
    for (final entry in namedArgs.entries) {
      value = value.replaceAll('{${entry.key}}', entry.value);
    }
    return value;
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
      final cachedOffers = _contentService.getCachedOffers(locale: _locale);
      final cachedCopy = _contentService.getCachedCopy(locale: _locale);

      if (cachedDestinations.isNotEmpty) _destinations = cachedDestinations;
      if (cachedDiscover.isNotEmpty) _discoverItems = cachedDiscover;
      if (cachedCategories.isNotEmpty) _categories = cachedCategories;
      if (cachedPromotions.isNotEmpty) _promotions = cachedPromotions;
      if (cachedOffers.isNotEmpty) _offers = cachedOffers;
      if (cachedCopy.isNotEmpty) _copy = cachedCopy;

      if (_destinations.isNotEmpty ||
          _discoverItems.isNotEmpty ||
          _categories.isNotEmpty ||
          _promotions.isNotEmpty ||
          _offers.isNotEmpty ||
          _copy.isNotEmpty) {
        notifyListeners();
      }
    } catch (_) {
      // Ignore corrupted cache and allow the network fetch to repair it.
    }
  }

  String _getMatchStringForRegion(SharqiaRegion region) {
    switch (region) {
      case SharqiaRegion.dhahran:
        return 'ithra';
      case SharqiaRegion.dammam:
      case SharqiaRegion.jubail:
      case SharqiaRegion.rasTanura:
      case SharqiaRegion.khafji:
      case SharqiaRegion.hafar:
        return 'salt-al-bahar';
      default:
        return region.name.toLowerCase();
    }
  }

  void _syncSelectedQuickAccess() {
    final items = _homeContent?.quickAccessItems ?? const [];
    if (items.isEmpty) {
      _selectedQuickAccessId = null;
      return;
    }

    final selectedId = _selectedQuickAccessId;
    final selectedStillExists =
        selectedId != null && items.any((item) => item.id == selectedId);
    if (!selectedStillExists) {
      if (_selectedRegion != null) {
        final matchString = _getMatchStringForRegion(_selectedRegion!);
        final match = items.where(
          (item) => item.id.toLowerCase().contains(matchString),
        );
        if (match.isNotEmpty) {
          _selectedQuickAccessId = match.first.id;
          return;
        }
      }
      _selectedQuickAccessId = items.first.id;
    }
  }
}

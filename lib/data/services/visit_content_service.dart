import 'package:visit_app/data/models/category_item.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/discover_item.dart';
import 'package:visit_app/data/models/home/home_offer_card.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/data/models/promotion.dart';
import 'package:visit_app/core/localization/translation_assets.dart';
import 'package:visit_app/data/services/cache_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';

class VisitContentService {
  VisitContentService._();

  static final VisitContentService instance = VisitContentService._();

  final SupabaseService _supabaseService = SupabaseService.instance;
  final CacheService _cache = CacheService.instance;

  static const String _destinationsCacheKey = 'visit_mobile_destinations';
  static const String _discoverCacheKey = 'visit_mobile_discover';
  static const String _categoriesCacheKey = 'visit_mobile_categories';
  static const String _navigationCacheKey = 'visit_mobile_navigation';
  static const String _promotionsCacheKey = 'visit_mobile_promotions';
  static const String _offersCacheKey = 'visit_mobile_offers';
  static const String _copyCacheKey = 'visit_mobile_copy';

  Future<List<Destination>> getDestinations({String locale = 'en'}) async {
    try {
      final response =
          await _supabaseService
                  .requireClient()
                  .from('mobile_destinations')
                  .select()
                  .eq('locale', locale)
              as List;

      final List<Destination> destinations = response
          .map((json) => Destination.fromJson(Map<String, dynamic>.from(json)))
          .where((d) => !_isExcludedDestination(d))
          .toList();

      final hydratedDestinations = await _applyOpeningHoursFallback(
        destinations,
        locale,
      );

      await _cache.saveList(
        _localizedKey(_destinationsCacheKey, locale),
        hydratedDestinations.map(_destinationToCacheJson).toList(),
      );
      return hydratedDestinations;
    } catch (e) {
      // Fallback: query destinations and translations, then fetch images separately
      final destResponse =
          await _supabaseService
                  .requireClient()
                  .from('destinations')
                  .select(
                    'id, slug, destination_type, price_from, currency_code, booking_url, website_url, rating',
                  )
                  .limit(100)
              as List;

      // Query destination_translations for the specified locale
      final transResponse =
          await _supabaseService
                  .requireClient()
                  .from('destination_translations')
                  .select(
                    'destination_id, title, subtitle, summary, description',
                  )
                  .eq('locale', locale)
              as List;

      // Query media_assets for destination hero images
      final mediaResponse =
          await _supabaseService
                  .requireClient()
                  .from('media_assets')
                  .select('entity_id, url, role, sort_order')
                  .eq('entity_type', 'destination')
                  .inFilter('role', ['hero', 'primary', 'thumbnail'])
                  .order('sort_order')
              as List;

      // Map translations by destination_id
      final transMap = <String, Map<String, dynamic>>{};
      for (final trans in transResponse) {
        transMap[trans['destination_id'] as String] = Map<String, dynamic>.from(
          trans,
        );
      }

      // Map media by entity_id
      final mediaMap = <String, String>{};
      for (final media in mediaResponse) {
        final entityId = media['entity_id'] as String?;
        final url = media['url'] as String?;
        if (entityId == null || url == null || url.trim().isEmpty) continue;

        final role = media['role'] as String? ?? '';
        final hasImage = mediaMap.containsKey(entityId);
        if (!hasImage || role == 'hero') {
          mediaMap[entityId] = url;
        }
      }
      // Combine data
      final mobileHoursMap = await _getMobileOpeningHoursBySlug(locale);

      final List<Destination> destinations = destResponse
          .map((json) {
            final destId = json['id'] as String;
            final trans = transMap[destId] ?? {};
            final slug = json['slug'] as String? ?? '';
            return Destination.fromJson({
              'id': json['id'],
              'slug': slug,
              'category': _categoryForType(json['destination_type'] as String?),
              'title': trans['title'],
              'subtitle': trans['subtitle'],
              'summary': trans['summary'],
              'description': trans['description'],
              'image_url': mediaMap[destId],
              'price_from': json['price_from'],
              'currency_code': json['currency_code'],
              'rating': json['rating'],
              'booking_url': json['booking_url'],
              'website_url': json['website_url'],
              'opening_hours': mobileHoursMap[slug],
            });
          })
          .where((d) => !_isExcludedDestination(d))
          .toList();

      await _cache.saveList(
        _localizedKey(_destinationsCacheKey, locale),
        destinations.map(_destinationToCacheJson).toList(),
      );
      return destinations;
    }
  }

  /// Fetches a single destination by [slug] for deep-link navigation. Tries the
  /// `mobile_destinations` view first; falls back to the normalized base tables
  /// so destinations outside the Sharqia feed still resolve. Returns `null` when
  /// no destination matches the slug.
  Future<Destination?> getDestinationBySlug({
    required String slug,
    String locale = 'en',
  }) async {
    try {
      final row = await _supabaseService
          .requireClient()
          .from('mobile_destinations')
          .select()
          .eq('slug', slug)
          .eq('locale', locale)
          .maybeSingle();
      if (row != null) {
        final destination = Destination.fromJson(
          Map<String, dynamic>.from(row),
        );
        if (_isExcludedDestination(destination)) return null;
        return destination;
      }
    } catch (_) {
      // Fall through to the normalized base-table lookup.
    }

    try {
      final dest = await _supabaseService
          .requireClient()
          .from('destinations')
          .select(
            'id, slug, destination_type, price_from, currency_code, booking_url, website_url, rating',
          )
          .eq('slug', slug)
          .maybeSingle();
      if (dest == null) return null;
      final destId = dest['id'] as String;

      final trans = await _supabaseService
          .requireClient()
          .from('destination_translations')
          .select('title, subtitle, summary, description')
          .eq('destination_id', destId)
          .eq('locale', locale)
          .maybeSingle();

      final mediaResponse =
          await _supabaseService
                  .requireClient()
                  .from('media_assets')
                  .select('url, role, sort_order')
                  .eq('entity_type', 'destination')
                  .eq('entity_id', destId)
                  .inFilter('role', ['hero', 'primary', 'thumbnail'])
                  .order('sort_order')
              as List;
      String imageUrl = '';
      for (final media in mediaResponse) {
        final url = (media['url'] as String?)?.trim() ?? '';
        if (url.isEmpty) continue;
        if (imageUrl.isEmpty || media['role'] == 'hero') imageUrl = url;
      }

      final translation = trans ?? const <String, dynamic>{};
      final destination = Destination.fromJson({
        'id': dest['id'],
        'slug': dest['slug'],
        'category': _categoryForType(dest['destination_type'] as String?),
        'title': translation['title'],
        'subtitle': translation['subtitle'],
        'summary': translation['summary'],
        'description': translation['description'],
        'image_url': imageUrl,
        'price_from': dest['price_from'],
        'currency_code': dest['currency_code'],
        'rating': dest['rating'],
        'booking_url': dest['booking_url'],
        'website_url': dest['website_url'],
      });
      if (_isExcludedDestination(destination)) return null;
      return destination;
    } catch (_) {
      return null;
    }
  }

  List<Destination> getCachedDestinations({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_destinationsCacheKey, locale));
    if (cached == null) return [];
    final destinations = cached
        .whereType<Map>()
        .map((json) => Destination.fromJson(Map<String, dynamic>.from(json)))
        .where((d) => !_isExcludedDestination(d))
        .toList();

    if (destinations.any(
      (destination) => destination.imageUrl.trim().isEmpty,
    )) {
      return [];
    }

    return destinations;
  }

  bool _isExcludedDestination(Destination d) {
    // Al Ahsa Oasis is a region/area, not a specific destination
    final slug = d.slug.toLowerCase();
    final title = d.title.toLowerCase();
    return slug == 'al-ahsa-oasis' ||
        slug == 'ahsa-oasis' ||
        slug == 'oasis-al-ahsa' ||
        title == 'al ahsa oasis' ||
        title == 'واحة الأحساء';
  }

  Future<List<DiscoverItem>> getDiscoverItems({String locale = 'en'}) async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_discover')
        .select('id, slug, title, image_url, sort_order')
        .eq('locale', locale)
        .order('sort_order');

    await _cache.saveList(_localizedKey(_discoverCacheKey, locale), response);
    return response
        .map((json) => DiscoverItem.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<DiscoverItem> getCachedDiscoverItems({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_discoverCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => DiscoverItem.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<List<CategoryItem>> getCategories({String locale = 'en'}) async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_categories')
        .select('id, slug, icon_key, label, color_hex, sort_order')
        .eq('locale', locale)
        .order('sort_order');

    await _cache.saveList(_localizedKey(_categoriesCacheKey, locale), response);
    return response
        .map((json) => CategoryItem.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<CategoryItem> getCachedCategories({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_categoriesCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => CategoryItem.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<List<NavigationItem>> getNavigationItems({
    String locale = 'en',
  }) async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_navigation')
        .select('id, route_key, label, title, subtitle, icon_key, sort_order')
        .eq('locale', locale)
        .order('sort_order');

    await _cache.saveList(_localizedKey(_navigationCacheKey, locale), response);
    return response
        .map((json) => NavigationItem.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<NavigationItem> getCachedNavigationItems({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_navigationCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => NavigationItem.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<List<Promotion>> getPromotions({String locale = 'en'}) async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_promotions')
        .select(
          'id, slug, eyebrow, title, summary, cta_label, discount_percent, accent_color, cta_url, sort_order',
        )
        .eq('locale', locale)
        .order('sort_order');

    await _cache.saveList(_localizedKey(_promotionsCacheKey, locale), response);
    return response
        .map((json) => Promotion.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<Promotion> getCachedPromotions({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_promotionsCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => Promotion.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<List<HomeOfferCard>> getOffers({String locale = 'en'}) async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_offers')
        .select(
          'id, slug, title, category, description, price_label, old_price_label, '
          'redemption_terms, offer_type, discount_percent, discount_amount, '
          'accent_color, image_url, logo_url, event_id, event_slug, sort_order',
        )
        .eq('locale', locale)
        .order('sort_order');

    await _cache.saveList(_localizedKey(_offersCacheKey, locale), response);
    return response
        .map((json) => HomeOfferCard.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  List<HomeOfferCard> getCachedOffers({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_offersCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => HomeOfferCard.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<Map<String, String>> getCopy({String locale = 'en'}) async {
    try {
      final response = await _supabaseService
          .requireClient()
          .from('mobile_copy')
          .select('key,value')
          .eq('locale', locale);

      final remote = {
        for (final json in response)
          json['key'] as String: json['value'] as String? ?? '',
      };
      if (remote.isNotEmpty) {
        // Remote copy is a partial override: layer it over the complete
        // bundled set so keys absent from `mobile_copy` (e.g. detail.info.*)
        // still resolve to the localized bundled value, not an English
        // fallback baked into the calling code.
        final bundled = await TranslationAssets.loadFlatCopy(locale);
        final copy = {...bundled, ...remote};
        await _cache.saveData(_localizedKey(_copyCacheKey, locale), copy);
        return copy;
      }
    } catch (_) {
      // Fall back to bundled app copy.
    }

    final copy = await TranslationAssets.loadFlatCopy(locale);
    await _cache.saveData(_localizedKey(_copyCacheKey, locale), copy);
    return copy;
  }

  Map<String, String> getCachedCopy({String locale = 'en'}) {
    final cached = _cache.getData(_localizedKey(_copyCacheKey, locale));
    if (cached == null) return {};
    return cached.map((key, value) => MapEntry(key, value as String? ?? ''));
  }

  String _localizedKey(String key, String locale) => '$key:$locale';

  Future<List<DestinationInfoItem>> getDestinationInfoItems({
    required String destinationSlug,
    String locale = 'en',
  }) async {
    final response =
        await _supabaseService
                .requireClient()
                .from('mobile_destination_info_items')
                .select(
                  'item_key, label, value, icon_key, action_label, action_query, sort_order',
                )
                .eq('destination_slug', destinationSlug)
                .eq('locale', locale)
                .order('sort_order')
            as List;

    return response
        .map(
          (json) =>
              DestinationInfoItem.fromJson(Map<String, dynamic>.from(json)),
        )
        .where((item) => item.label.isNotEmpty && item.value.isNotEmpty)
        .toList();
  }

  /// Maps the free-text `destinations.destination_type` to a themed Home category
  /// slug (matching the translation-asset `categoryItems` ids). Used only by the
  /// fallback path that reads the normalized table directly; the primary
  /// `mobile_destinations` view already derives its own `category` column. Keep
  /// this in sync with that view
  /// (migration 20260611020000_mobile_destinations_category.sql).
  static String _categoryForType(String? type) {
    final value = (type ?? '').toLowerCase();
    if (RegExp(r'heritage|history|archaeolog|landmark').hasMatch(value)) {
      return 'history-heritage';
    }
    if (RegExp(r'concert|music').hasMatch(value)) return 'concerts';
    if (RegExp(r'entertainment|show|theat').hasMatch(value)) {
      return 'entertainment';
    }
    if (RegExp(r'nature|outdoor|beach|desert|park|hik').hasMatch(value)) {
      return 'nature-outdoor';
    }
    if (RegExp(r'sport|adventure|trek').hasMatch(value)) return 'sports';
    if (RegExp(r'spa|wellness|relax').hasMatch(value)) return 'wellness';
    if (RegExp(r'stay|hotel|resort|glamp|lodge|camp').hasMatch(value)) {
      return 'stay';
    }
    if (RegExp(r'dining|food|restaurant|cuisine|cafe').hasMatch(value)) {
      return 'food';
    }
    if (RegExp(r'shop|market|souk|mall|store').hasMatch(value)) {
      return 'shopping';
    }
    if (RegExp(r'art|culture|museum|gallery').hasMatch(value)) {
      return 'art-culture';
    }
    return 'experiences';
  }

  Map<String, dynamic> _destinationToCacheJson(Destination destination) {
    return {
      'id': destination.id,
      'slug': destination.slug,
      'category': destination.category,
      'title': destination.title,
      'subtitle': destination.subtitle,
      'summary': destination.summary,
      'description': destination.description,
      'image_url': destination.imageUrl,
      'price_label': destination.price,
      'price_from': destination.priceFrom,
      'currency_code': destination.currencyCode,
      'rating': destination.rating,
      'booking_url': destination.bookingUrl,
      'website_url': destination.websiteUrl,
      'opening_hours': destination.openingHours
          .map((hours) => {'day': hours.day, 'time': hours.time})
          .toList(),
    };
  }

  Future<List<Destination>> _applyOpeningHoursFallback(
    List<Destination> destinations,
    String locale,
  ) async {
    if (destinations.every(
      (destination) => destination.openingHours.isNotEmpty,
    )) {
      return destinations;
    }

    final mobileHoursMap = await _getMobileOpeningHoursBySlug(locale);
    if (mobileHoursMap.isEmpty) return destinations;

    return destinations.map((destination) {
      if (destination.openingHours.isNotEmpty) return destination;
      final hours = mobileHoursMap[destination.slug];
      if (hours == null || hours.isEmpty) return destination;
      return _withOpeningHours(destination, hours);
    }).toList();
  }

  Future<Map<String, List<dynamic>>> _getMobileOpeningHoursBySlug(
    String locale,
  ) async {
    try {
      final response =
          await _supabaseService
                  .requireClient()
                  .from('mobile_destinations')
                  .select('slug, opening_hours')
                  .eq('locale', locale)
              as List;

      return {
        for (final row in response)
          if (row['slug'] is String && row['opening_hours'] is List)
            row['slug'] as String: row['opening_hours'] as List,
      };
    } catch (_) {
      return {};
    }
  }

  Destination _withOpeningHours(Destination destination, List<dynamic> hours) {
    return Destination(
      id: destination.id,
      slug: destination.slug,
      category: destination.category,
      title: destination.title,
      subtitle: destination.subtitle,
      summary: destination.summary,
      description: destination.description,
      imageUrl: destination.imageUrl,
      price: destination.price,
      priceFrom: destination.priceFrom,
      currencyCode: destination.currencyCode,
      rating: destination.rating,
      bookingUrl: destination.bookingUrl,
      websiteUrl: destination.websiteUrl,
      openingHours: hours
          .whereType<Map>()
          .map((item) => OpeningHours.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

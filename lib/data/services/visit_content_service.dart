import 'package:visit_app/data/models/category_item.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/discover_item.dart';
import 'package:visit_app/data/models/navigation_item.dart';
import 'package:visit_app/data/models/promotion.dart';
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
  static const String _copyCacheKey = 'visit_mobile_copy';

  Future<List<Destination>> getDestinations({String locale = 'en'}) async {
    try {
      // Query destinations with translations and images using raw SQL via PostgREST
      final response =
          await _supabaseService.requireClient().rpc(
                'get_destinations_with_images',
                params: {'p_locale': locale},
              )
              as List;

      final List<Destination> destinations = response
          .map((json) => Destination.fromJson(Map<String, dynamic>.from(json)))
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
                    'id, slug, price_from, currency_code, rating, booking_url, website_url',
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

      final List<Destination> destinations = destResponse.map((json) {
        final destId = json['id'] as String;
        final trans = transMap[destId] ?? {};
        final slug = json['slug'] as String? ?? '';
        return Destination.fromJson({
          'id': json['id'],
          'slug': slug,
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
      }).toList();

      await _cache.saveList(
        _localizedKey(_destinationsCacheKey, locale),
        destinations.map(_destinationToCacheJson).toList(),
      );
      return destinations;
    }
  }

  List<Destination> getCachedDestinations({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_destinationsCacheKey, locale));
    if (cached == null) return [];
    final destinations = cached
        .whereType<Map>()
        .map((json) => Destination.fromJson(Map<String, dynamic>.from(json)))
        .toList();

    if (destinations.any(
      (destination) => destination.imageUrl.trim().isEmpty,
    )) {
      return [];
    }

    return destinations;
  }

  Future<List<DiscoverItem>> getDiscoverItems({String locale = 'en'}) async {
    final response = await _supabaseService
        .requireClient()
        .from('mobile_discover_items')
        .select(
          'id, slug, image_url, sort_order, mobile_discover_item_translations!inner(title, subtitle, description)',
        )
        .eq('mobile_discover_item_translations.locale', locale)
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
        .from('categories')
        .select(
          'id, slug, icon, sort_order, category_translations!inner(label, description)',
        )
        .eq('category_translations.locale', locale)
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
        .from('mobile_navigation_items')
        .select(
          'id, route_key, is_visible, sort_order, mobile_navigation_item_translations!inner(label, subtitle)',
        )
        .eq('mobile_navigation_item_translations.locale', locale)
        .eq('is_visible', true)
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
        .from('promotions')
        .select(
          'id, slug, image_url, sort_order, is_active, promotion_translations!inner(title, description, cta_text)',
        )
        .eq('promotion_translations.locale', locale)
        .eq('is_active', true)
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

  Future<Map<String, String>> getCopy({String locale = 'en'}) async {
    final response = await _supabaseService
        .requireClient()
        .from('ui_translations')
        .select('key,value')
        .eq('locale', locale);

    final copy = {
      for (final json in response)
        json['key'] as String: json['value'] as String? ?? '',
    };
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

  Map<String, dynamic> _destinationToCacheJson(Destination destination) {
    return {
      'id': destination.id,
      'slug': destination.slug,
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

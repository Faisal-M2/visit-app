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

      await _cache.saveList(
        _localizedKey(_destinationsCacheKey, locale),
        destinations
            .map(
              (d) => {
                'id': d.id,
                'slug': d.slug,
                'title': d.title,
                'subtitle': d.subtitle,
                'summary': d.summary,
                'description': d.description,
                'image_url': d.imageUrl,
                'price_from': d.priceFrom,
                'currency_code': d.currencyCode,
                'rating': d.rating,
                'booking_url': d.bookingUrl,
                'website_url': d.websiteUrl,
              },
            )
            .toList(),
      );
      return destinations;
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
                  .select('entity_id, url')
                  .eq('entity_type', 'destination')
                  .eq('role', 'hero')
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
        mediaMap[media['entity_id'] as String] = media['url'] as String;
      }
      // Combine data
      final List<Destination> destinations = destResponse.map((json) {
        final destId = json['id'] as String;
        final trans = transMap[destId] ?? {};
        return Destination.fromJson({
          'id': json['id'],
          'slug': json['slug'],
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
        });
      }).toList();

      await _cache.saveList(
        _localizedKey(_destinationsCacheKey, locale),
        destinations
            .map(
              (d) => {
                'id': d.id,
                'slug': d.slug,
                'title': d.title,
                'subtitle': d.subtitle,
                'summary': d.summary,
                'description': d.description,
                'image_url': d.imageUrl,
                'price_from': d.priceFrom,
                'currency_code': d.currencyCode,
                'rating': d.rating,
                'booking_url': d.bookingUrl,
                'website_url': d.websiteUrl,
              },
            )
            .toList(),
      );
      return destinations;
    }
  }

  List<Destination> getCachedDestinations({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_destinationsCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => Destination.fromJson(Map<String, dynamic>.from(json)))
        .toList();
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
}

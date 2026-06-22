import 'package:flutter/foundation.dart';

import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/data/services/cache_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';

/// Reads map places (cafes / restaurants / events / attractions) from the
/// `mobile_map_places` table, with a local cache fallback.
class MapPlacesService {
  MapPlacesService._();

  static final MapPlacesService instance = MapPlacesService._();

  final SupabaseService _supabaseService = SupabaseService.instance;
  final CacheService _cache = CacheService.instance;

  static const String _placesCacheKey = 'visit_mobile_map_places';

  static const String _columns =
      'id, slug, name, category, region, latitude, longitude, price_from, '
      'currency_code, avg_visit_minutes, rating, user_rating_count, image_url, '
      'address, description, starts_at, tags';

  /// Fetches all places from Supabase and refreshes the local cache.
  /// Falls back to the cache when the network call fails.
  Future<List<MapPlace>> getPlaces({String locale = 'en'}) async {
    try {
      var response =
          await _supabaseService
                  .requireClient()
                  .from('mobile_map_places')
                  .select(_columns)
                  .eq('locale', locale)
              as List;

      if (response.isEmpty && locale != 'en') {
        response =
            await _supabaseService
                    .requireClient()
                    .from('mobile_map_places')
                    .select(_columns)
                    .eq('locale', 'en')
                as List;
      }

      final places = response
          .map((json) => MapPlace.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      await _cache.saveList(
        _localizedKey(_placesCacheKey, locale),
        places.map((place) => place.toJson()).toList(),
      );
      return places;
    } catch (e) {
      debugPrint('Error loading map places: $e');
      return getCachedPlaces(locale: locale);
    }
  }

  /// Returns the last cached places (empty if nothing is cached yet).
  List<MapPlace> getCachedPlaces({String locale = 'en'}) {
    final cached = _cache.getList(_localizedKey(_placesCacheKey, locale));
    if (cached == null) return [];
    return cached
        .whereType<Map>()
        .map((json) => MapPlace.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  String _localizedKey(String key, String locale) => '$key:$locale';
}

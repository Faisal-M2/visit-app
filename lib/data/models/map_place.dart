/// A single place rendered on the interactive map (cafe, restaurant,
/// event, or attraction). Backed by the `mobile_map_places` table.
class MapPlace {
  const MapPlace({
    required this.id,
    required this.slug,
    required this.name,
    required this.category,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.priceFrom,
    required this.currencyCode,
    required this.avgVisitMinutes,
    required this.rating,
    this.userRatingCount = 0,
    required this.imageUrl,
    required this.address,
    required this.description,
    required this.startsAt,
    required this.tags,
  });

  final String id;
  final String slug;
  final String name;
  final MapPlaceCategory category;

  /// Matches the `SharqiaRegion` enum names (dammam, khobar, dhahran, ...).
  final String region;
  final double latitude;
  final double longitude;

  /// Estimated spend per person — drives the budget filter.
  final double priceFrom;
  final String currencyCode;

  /// Typical visit length in minutes — drives the time filter.
  final int avgVisitMinutes;
  final double rating;

  /// Number of Google reviews — used as a popularity weight for the heatmap.
  final int userRatingCount;
  final String? imageUrl;
  final String? address;
  final String description;

  /// Only set for [MapPlaceCategory.event].
  final DateTime? startsAt;
  final List<String> tags;

  bool get isEvent => category == MapPlaceCategory.event;

  factory MapPlace.fromJson(Map<String, dynamic> json) {
    return MapPlace(
      id: json['id'] as String,
      slug: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: MapPlaceCategory.fromKey(json['category'] as String?),
      region: json['region'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      priceFrom: (json['price_from'] as num?)?.toDouble() ?? 0,
      currencyCode: json['currency_code'] as String? ?? 'SAR',
      avgVisitMinutes: (json['avg_visit_minutes'] as num?)?.toInt() ?? 60,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      userRatingCount: (json['user_rating_count'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String?,
      address: json['address'] as String?,
      description: json['description'] as String? ?? '',
      startsAt: _parseDate(json['starts_at']),
      tags: _parseTags(json['tags']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'name': name,
      'category': category.key,
      'region': region,
      'latitude': latitude,
      'longitude': longitude,
      'price_from': priceFrom,
      'currency_code': currencyCode,
      'avg_visit_minutes': avgVisitMinutes,
      'rating': rating,
      'user_rating_count': userRatingCount,
      'image_url': imageUrl,
      'address': address,
      'description': description,
      'starts_at': startsAt?.toIso8601String(),
      'tags': tags,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static List<String> _parseTags(Object? value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return const [];
  }
}

/// The kind of place — used for marker icons and the category filter.
enum MapPlaceCategory {
  cafe('cafe'),
  restaurant('restaurant'),
  hotel('hotel'),
  event('event'),
  attraction('attraction'),
  other('other');

  const MapPlaceCategory(this.key);

  final String key;

  static MapPlaceCategory fromKey(String? key) {
    if (key == null) return MapPlaceCategory.other;
    final normalized = key.toLowerCase().trim();

    switch (normalized) {
      case 'cafe':
      case 'café':
      case 'مقهى':
        return MapPlaceCategory.cafe;
      case 'restaurant':
      case 'مطعم':
        return MapPlaceCategory.restaurant;
      case 'hotel':
      case 'فندق':
        return MapPlaceCategory.hotel;
      case 'event':
      case 'فعالية':
      case 'entertainment':
      case 'ترفيه':
        return MapPlaceCategory.event;
      case 'attraction':
      case 'معلم':
        return MapPlaceCategory.attraction;
    }

    return MapPlaceCategory.values.firstWhere(
      (category) => category.key == normalized,
      orElse: () => MapPlaceCategory.other,
    );
  }
}

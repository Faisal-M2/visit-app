import 'package:visit_app/core/constants/fallback_urls.dart';

class Destination {
  const Destination({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.priceFrom,
    required this.currencyCode,
    required this.rating,
    required this.bookingUrl,
    required this.websiteUrl,
    this.category = '',
    this.openingHours = const [],
    this.infoItems = const [],
  });

  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String summary;
  final String description;
  final String imageUrl;
  final String price;
  final double? priceFrom;
  final String currencyCode;
  final double rating;
  final String? bookingUrl;
  final String? websiteUrl;

  /// Category slug (e.g. `heritage`, `dining`, `events`, `stays`, `activities`,
  /// `shopping`) used by the Home category grid to filter. Comes from the
  /// `events` table's `category` column.
  final String category;
  final List<OpeningHours> openingHours;
  final List<DestinationInfoItem> infoItems;

  factory Destination.fromJson(Map<String, dynamic> json) {
    final rawHours = json['opening_hours'];
    final hours = rawHours is List
        ? rawHours
              .whereType<Map>()
              .map(
                (item) =>
                    OpeningHours.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : <OpeningHours>[];
    final rawInfoItems = json['info_items'];
    final infoItems = rawInfoItems is List
        ? rawInfoItems
              .whereType<Map>()
              .map(
                (item) => DestinationInfoItem.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <DestinationInfoItem>[];

    return Destination(
      id: json['id'] as String,
      slug: json['slug'] as String,
      category: json['category'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      price: json['price_label'] as String? ?? '',
      priceFrom: (json['price_from'] as num?)?.toDouble(),
      currencyCode: json['currency_code'] as String? ?? 'SAR',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      bookingUrl: json['booking_url'] as String?,
      websiteUrl:
          (json['website_url'] as String?) ??
          FallbackUrls.getUrl(json['slug'] as String? ?? ''),
      openingHours: hours,
      infoItems: infoItems,
    );
  }
}

class OpeningHours {
  const OpeningHours({required this.day, required this.time});

  final String day;
  final String time;

  factory OpeningHours.fromJson(Map<String, dynamic> json) {
    return OpeningHours(
      day: json['day'] as String? ?? '',
      time: json['time'] as String? ?? '',
    );
  }
}

class DestinationInfoItem {
  const DestinationInfoItem({
    required this.key,
    required this.label,
    required this.value,
    required this.iconKey,
    required this.sortOrder,
    this.actionLabel,
    this.actionQuery,
  });

  final String key;
  final String label;
  final String value;
  final String iconKey;
  final int sortOrder;
  final String? actionLabel;
  final String? actionQuery;

  bool get hasAction =>
      actionLabel != null &&
      actionLabel!.trim().isNotEmpty &&
      actionQuery != null &&
      actionQuery!.trim().isNotEmpty;

  factory DestinationInfoItem.fromJson(Map<String, dynamic> json) {
    return DestinationInfoItem(
      key: json['item_key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
      iconKey: json['icon_key'] as String? ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      actionLabel: json['action_label'] as String?,
      actionQuery: json['action_query'] as String?,
    );
  }
}

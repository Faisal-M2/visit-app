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
    this.openingHours = const [],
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
  final List<OpeningHours> openingHours;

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

    return Destination(
      id: json['id'] as String,
      slug: json['slug'] as String,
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
      websiteUrl: json['website_url'] as String?,
      openingHours: hours,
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

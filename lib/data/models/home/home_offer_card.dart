/// An offer tile in the "Explore offers" Home list and the Visit Card page.
/// CMS-backed (read from the `mobile_offers` view); see [HomeOfferCard.fromJson].
class HomeOfferCard {
  const HomeOfferCard({
    required this.id,
    required this.title,
    required this.category,
    required this.priceLabel,
    required this.oldPriceLabel,
    required this.description,
    required this.imageUrl,
    this.offerType = 'discount',
    this.discountPercent,
    this.eventSlug,
    this.logoUrl,
    this.redemptionTerms,
    this.accentColor,
  });

  final String id;
  final String title;
  final String category;
  final String priceLabel;
  final String oldPriceLabel;
  final String description;
  final String imageUrl;

  /// One of: discount, gift, freebie, bundle, other.
  final String offerType;
  final int? discountPercent;

  /// Slug of the linked event this offer applies to, if any.
  final String? eventSlug;
  final String? logoUrl;

  /// "How to redeem" copy shown on the Visit Card offer card.
  final String? redemptionTerms;
  final String? accentColor;

  /// Maps a `mobile_offers` row (snake_case) into the model.
  factory HomeOfferCard.fromJson(Map<String, dynamic> json) {
    return HomeOfferCard(
      id: json['slug'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      priceLabel: json['price_label'] as String? ?? '',
      oldPriceLabel: json['old_price_label'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      offerType: json['offer_type'] as String? ?? 'discount',
      discountPercent: (json['discount_percent'] as num?)?.toInt(),
      eventSlug: json['event_slug'] as String?,
      logoUrl: json['logo_url'] as String?,
      redemptionTerms: json['redemption_terms'] as String?,
      accentColor: json['accent_color'] as String?,
    );
  }
}

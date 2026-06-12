/// A featured/hero card on the Home page carousel (bookable event).
class HomeFeatureCard {
  const HomeFeatureCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.description,
    required this.dateLabel,
    required this.tags,
    required this.priceLabel,
    required this.priceFrom,
    required this.currencyCode,
    required this.bookingDestinationSlug,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String description;
  final String dateLabel;
  final List<String> tags;
  final String priceLabel;
  final double priceFrom;
  final String currencyCode;
  final String bookingDestinationSlug;
}

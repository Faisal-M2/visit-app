/// An event tile in the "What's new" / "Events for you" Home lists.
class HomeEventCard {
  const HomeEventCard({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.tags,
    required this.description,
    required this.imageUrl,
    required this.subtitle,
    required this.priceLabel,
    required this.priceFrom,
    required this.currencyCode,
    required this.bookingDestinationSlug,
  });

  final String id;
  final String title;
  final String dateLabel;
  final List<String> tags;
  final String description;
  final String imageUrl;
  final String subtitle;
  final String priceLabel;
  final double priceFrom;
  final String currencyCode;
  final String bookingDestinationSlug;
}

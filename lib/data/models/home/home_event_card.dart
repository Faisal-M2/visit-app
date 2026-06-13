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
    this.durationLabel,
    this.arrivalTime,
    this.ageRestriction,
    this.parking,
    this.logoUrl,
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
  final String? durationLabel;
  final String? arrivalTime;
  final String? ageRestriction;
  final String? parking;

  /// Square brand logo shown on the events list card. Optional.
  final String? logoUrl;
}

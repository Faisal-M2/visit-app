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
    this.eventId = '',
    this.bookingMode = 'ticket',
    this.soldOut = false,
    this.capacity,
    this.externalUrl,
    this.phone,
    this.address,
    this.latitude,
    this.longitude,
    this.durationLabel,
    this.arrivalTime,
    this.ageRestriction,
    this.parking,
    this.logoUrl,
  });

  final String id;

  /// The event's database UUID (from `mobile_events.id`), used to book a real
  /// event ticket. Empty for non-event (mock/featured) cards.
  final String eventId;

  /// Drives the primary action: ticket | external | location | info.
  final String bookingMode;

  /// True when a capacity-limited ticket event is full (from `mobile_events`).
  final bool soldOut;
  final int? capacity;
  final String? externalUrl;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;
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

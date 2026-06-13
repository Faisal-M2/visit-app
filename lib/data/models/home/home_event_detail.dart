import 'package:visit_app/data/models/home/home_event_card.dart';
import 'package:visit_app/data/models/home/home_feature_card.dart';

/// Unified detail payload for the event detail screen, built from either a
/// [HomeFeatureCard] or a [HomeEventCard].
class HomeEventDetail {
  const HomeEventDetail({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.dateLabel,
    required this.tags,
    required this.imageUrl,
    required this.priceLabel,
    required this.priceFrom,
    required this.currencyCode,
    required this.bookingDestinationSlug,
    this.eventId = '',
    this.bookingMode = 'ticket',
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
  });

  factory HomeEventDetail.fromFeature(HomeFeatureCard item) {
    return HomeEventDetail(
      id: item.id,
      title: item.title,
      subtitle: item.subtitle,
      description: item.description,
      dateLabel: item.dateLabel,
      tags: item.tags,
      imageUrl: item.imageUrl,
      priceLabel: item.priceLabel,
      priceFrom: item.priceFrom,
      currencyCode: item.currencyCode,
      bookingDestinationSlug: item.bookingDestinationSlug,
    );
  }

  factory HomeEventDetail.fromEvent(HomeEventCard item) {
    return HomeEventDetail(
      id: item.id,
      title: item.title,
      subtitle: item.subtitle,
      description: item.description,
      dateLabel: item.dateLabel,
      tags: item.tags,
      imageUrl: item.imageUrl,
      priceLabel: item.priceLabel,
      priceFrom: item.priceFrom,
      currencyCode: item.currencyCode,
      bookingDestinationSlug: item.bookingDestinationSlug,
      eventId: item.eventId,
      bookingMode: item.bookingMode,
      capacity: item.capacity,
      externalUrl: item.externalUrl,
      phone: item.phone,
      address: item.address,
      latitude: item.latitude,
      longitude: item.longitude,
      durationLabel: item.durationLabel,
      arrivalTime: item.arrivalTime,
      ageRestriction: item.ageRestriction,
      parking: item.parking,
    );
  }

  final String id;

  /// Event UUID for real event-ticket booking; empty for featured/mock items.
  final String eventId;

  /// ticket | external | location | info — drives the detail screen's action.
  final String bookingMode;
  final int? capacity;
  final String? externalUrl;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String title;
  final String subtitle;
  final String description;
  final String dateLabel;
  final List<String> tags;
  final String imageUrl;
  final String priceLabel;
  final double priceFrom;
  final String currencyCode;
  final String bookingDestinationSlug;
  final String? durationLabel;
  final String? arrivalTime;
  final String? ageRestriction;
  final String? parking;
}

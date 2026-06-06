import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/map_place.dart';

/// Converts a [Destination] into a [MapPlace] so it can be stored in
/// [TripViewModel] alongside map-sourced places.
///
/// Safety note: lat/lng are set to 0 and region to ''. The map's
/// [_PlaceDotsLayer] culls every place to the Eastern Province bounds
/// (25.55–27.45 N, 49.30–50.65 E) via [bounds.contains(point)], so a
/// point at (0, 0) is never rendered — no stray markers will appear.
MapPlace destinationToMapPlace(Destination destination) {
  final description = destination.summary.isNotEmpty
      ? destination.summary
      : destination.description;

  return MapPlace(
    id: destination.id,
    slug: destination.slug,
    name: destination.title,
    category: MapPlaceCategory.other,
    region: '',
    latitude: 0,
    longitude: 0,
    priceFrom: destination.priceFrom ?? (destination.price.isNotEmpty ? 0 : 0),
    currencyCode: destination.currencyCode.isNotEmpty
        ? destination.currencyCode
        : 'SAR',
    avgVisitMinutes: 90,
    rating: destination.rating,
    userRatingCount: 0,
    imageUrl: destination.imageUrl.isNotEmpty ? destination.imageUrl : null,
    address: null,
    description: description,
    startsAt: null,
    tags: const [],
  );
}

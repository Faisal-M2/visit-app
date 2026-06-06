import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/trip/model/quiz.dart';

/// The flavour of a suggested itinerary. Lets the results screen present a few
/// meaningfully different options instead of one ranked list.
enum TripVariantKind { bestMatch, budgetFriendly, hiddenGems }

/// A matcher-produced itinerary candidate. It carries the *ingredients*
/// (dominant region + vibe + kind) so the UI can build a fully localized title
/// and subtitle — the pure-Dart service never touches BuildContext.
class TripSuggestion {
  const TripSuggestion({
    required this.kind,
    required this.stops,
    this.region,
    this.vibe,
  });

  final TripVariantKind kind;
  final List<MapPlace> stops;

  /// Dominant region across the stops (SharqiaRegion enum name), if any.
  final String? region;

  /// Dominant vibe the trip leans toward, for titling.
  final TripVibe? vibe;

  bool get isEmpty => stops.isEmpty;

  double get budget => stops.fold<double>(0, (s, p) => s + p.priceFrom);
  int get minutes => stops.fold<int>(0, (s, p) => s + p.avgVisitMinutes);
}

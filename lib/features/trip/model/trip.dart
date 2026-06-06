import 'package:visit_app/data/models/map_place.dart';

/// Where a trip came from. Lets the UI explain why a trip exists and lets us
/// measure which entry point users prefer (manual map vs. quiz vs. AI agent).
enum TripSource { manual, quiz, ai }

/// An ordered set of places that make up one trip. This is the single shared
/// shape produced by all three entry points — the manual map selection, the
/// Trip Builder quiz, and the AI agent — and consumed by the map + itinerary.
///
/// It is an immutable value object. The live, editable trip lives in
/// `TripViewModel`; this is what the quiz/AI hand to it as a suggestion.
class Trip {
  const Trip({
    required this.title,
    required this.stops,
    this.subtitle,
    this.source = TripSource.manual,
  });

  /// Short name, e.g. "Khobar Foodie Evening".
  final String title;

  /// One-line description of the vibe, e.g. "Coffee, corniche walk & dinner".
  final String? subtitle;

  /// The places to visit, in suggested order.
  final List<MapPlace> stops;

  final TripSource source;

  int get count => stops.length;

  /// Estimated spend per person across all stops.
  double get budget => stops.fold<double>(0, (sum, p) => sum + p.priceFrom);

  /// Estimated total time on the ground, in minutes.
  int get minutes => stops.fold<int>(0, (sum, p) => sum + p.avgVisitMinutes);

  /// Currency to display the budget in (taken from the first stop, defaulting
  /// to SAR — the catalogue is single-currency today).
  String get currencyCode => stops.isEmpty ? 'SAR' : stops.first.currencyCode;

  Trip copyWith({
    String? title,
    String? subtitle,
    List<MapPlace>? stops,
    TripSource? source,
  }) {
    return Trip(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      stops: stops ?? this.stops,
      source: source ?? this.source,
    );
  }
}

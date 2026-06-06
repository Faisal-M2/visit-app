import 'package:visit_app/data/models/map_place.dart';

/// The steps of the Trip Builder quiz, in order. One question per screen
/// (sarieah-style). Driving the wizard off an enum keeps the flow explicit
/// and lets each step render its own best-fit layout (grid / chips / list).
enum QuizStep { companions, vibes, regions, budget, duration, timing }

/// Who the trip is for. Light influence on scoring (via tag hints) — mostly
/// used to flavour the result copy.
enum TripCompanions { solo, couple, family, friends }

/// The headline interests. Each maps to the place categories + tag keywords
/// we score against. Multi-select.
enum TripVibe { foodie, adventure, relax, culture, nightlife, nature }

/// Per-trip budget bands (SAR). Drives the assembly cap, not a hard filter on
/// individual places, so a trip can mix a free corniche walk with a dinner.
enum BudgetTier { free, low, mid, high }

/// Rough trip length → target total on-the-ground minutes for assembly.
enum TripDuration { fewHours, halfDay, fullDay, weekend }

/// When they're going — only meaningful for event places (filtered by date).
enum TripTiming { now, today, weekend, anytime }

extension TripVibeMatching on TripVibe {
  /// Categories this vibe leans toward. Always-present data, so this is the
  /// reliable signal even when tags are sparse.
  Set<MapPlaceCategory> get categories => switch (this) {
    TripVibe.foodie => {MapPlaceCategory.restaurant, MapPlaceCategory.cafe},
    TripVibe.adventure => {MapPlaceCategory.attraction},
    TripVibe.relax => {MapPlaceCategory.cafe, MapPlaceCategory.hotel},
    TripVibe.culture => {MapPlaceCategory.attraction},
    TripVibe.nightlife => {
      MapPlaceCategory.restaurant,
      MapPlaceCategory.cafe,
      MapPlaceCategory.event,
    },
    TripVibe.nature => {MapPlaceCategory.attraction},
  };

  /// Lowercase tag keywords that boost a place's score for this vibe. Matched
  /// as substrings so "family-friendly" still hits "family". Bonus only —
  /// never required — so the matcher degrades gracefully on thin tag data.
  Set<String> get tagHints => switch (this) {
    TripVibe.foodie => {
      'food',
      'coffee',
      'cafe',
      'dessert',
      'restaurant',
      'dining',
    },
    TripVibe.adventure => {
      'adventure',
      'outdoor',
      'desert',
      'water',
      'sport',
      'dune',
    },
    TripVibe.relax => {
      'spa',
      'beach',
      'corniche',
      'quiet',
      'calm',
      'relax',
      'view',
    },
    TripVibe.culture => {
      'heritage',
      'museum',
      'history',
      'art',
      'cultural',
      'traditional',
    },
    TripVibe.nightlife => {
      'nightlife',
      'live',
      'music',
      'night',
      'lounge',
      'show',
    },
    TripVibe.nature => {
      'park',
      'beach',
      'island',
      'nature',
      'garden',
      'corniche',
      'sea',
    },
  };
}

extension BudgetTierValues on BudgetTier {
  /// Per-trip spend ceiling in SAR. `null` = no cap.
  double? get tripCeiling => switch (this) {
    BudgetTier.free => 40, // "basically free" — small incidental cost ok
    BudgetTier.low => 200,
    BudgetTier.mid => 500,
    BudgetTier.high => null,
  };
}

extension TripDurationValues on TripDuration {
  /// Target total visit minutes the assembler aims to fill.
  int get targetMinutes => switch (this) {
    TripDuration.fewHours => 150,
    TripDuration.halfDay => 300,
    TripDuration.fullDay => 540,
    TripDuration.weekend => 900,
  };

  /// Cap on number of stops so a "weekend" doesn't become an unwalkable list.
  int get maxStops => switch (this) {
    TripDuration.fewHours => 3,
    TripDuration.halfDay => 4,
    TripDuration.fullDay => 6,
    TripDuration.weekend => 8,
  };
}

/// The user's answers, accumulated as they move through the quiz.
class QuizAnswers {
  TripCompanions? companions;
  final Set<TripVibe> vibes = {};
  final Set<String> regions = {}; // SharqiaRegion enum names
  BudgetTier? budget;
  TripDuration? duration;
  TripTiming? timing;

  /// Whether the current step has enough input to advance.
  bool isStepComplete(QuizStep step) => switch (step) {
    QuizStep.companions => companions != null,
    QuizStep.vibes => vibes.isNotEmpty,
    QuizStep.regions => true, // empty = "anywhere in Sharqia"
    QuizStep.budget => budget != null,
    QuizStep.duration => duration != null,
    QuizStep.timing => timing != null,
  };

  void toggleVibe(TripVibe v) =>
      vibes.contains(v) ? vibes.remove(v) : vibes.add(v);

  void toggleRegion(String r) =>
      regions.contains(r) ? regions.remove(r) : regions.add(r);
}

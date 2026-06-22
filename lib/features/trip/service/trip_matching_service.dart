import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';

/// Turns quiz answers into ranked, assembled trip suggestions — purely from the
/// places we already have (the Hive-cached `mobile_map_places`). No network, no
/// AI: it's instant, free, offline, and can only ever suggest real places.
///
/// Two stages: **score** every candidate place against the answers, then
/// **assemble** the top-scored places into trips that respect the chosen budget
/// and duration, preferring category variety and geographic tightness.
class TripMatchingService {
  const TripMatchingService();

  /// Returns the places that match the answers, ranked best-first — WITHOUT
  /// assembling them into a trip. Used by the Smart Filter so the user can pick
  /// which results to add to their trip individually.
  List<MapPlace> filterPlaces(
    QuizAnswers answers,
    List<MapPlace> allPlaces, {
    int limit = 30,
  }) {
    final pool = answers.regions.isEmpty
        ? allPlaces
        : allPlaces.where((p) => answers.regions.contains(p.region)).toList();
    final timed = pool.where((p) => _passesTiming(p, answers.timing)).toList();
    final scored =
        timed
            .map((p) => _Scored(p, _score(p, answers)))
            .where((s) => s.score > 0)
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));
    return scored.take(limit).map((s) => s.place).toList();
  }

  /// Builds up to three differentiated suggestions. Returns fewer (or none) if
  /// the catalogue is too thin to fill them.
  List<TripSuggestion> suggest(QuizAnswers answers, List<MapPlace> allPlaces) {
    // Region pre-filter (empty selection = anywhere in Sharqia).
    final pool = answers.regions.isEmpty
        ? allPlaces
        : allPlaces.where((p) => answers.regions.contains(p.region)).toList();
    if (pool.isEmpty) return const [];

    final timed = pool.where((p) => _passesTiming(p, answers.timing)).toList();

    // Score once; each variant re-ranks/filters this base list differently.
    final scored =
        timed
            .map((p) => _Scored(p, _score(p, answers)))
            .where((s) => s.score > 0)
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));
    if (scored.isEmpty) return const [];

    final suggestions = <TripSuggestion>[];

    // 1) Best match — straight off the top of the ranking.
    final best = _assemble(scored, answers, exclude: const {});
    if (best.isNotEmpty) {
      suggestions.add(_toSuggestion(TripVariantKind.bestMatch, best, answers));
    }

    // 2) Budget-friendly — cheapest-first within the top candidates, and a
    //    tighter spend cap so it feels distinctly easier on the wallet.
    final cheap = [...scored]
      ..sort((a, b) => a.place.priceFrom.compareTo(b.place.priceFrom));
    final budgetTrip = _assemble(
      cheap,
      answers,
      exclude: best.map((p) => p.id).toSet(),
      budgetOverride: _tighterBudget(answers),
    );
    if (budgetTrip.length >= 2) {
      suggestions.add(
        _toSuggestion(TripVariantKind.budgetFriendly, budgetTrip, answers),
      );
    }

    // 3) Hidden gems — highly-rated but less-reviewed spots the user likely
    //    hasn't seen, excluding anything already suggested.
    final used = {...best.map((p) => p.id), ...budgetTrip.map((p) => p.id)};
    final gems = scored
        .where((s) => s.place.rating >= 4.3 && s.place.userRatingCount < 400)
        .toList();
    final gemTrip = _assemble(gems, answers, exclude: used);
    if (gemTrip.length >= 2) {
      suggestions.add(
        _toSuggestion(TripVariantKind.hiddenGems, gemTrip, answers),
      );
    }

    return suggestions;
  }

  // ── Scoring ───────────────────────────────────────────────────────────

  double _score(MapPlace place, QuizAnswers a) {
    double score = 1; // base, so any in-region place is a candidate

    final vibeCategories = <MapPlaceCategory>{};
    final vibeTags = <String>{};
    for (final v in a.vibes) {
      vibeCategories.addAll(v.categories);
      vibeTags.addAll(v.tagHints);
    }

    // Category match against the chosen vibes — the strongest reliable signal.
    if (vibeCategories.contains(place.category)) score += 4;

    // Tag overlap — a bonus on top, never required (tags can be sparse).
    final placeTags = place.tags.map((t) => t.toLowerCase()).toList();
    final tagHits = vibeTags
        .where((hint) => placeTags.any((t) => t.contains(hint)))
        .length;
    score += tagHits * 1.5;

    // Quality nudges.
    score += place.rating; // 0–5
    if (place.userRatingCount > 500) score += 0.5; // crowd-trusted

    // Budget fit per place — soft penalty for blowing the per-trip ceiling.
    final ceiling = a.budget?.tripCeiling;
    if (ceiling != null && place.priceFrom > ceiling) score -= 3;
    if (a.budget == BudgetTier.free && place.priceFrom <= 0) score += 1.5;

    return score;
  }

  // ── Assembly ──────────────────────────────────────────────────────────

  /// Greedily packs the highest-ranked places into a trip that fits the
  /// duration's target minutes and the budget cap, preferring category variety.
  List<MapPlace> _assemble(
    List<_Scored> ranked,
    QuizAnswers a, {
    required Set<String> exclude,
    double? budgetOverride,
  }) {
    final target =
        a.duration?.targetMinutes ?? TripDuration.halfDay.targetMinutes;
    final maxStops = a.duration?.maxStops ?? TripDuration.halfDay.maxStops;
    final budgetCap = budgetOverride ?? a.budget?.tripCeiling;

    final picked = <MapPlace>[];
    final categoryCount = <MapPlaceCategory, int>{};
    var minutes = 0;
    var spend = 0.0;

    for (final s in ranked) {
      if (picked.length >= maxStops) break;
      final p = s.place;
      if (exclude.contains(p.id)) continue;
      if (picked.any((x) => x.id == p.id)) continue;

      // Don't overflow time (allow a little slack so we can fill nicely).
      if (minutes + p.avgVisitMinutes > target * 1.25 && picked.isNotEmpty) {
        continue;
      }
      // Respect the budget cap.
      if (budgetCap != null && spend + p.priceFrom > budgetCap) continue;
      // Encourage variety: skip a 3rd+ place of the same category while there's
      // still room, unless we're struggling to fill the trip.
      final count = categoryCount[p.category] ?? 0;
      if (count >= 2 && picked.length < maxStops - 1) continue;

      picked.add(p);
      categoryCount[p.category] = count + 1;
      minutes += p.avgVisitMinutes;
      spend += p.priceFrom;

      if (minutes >= target) break;
    }

    return _orderByProximity(picked);
  }

  /// Orders stops into a roughly sensible route via nearest-neighbour from the
  /// first (highest-scored) stop. Keeps a day trip from zig-zagging the map.
  List<MapPlace> _orderByProximity(List<MapPlace> places) {
    if (places.length <= 2) return places;
    final remaining = [...places];
    final route = <MapPlace>[remaining.removeAt(0)];
    while (remaining.isNotEmpty) {
      final last = route.last;
      remaining.sort((a, b) => _dist2(last, a).compareTo(_dist2(last, b)));
      route.add(remaining.removeAt(0));
    }
    return route;
  }

  /// Squared planar distance — fine for ordering within one province.
  double _dist2(MapPlace a, MapPlace b) {
    final dLat = a.latitude - b.latitude;
    final dLng = a.longitude - b.longitude;
    return dLat * dLat + dLng * dLng;
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  bool _passesTiming(MapPlace place, TripTiming? timing) {
    if (!place.isEvent || timing == null) return true;
    final startsAt = place.startsAt;
    if (startsAt == null) return true; // undated event — always eligible
    // Note: caller passes "now" implicitly via DateTime; kept lenient so we
    // never drop non-event places. Date precision is refined in Phase 2.
    return switch (timing) {
      TripTiming.anytime => true,
      _ => startsAt.isAfter(DateTime.now().subtract(const Duration(hours: 6))),
    };
  }

  double? _tighterBudget(QuizAnswers a) {
    final ceiling = a.budget?.tripCeiling;
    if (ceiling == null) return BudgetTier.mid.tripCeiling; // cap "high" trips
    return ceiling * 0.7;
  }

  TripSuggestion _toSuggestion(
    TripVariantKind kind,
    List<MapPlace> stops,
    QuizAnswers a,
  ) {
    return TripSuggestion(
      kind: kind,
      stops: stops,
      region: _dominantRegion(stops),
      vibe: a.vibes.isEmpty ? null : a.vibes.first,
    );
  }

  String? _dominantRegion(List<MapPlace> stops) {
    if (stops.isEmpty) return null;
    final counts = <String, int>{};
    for (final p in stops) {
      counts[p.region] = (counts[p.region] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}

class _Scored {
  const _Scored(this.place, this.score);
  final MapPlace place;
  final double score;
}

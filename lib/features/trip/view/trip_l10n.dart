import 'package:flutter/widgets.dart';

import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/model/quiz.dart';
import 'package:visit_app/features/trip/model/trip.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';

/// Maps the Trip Builder's enums and suggestions to localized strings. Kept out
/// of the pure-Dart model/service layers (which never see BuildContext).

String companionsLabel(BuildContext c, TripCompanions v) =>
    c.t('trip.companions.${v.name}');

String vibeLabel(BuildContext c, TripVibe v) => c.t('trip.vibes.${v.name}');

String budgetLabel(BuildContext c, BudgetTier v) =>
    c.t('trip.budget.${v.name}');

String durationLabel(BuildContext c, TripDuration v) =>
    c.t('trip.duration.${v.name}');

String timingLabel(BuildContext c, TripTiming v) =>
    c.t('trip.timing.${v.name}');

/// Localized title for a suggestion, e.g. "Khobar · Foodie". Falls back to the
/// variant name when there's no dominant region/vibe.
String suggestionTitle(BuildContext c, TripSuggestion s) {
  final region = (s.region != null && s.region!.isNotEmpty)
      ? c.t('regions.${s.region}')
      : null;
  final vibe = s.vibe != null ? vibeLabel(c, s.vibe!) : null;
  if (region != null && vibe != null) {
    return c.t(
      'trip.titlePattern',
      namedArgs: {'region': region, 'vibe': vibe},
    );
  }
  if (region != null) return region;
  if (vibe != null) return vibe;
  return variantLabel(c, s.kind);
}

String variantLabel(BuildContext c, TripVariantKind kind) =>
    c.t('trip.variant.${kind.name}');

String variantSubtitle(BuildContext c, TripVariantKind kind) =>
    c.t('trip.variantDesc.${kind.name}');

/// Converts a suggestion into a [Trip] with localized title/subtitle, ready to
/// hand to the shared `TripViewModel`.
Trip suggestionToTrip(BuildContext c, TripSuggestion s) => Trip(
  title: suggestionTitle(c, s),
  subtitle: variantSubtitle(c, s.kind),
  stops: s.stops,
  source: TripSource.quiz,
);

/// Localized region chip label reusing the shared map helper.
String regionChipLabel(BuildContext c, String region) => regionLabel(c, region);

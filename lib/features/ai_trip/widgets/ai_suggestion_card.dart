import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
// Provides the AiTripSuggestionX extension (aiTitle/aiSubtitle).
import 'package:visit_app/features/ai_trip/viewmodel/ai_trip_viewmodel.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/model/trip.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/view/trip_l10n.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// AiSuggestionCard — result card with stops, meta pills and CTA
// ─────────────────────────────────────────────────────────────

/// Result card shown on the AI Trip page for the current [TripSuggestion]:
/// icon header, stop rows, meta pills and an "add to trip" button.
class AiSuggestionCard extends StatelessWidget {
  const AiSuggestionCard({super.key, required this.suggestion});

  final TripSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    // Prefer AI-provided title over the generic pattern.
    final title = suggestion.aiTitle?.isNotEmpty == true
        ? suggestion.aiTitle!
        : suggestionTitle(context, suggestion);
    final subtitle = suggestion.aiSubtitle?.isNotEmpty == true
        ? suggestion.aiSubtitle!
        : variantSubtitle(context, suggestion.kind);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon header (replaces the hero image).
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final p in suggestion.stops) ...[
                  _StopRow(place: p),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    _MetaPill(
                      icon: Icons.place_rounded,
                      text: context.t(
                        'trip.results.stops',
                        namedArgs: {'count': '${suggestion.stops.length}'},
                      ),
                    ),
                    const SizedBox(width: 8),
                    _MetaPill(
                      icon: Icons.payments_outlined,
                      text: suggestion.budget <= 0
                          ? context.t('map.free')
                          : '~${suggestion.budget.toStringAsFixed(0)} SAR',
                    ),
                    const SizedBox(width: 8),
                    _MetaPill(
                      icon: Icons.schedule_rounded,
                      text: formatVisitDuration(context, suggestion.minutes),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _applyTrip(context, title, subtitle),
                    icon: const Icon(Icons.check_circle_rounded, size: 20),
                    label: Text(context.t('aiTrip.addToTrip')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _applyTrip(BuildContext context, String title, String subtitle) {
    context.read<TripViewModel>().applyTrip(
      Trip(
        title: title,
        subtitle: subtitle,
        stops: suggestion.stops,
        source: TripSource.ai,
      ),
    );
    // Open the My-trip itinerary page. The AI page stays underneath (its chat
    // is preserved by the global view model), so Back returns to refine more.
    TripItineraryView.push(context);
  }
}

// ─────────────────────────────────────────────────────────────
// _StopRow — single stop line: bullet, name · category, thumbnail
// ─────────────────────────────────────────────────────────────

class _StopRow extends StatelessWidget {
  const _StopRow({required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final category = mapCategoryLabel(context, place.category);
    return Row(
      children: [
        const Icon(Icons.circle, size: 6, color: AppColors.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: place.name,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: '  ·  $category',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 10),
        _StopThumb(place: place),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _StopThumb — rounded photo thumbnail with category-icon fallback
// ─────────────────────────────────────────────────────────────

/// Small rounded thumbnail shown on the trailing side of each stop row. Falls
/// back to the category icon when the place has no usable photo.
class _StopThumb extends StatelessWidget {
  const _StopThumb({required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage =
        place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;

    Widget fallback() => Container(
      color: style.color.withValues(alpha: 0.18),
      child: Icon(style.icon, color: style.color, size: 18),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 38,
        height: 38,
        child: hasImage
            ? Image.network(
                place.imageUrl!.trim(),
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.low,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => fallback(),
              )
            : fallback(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _MetaPill — small icon + text pill (stops / budget / duration)
// ─────────────────────────────────────────────────────────────

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.secondaryText),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

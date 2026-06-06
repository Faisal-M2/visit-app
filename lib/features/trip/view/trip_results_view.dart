import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/model/trip_suggestion.dart';
import 'package:visit_app/features/trip/view/trip_l10n.dart';
import 'package:visit_app/features/trip/viewmodel/trip_builder_viewmodel.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// The reveal: a few ready-made itineraries built from the user's answers.
/// Choosing one drops it into the shared [TripViewModel] and returns to the
/// map, where it shows as the active trip.
class TripResultsScreen extends StatelessWidget {
  const TripResultsScreen({super.key, required this.onEditAnswers});

  final VoidCallback onEditAnswers;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripBuilderViewModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: onEditAnswers,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primaryText,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onEditAnswers,
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text(context.t('trip.results.edit')),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _body(context, vm)),
      ],
    );
  }

  Widget _body(BuildContext context, TripBuilderViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.fuchsia),
      );
    }
    if (!vm.hasSuggestions) {
      return _EmptyResults(onEditAnswers: onEditAnswers);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          context.t('trip.results.title'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.t('trip.results.subtitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        for (final s in vm.suggestions) ...[
          _SuggestionCard(suggestion: s, onChoose: () => _choose(context, s)),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  void _choose(BuildContext context, TripSuggestion s) {
    context.read<TripViewModel>().applyTrip(suggestionToTrip(context, s));
    // Leave the builder; the map now shows this trip (gold-ringed stops +
    // the estimate bar with the trip's name).
    Navigator.of(context).maybePop();
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion, required this.onChoose});

  final TripSuggestion suggestion;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    // Pick the first stop that has a non-empty image URL.
    final heroStop = suggestion.stops.firstWhere(
      (p) => p.imageUrl != null && p.imageUrl!.trim().isNotEmpty,
      orElse: () => suggestion.stops.first,
    );
    final heroUrl =
        (heroStop.imageUrl != null && heroStop.imageUrl!.trim().isNotEmpty)
        ? heroStop.imageUrl!.trim()
        : null;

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
          // Hero + variant badge.
          Stack(
            children: [
              SizedBox(
                height: 140,
                width: double.infinity,
                child: heroUrl != null
                    ? Image.network(
                        heroUrl,
                        width: double.infinity,
                        height: 140,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) =>
                            _HeroFallback(stop: heroStop),
                      )
                    : _HeroFallback(stop: heroStop),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: _VariantBadge(kind: suggestion.kind),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestionTitle(context, suggestion),
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  variantSubtitle(context, suggestion.kind),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                // Stop list.
                for (final p in suggestion.stops) ...[
                  _StopRow(
                    name: p.name,
                    category: mapCategoryLabel(context, p.category),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 6),
                // Budget + time summary.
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
                    onPressed: onChoose,
                    icon: const Icon(Icons.map_rounded, size: 20),
                    label: Text(context.t('trip.results.viewOnMap')),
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
}

/// Branded gradient fallback shown when a hero image is absent or fails to load.
class _HeroFallback extends StatelessWidget {
  const _HeroFallback({required this.stop});

  final MapPlace stop;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(stop.category);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.fuchsia.withValues(alpha: 0.8),
            AppColors.background,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          style.icon,
          color: Colors.white.withValues(alpha: 0.7),
          size: 40,
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({required this.name, required this.category});

  final String name;
  final String category;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.circle, size: 6, color: AppColors.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: name,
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
      ],
    );
  }
}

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

class _VariantBadge extends StatelessWidget {
  const _VariantBadge({required this.kind});

  final TripVariantKind kind;

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      TripVariantKind.bestMatch => AppColors.fuchsia,
      TripVariantKind.budgetFriendly => AppColors.categoryGreen,
      TripVariantKind.hiddenGems => AppColors.gold,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        variantLabel(context, kind),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onEditAnswers});

  final VoidCallback onEditAnswers;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.travel_explore_rounded,
              size: 56,
              color: AppColors.mutedText,
            ),
            const SizedBox(height: 16),
            Text(
              context.t('trip.results.emptyTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.t('trip.results.emptyBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onEditAnswers,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryText,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(context.t('trip.results.edit')),
            ),
          ],
        ),
      ),
    );
  }
}

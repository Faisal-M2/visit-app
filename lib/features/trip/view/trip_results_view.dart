import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_builder_viewmodel.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// Smart Filter results: shows the matching places one by one. The user decides
/// per place — "Add to my trip" (adds it to the shared trip) or "No" (skips) —
/// instead of getting a whole pre-assembled trip dropped in.
class TripResultsScreen extends StatefulWidget {
  const TripResultsScreen({super.key, required this.onEditAnswers});

  final VoidCallback onEditAnswers;

  @override
  State<TripResultsScreen> createState() => _TripResultsScreenState();
}

class _TripResultsScreenState extends State<TripResultsScreen> {
  /// Places the user has decided on (added or skipped) — removed from the list.
  final Set<String> _decided = {};

  void _add(MapPlace place) {
    context.read<TripViewModel>().add(place);
    setState(() => _decided.add(place.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.t('trip.addedToTrip')),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _skip(MapPlace place) => setState(() => _decided.add(place.id));

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripBuilderViewModel>();
    final trip = context.watch<TripViewModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: widget.onEditAnswers,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primaryText,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: widget.onEditAnswers,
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
        if (trip.hasSelection)
          _ViewMyTripBar(
            count: trip.selectedCount,
            onTap: () => TripItineraryView.push(context),
          ),
      ],
    );
  }

  Widget _body(BuildContext context, TripBuilderViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.fuchsia),
      );
    }
    if (!vm.hasMatches) {
      return _EmptyResults(onEditAnswers: widget.onEditAnswers);
    }

    final visible = vm.matches
        .where((p) => !_decided.contains(p.id))
        .toList();

    if (visible.isEmpty) {
      return _AllDone(onEditAnswers: widget.onEditAnswers);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          context.t('trip.results.title'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 22,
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
        const SizedBox(height: 18),
        for (final place in visible) ...[
          _ResultCard(
            place: place,
            inTrip: context.watch<TripViewModel>().containsId(place.id),
            onAdd: () => _add(place),
            onSkip: () => _skip(place),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.place,
    required this.inTrip,
    required this.onAdd,
    required this.onSkip,
  });

  final MapPlace place;
  final bool inTrip;
  final VoidCallback onAdd;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final priceLabel = place.priceFrom <= 0
        ? context.t('map.free')
        : '${place.priceFrom.toStringAsFixed(0)} ${place.currencyCode}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _Thumb(place: place),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${mapCategoryLabel(context, place.category)} · '
                        '${regionLabel(context, place.region)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (place.rating > 0) ...[
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              place.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Text(
                            priceLabel,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Decision buttons.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: inTrip ? null : onAdd,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      disabledBackgroundColor: AppColors.fuchsia.withValues(
                        alpha: 0.4,
                      ),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      inTrip
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      size: 18,
                    ),
                    label: Text(
                      context.t(
                        inTrip ? 'trip.results.added' : 'trip.results.add',
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: onSkip,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondaryText,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    context.t('trip.results.skip'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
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

class _Thumb extends StatelessWidget {
  const _Thumb({required this.place});

  final MapPlace place;

  @override
  Widget build(BuildContext context) {
    final style = MapCategoryStyle.of(place.category);
    final hasImage =
        place.imageUrl != null && place.imageUrl!.trim().isNotEmpty;
    Widget fallback() => Container(
      color: style.color.withValues(alpha: 0.18),
      child: Icon(style.icon, color: style.color, size: 24),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 60,
        height: 60,
        child: hasImage
            ? Image.network(
                place.imageUrl!.trim(),
                width: 60,
                height: 60,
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

/// Bottom bar that appears once the trip has at least one place.
class _ViewMyTripBar extends StatelessWidget {
  const _ViewMyTripBar({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.fuchsia,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.luggage_rounded, size: 20),
          label: Text(
            context.t('trip.results.viewMyTrip', namedArgs: {'count': '$count'}),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

/// Shown after the user has decided on every matched place.
class _AllDone extends StatelessWidget {
  const _AllDone({required this.onEditAnswers});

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
              Icons.check_circle_outline_rounded,
              size: 56,
              color: AppColors.fuchsia,
            ),
            const SizedBox(height: 16),
            Text(
              context.t('trip.results.allDone'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onEditAnswers,
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(context.t('trip.results.edit')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryText,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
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
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(context.t('trip.results.edit')),
            ),
          ],
        ),
      ),
    );
  }
}

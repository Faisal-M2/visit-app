import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/map_place.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_builder_viewmodel.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';
import 'package:visit_app/features/trip/widgets/trip_result_card.dart';
import 'package:visit_app/features/trip/widgets/trip_results_empty.dart';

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
      return TripResultsEmpty(onEditAnswers: widget.onEditAnswers);
    }

    final visible = vm.matches.where((p) => !_decided.contains(p.id)).toList();

    if (visible.isEmpty) {
      return TripResultsAllDone(onEditAnswers: widget.onEditAnswers);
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
          TripResultCard(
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
            context.t(
              'trip.results.viewMyTrip',
              namedArgs: {'count': '$count'},
            ),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

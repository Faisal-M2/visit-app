import 'package:flutter/material.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/camping/model/camping_trip.dart';
import 'package:visit_app/features/camping/widgets/camping_card.dart';

/// Home section presenting Kashet's desert camping experiences in the Eastern
/// Region as a horizontal list of bookable cards.
class CampingSection extends StatelessWidget {
  const CampingSection({super.key, required this.onTripTap});

  final void Function(CampingTrip trip) onTripTap;

  @override
  Widget build(BuildContext context) {
    const trips = CampingTrip.samples;
    if (trips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: Text(
              context.t('camping.sectionTitle'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 304,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: trips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final trip = trips[index];
                return CampingCard(trip: trip, onTap: () => onTripTap(trip));
              },
            ),
          ),
        ],
      ),
    );
  }
}

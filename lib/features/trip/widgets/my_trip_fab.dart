import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/trip/view/trip_itinerary_view.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

/// A persistent floating fuchsia pill that opens the user's trip
/// ([TripItineraryView]). It's always visible — like a shopping-cart button —
/// and shows a count badge only once the trip has at least one stop.
class MyTripFab extends StatelessWidget {
  const MyTripFab({super.key});

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripViewModel>();
    final count = trip.selectedCount;

    return GestureDetector(
      onTap: () => TripItineraryView.push(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.fuchsia,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: AppColors.fuchsia.withValues(alpha: 0.40),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.luggage_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              context.t('trip.itinerary.title'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            // Count badge only once there's something in the trip.
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

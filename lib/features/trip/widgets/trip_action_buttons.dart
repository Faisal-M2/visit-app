import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';

// ─────────────────────────────────────────────────────────────
// TripCalendarAddButton — per-stop "add to calendar" button
// ─────────────────────────────────────────────────────────────

/// Compact per-stop "add to calendar" button (clearly tappable).
/// Used in the action column of [TripStopCard].
class TripCalendarAddButton extends StatelessWidget {
  const TripCalendarAddButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.t('trip.itinerary.addToCalendar'),
      child: Padding(
        padding: const EdgeInsets.only(top: 6, right: 2),
        child: Material(
          color: AppColors.fuchsia,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TripAddAllToCalendarButton — bottom "add all to calendar"
// ─────────────────────────────────────────────────────────────

/// Full-width outlined button that adds every stop to the calendar.
/// Shown at the bottom of [TripItineraryView] when the trip has stops.
class TripAddAllToCalendarButton extends StatelessWidget {
  const TripAddAllToCalendarButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.fuchsia,
            side: const BorderSide(color: AppColors.fuchsia, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.event_available_rounded, size: 20),
          label: Text(
            context.t('trip.itinerary.addAllToCalendar'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TripViewOnMapButton — bottom "view on map" button
// ─────────────────────────────────────────────────────────────

/// Full-width filled button that opens the trip route on the map.
/// Shown at the bottom of [TripItineraryView] when the trip has stops.
class TripViewOnMapButton extends StatelessWidget {
  const TripViewOnMapButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.fuchsia,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.map_rounded, size: 20),
          label: Text(
            context.t('trip.itinerary.viewOnMap'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

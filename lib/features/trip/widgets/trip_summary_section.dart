import 'package:flutter/material.dart';

import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/map/widgets/map_category_style.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// TripSummaryRow — places / budget / time summary card
// ─────────────────────────────────────────────────────────────

/// Summary card showing the trip's stop count, estimated budget, and total
/// visit time. Used at the top of [TripItineraryView]'s itinerary screen.
class TripSummaryRow extends StatelessWidget {
  const TripSummaryRow({super.key, required this.trip});

  final TripViewModel trip;

  @override
  Widget build(BuildContext context) {
    final budgetLabel = trip.tripBudget <= 0
        ? context.t('map.free')
        : '~${trip.tripBudget.toStringAsFixed(0)} SAR';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _SummaryItem(
            icon: Icons.place_rounded,
            value: '${trip.selectedCount}',
            label: context.t('map.estPlaces'),
          ),
          _divider(),
          _SummaryItem(
            icon: Icons.payments_outlined,
            value: budgetLabel,
            label: context.t('map.estBudget'),
          ),
          _divider(),
          _SummaryItem(
            icon: Icons.schedule_rounded,
            value: formatVisitDuration(context, trip.tripMinutes),
            label: context.t('map.estTime'),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 32,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: AppColors.border,
  );
}

// ─────────────────────────────────────────────────────────────
// _SummaryItem — single icon + value + label summary column
// ─────────────────────────────────────────────────────────────

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: AppColors.secondaryText),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TripStartTimeRow — tappable row showing the trip start time
// ─────────────────────────────────────────────────────────────

/// Tappable row displaying the trip's planned start time; tapping invokes
/// [onTap] to open the date/time pickers. Used in [TripItineraryView].
class TripStartTimeRow extends StatelessWidget {
  const TripStartTimeRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: AppColors.fuchsia,
              ),
              const SizedBox(width: 10),
              Text(
                context.t('trip.itinerary.startTime'),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.edit_rounded,
                size: 15,
                color: AppColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
